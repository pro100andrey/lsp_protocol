import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:stream_channel/stream_channel.dart';

/// A [StreamChannel] implementation that speaks the LSP byte-framing protocol.
///
/// The Language Server Protocol (LSP) uses HTTP-like headers to delimit
/// JSON-RPC messages:
///
/// ```
/// Content-Length: <length>\r\n
/// \r\n
/// <JSON body>
/// ```
final class LspByteStreamChannel {
  LspByteStreamChannel._();

  /// Creates a channel using the process's stdin/stdout as the byte transport.
  static LspByteStreamChannelResult fromStdio() =>
      fromByteChannel(StreamChannel<List<int>>(stdin, stdout));

  /// Wraps an arbitrary [StreamChannel<List<int>>] with LSP byte-framing.
  static LspByteStreamChannelResult fromByteChannel(
    StreamChannel<List<int>> channel,
  ) {
    final parser = _Parser(channel.stream);

    return LspByteStreamChannelResult(
      StreamChannel<Object?>.withGuarantees(
        parser.stream,
        _LspMessageSink(channel.sink, onClosed: parser.close),
      ),
      parser.close,
    );
  }
}

/// Result of [LspByteStreamChannel.fromByteChannel] containing the framed
/// channel and a cleanup function.
final class LspByteStreamChannelResult {
  LspByteStreamChannelResult(this.channel, this.cleanup);

  /// The LSP-framed stream channel for JSON-RPC communication.
  final StreamChannel<Object?> channel;

  /// Cleanup function that cancels the input subscription.
  final Future<void> Function() cleanup;
}

// Incoming — Content-Length parser

final class _Parser {
  _Parser(Stream<List<int>> stream) {
    _subscription = stream.listen(
      _handleChunk,
      onDone: _streamCtl.close,
      onError: _streamCtl.addError,
    );
  }

  static const int kMaxMessageSize = 50 * 1024 * 1024; // 50MB
  static const int kMaxHeaderSize = 8 * 1024; // 8KB
  static const _kInitialBufferSize = 4096; // 4KB
  static const _kMaxRetainedBufferSize = 64 * 1024; // 64KB

  final _streamCtl = StreamController<Object?>();
  Stream<Object?> get stream => _streamCtl.stream;

  var _buffer = Uint8List(_kInitialBufferSize);
  var _readIndex = 0;
  var _writeIndex = 0;
  var _scanIndex = 0;
  var _headerMode = true;
  var _contentLength = -1;

  late StreamSubscription<List<int>> _subscription;

  Future<void> close() => _subscription.cancel();

  void _handleChunk(List<int> chunk) {
    if (chunk.isEmpty) {
      return;
    }

    final activeLength = _writeIndex - _readIndex;
    if (_writeIndex + chunk.length > _buffer.length) {
      if (_readIndex > 0 && activeLength + chunk.length <= _buffer.length) {
        _buffer.setRange(0, activeLength, _buffer, _readIndex);
        _scanIndex = math.max(0, _scanIndex - _readIndex);
      } else {
        var newSize = _buffer.length * 2;
        while (newSize < activeLength + chunk.length) {
          newSize *= 2;
        }
        _buffer = Uint8List(newSize)
          ..setRange(0, activeLength, _buffer, _readIndex);
        _scanIndex = math.max(0, _scanIndex - _readIndex);
      }
      _readIndex = 0;
      _writeIndex = activeLength;
    }

    _buffer.setAll(_writeIndex, chunk);
    _writeIndex += chunk.length;

    while (true) {
      if (_headerMode) {
        final headerEnd = _findHeaderEnd();
        if (headerEnd == -1) {
          if (_writeIndex - _readIndex > kMaxHeaderSize) {
            _streamCtl.addError(
              const FormatException(
                'LSP header exceeds $kMaxHeaderSize bytes with no '
                r'`\r\n\r\n` terminator',
              ),
            );
            unawaited(_subscription.cancel());
            unawaited(_streamCtl.close());
          }
          break;
        }

        try {
          _contentLength = _parseContentLengthFromBytes(headerEnd);
        } on FormatException catch (e, st) {
          _streamCtl.addError(e, st);
          unawaited(_subscription.cancel());
          unawaited(_streamCtl.close());
          break;
        }
        _readIndex = headerEnd;
        _scanIndex = headerEnd;
        _headerMode = false;
      } else {
        if (_writeIndex - _readIndex < _contentLength) {
          break; // Message body is not yet complete
        }

        try {
          final bodyStr = utf8.decoder.convert(
            _buffer,
            _readIndex,
            _readIndex + _contentLength,
          );
          _streamCtl.add(jsonDecode(bodyStr));
        } on FormatException catch (e, st) {
          _streamCtl.addError(e, st);
        }

        _readIndex += _contentLength;
        _scanIndex = _readIndex;
        _headerMode = true;
        _contentLength = -1;
      }
    }

    // Buffer hysteresis: retain up to 64 KB to avoid saw-tooth reallocations
    // on medium frames, and shrink oversized buffers back to 64 KB even when a
    // small pipelined tail remains unread.
    final remaining = _writeIndex - _readIndex;
    if (remaining == 0) {
      _readIndex = 0;
      _writeIndex = 0;
      _scanIndex = 0;
      if (_buffer.length > _kMaxRetainedBufferSize) {
        _buffer = Uint8List(_kMaxRetainedBufferSize);
      }
    } else if (_buffer.length > _kMaxRetainedBufferSize &&
        remaining <= _kInitialBufferSize) {
      final shrunk = Uint8List(_kMaxRetainedBufferSize)
        ..setRange(0, remaining, _buffer, _readIndex);
      _buffer = shrunk;
      _scanIndex = math.max(0, _scanIndex - _readIndex);
      _readIndex = 0;
      _writeIndex = remaining;
    }
  }

  /// Incrementally scans only newly received bytes for the `\r\n\r\n` header
  /// terminator so chunked headers are scanned in O(N) total time.
  int _findHeaderEnd() {
    final start = math.max(_readIndex, _scanIndex - 3);
    final limit = _writeIndex - 3;
    for (var i = start; i < limit; i++) {
      if (_buffer[i] == 13 && // \r
          _buffer[i + 1] == 10 && // \n
          _buffer[i + 2] == 13 && // \r
          _buffer[i + 3] == 10) {
        // \n
        return i + 4;
      }
    }
    _scanIndex = math.max(_readIndex, _writeIndex);
    return -1;
  }

  /// Parses `Content-Length` line by line from `[_readIndex, headerEnd - 2)`.
  ///
  /// Matches `content-length:` case-insensitively only at the start of a
  /// header line (rejecting `X-Content-Length:`), rejects trailing
  /// non-whitespace junk after digits, and rejects conflicting duplicate
  /// `Content-Length` headers.
  int _parseContentLengthFromBytes(int headerEnd) {
    final contentEnd = headerEnd - 2; // exclude trailing empty line \r\n
    int? parsedLength;
    var lineStart = _readIndex;

    while (lineStart < contentEnd) {
      var lineEnd = lineStart;
      while (lineEnd < contentEnd &&
          !(_buffer[lineEnd] == 13 &&
              lineEnd + 1 < contentEnd &&
              _buffer[lineEnd + 1] == 10)) {
        lineEnd++;
      }

      if (lineEnd - lineStart >= 15 && _isContentLengthPrefix(lineStart)) {
        var pos = lineStart + 15;
        while (pos < lineEnd && (_buffer[pos] == 32 || _buffer[pos] == 9)) {
          pos++;
        }

        final digitsStart = pos;
        var length = 0;
        while (pos < lineEnd && _buffer[pos] >= 48 && _buffer[pos] <= 57) {
          length = length * 10 + (_buffer[pos] - 48);
          if (length > kMaxMessageSize) {
            throw FormatException(
              'Content-Length $length exceeds limit of $kMaxMessageSize bytes',
            );
          }
          pos++;
        }

        if (pos == digitsStart) {
          throw const FormatException(
            'Content-Length header missing or malformed',
          );
        }

        // Only optional horizontal whitespace (space / tab) may trail digits.
        while (pos < lineEnd && (_buffer[pos] == 32 || _buffer[pos] == 9)) {
          pos++;
        }
        if (pos != lineEnd) {
          throw const FormatException(
            'Content-Length header contains unexpected trailing characters',
          );
        }

        if (parsedLength != null && parsedLength != length) {
          throw const FormatException(
            'Conflicting duplicate Content-Length headers',
          );
        }
        parsedLength = length;
      }

      lineStart = lineEnd + 2;
    }

    if (parsedLength == null) {
      throw const FormatException('Content-Length header missing or malformed');
    }
    return parsedLength;
  }

  bool _isContentLengthPrefix(int index) {
    const chars = [
      99, 111, 110, 116, 101, 110, 116, 45, 108, 101, 110, 103, 116, 104, 58, //
    ];
    for (var i = 0; i < chars.length; i++) {
      final b = _buffer[index + i];
      final t = chars[i];

      if (b != t && (t < 97 || t > 122 || (b | 32) != t)) {
        return false;
      }
    }

    return true;
  }
}

// Outgoing — Content-Length writer

final class _LspMessageSink implements StreamSink<Object?> {
  _LspMessageSink(this._byteSink, {this.onClosed});

  static const int _kSingleFrameCopyLimit = 64 * 1024; // 64KB

  final StreamSink<List<int>> _byteSink;
  final FutureOr<void> Function()? onClosed;
  static final _encoder = JsonUtf8Encoder();

  @override
  void add(Object? event) {
    final body = _encoder.convert(event);
    final headerBytes = ascii.encode('Content-Length: ${body.length}\r\n\r\n');
    if (body.length <= _kSingleFrameCopyLimit) {
      final frame = Uint8List(headerBytes.length + body.length)
        ..setAll(0, headerBytes)
        ..setAll(headerBytes.length, body);
      _byteSink.add(frame);
    } else {
      // Avoid allocating and copying a second multi-MB buffer just to prepend
      // the short ASCII Content-Length header.
      _byteSink
        ..add(headerBytes)
        ..add(body);
    }
  }

  @override
  void addError(Object error, [StackTrace? stackTrace]) =>
      _byteSink.addError(error, stackTrace);

  @override
  Future<void> addStream(Stream<Object?> stream) async {
    await for (final event in stream) {
      add(event);
    }
  }

  @override
  Future<void> close() async {
    if (onClosed != null) {
      final result = onClosed!();
      if (result is Future) {
        await result;
      }
    }
    await _byteSink.close();
  }

  @override
  Future<void> get done => _byteSink.done;
}
