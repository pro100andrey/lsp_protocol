import '../generated/models/methods.dart';

/// Identifies which side of the LSP protocol an endpoint implements.
///
/// The allowed incoming methods during handshake differ between servers and
/// clients: for example, a server may send `window/logMessage` or
/// `window/showMessageRequest` to a client while the client is awaiting the
/// `initialize` response.
enum LspRole {
  /// The endpoint implements an LSP server (handles client→server messages).
  server,

  /// The endpoint implements an LSP client (handles server→client messages).
  client,
}

/// Represents the lifecycle states of an LSP endpoint.
///
/// The LSP protocol defines a strict state machine that governs which
/// requests and notifications are valid at each stage of the endpoint's
/// lifecycle.
///
/// ## State Machine
///
/// ```
/// ┌─────────────────┐
/// │  uninitialized  │ ← Endpoint starts here
/// └────────┬────────┘
///          │ initialize request
///          ▼
/// ┌─────────────────┐
/// │  initializing   │ ← Processing/awaiting initialize
/// └────────┬────────┘
///          │ initialize response sent/received
///          ▼
/// ┌─────────────────┐
/// │   initialized   │ ← Fully operational
/// └────────┬────────┘
///          │ shutdown request
///          ▼
/// ┌─────────────────┐
/// │ shuttingDown    │ ← Processing/awaiting shutdown
/// └────────┬────────┘
///          │ exit notification
///          ▼
/// ┌─────────────────┐
/// │    exited       │ ← Endpoint shutting down
/// └─────────────────┘
/// ```
///
/// ## Server State Rules
///
/// | State | Allowed Requests | Allowed Notifications |
/// |-------|-----------------|----------------------|
/// | `uninitialized` | `initialize` only | `exit`, `$/cancelRequest` |
/// | `initializing` | None | `exit`, `$/cancelRequest`, `window/workDoneProgress/cancel` |
/// | `initialized` | All except `initialize` | All |
/// | `shuttingDown` | None | `exit`, `$/cancelRequest` |
/// | `exited` | None | None |
///
/// State transitions are managed automatically by the connection when
/// handling requests and notifications. Handlers should never manually
/// change the state — use the state machine as a read-only indicator
/// of where the endpoint is in its lifecycle.
enum LspState {
  /// The endpoint has started but has not yet started the `initialize`
  /// handshake.
  uninitialized,

  /// The `initialize` request is currently in flight / being processed.
  initializing,

  /// The `initialize` handshake completed and the endpoint is fully
  /// operational.
  initialized,

  /// The endpoint has received/sent a `shutdown` request and is waiting for
  /// `exit`.
  shuttingDown,

  /// The endpoint has received/sent an `exit` notification and has stopped
  /// processing messages.
  exited,
}

/// Helper extension on [LspState] to validate allowed incoming messages for
/// both server and client roles.
extension LspStateExtension on LspState {
  /// Returns whether an incoming client→server request with [method] is
  /// allowed in this state.
  bool isRequestAllowed(RequestMethod method) {
    switch (this) {
      case .uninitialized:
        return method == .initialize;
      case .initializing:
        return false;
      case .initialized:
        return method != .initialize;
      case .shuttingDown:
        return false;
      case .exited:
        return false;
    }
  }

  /// Returns whether an incoming client→server notification with [method] is
  /// allowed in this state.
  bool isNotificationAllowed(NotificationMethod method) {
    switch (this) {
      case .uninitialized:
        return method == .exit || method == .cancelRequest;
      case .initializing:
        return method == .exit ||
            method == .cancelRequest ||
            method == .workDoneProgressCancel;
      case .initialized:
        return true;
      case .shuttingDown:
        return method == .exit || method == .cancelRequest;
      case .exited:
        return false;
    }
  }

  /// Returns whether an incoming server→client request with [method] is
  /// allowed in this state.
  ///
  /// Per LSP 3.17, while the client is awaiting the `initialize` response
  /// ([LspState.initializing]), servers may send `window/showMessageRequest`
  /// and `window/workDoneProgress/create`.
  bool isClientRequestAllowed(RequestMethod method) {
    switch (this) {
      case .uninitialized:
        return false;
      case .initializing:
        return method == .showMessageRequest ||
            method == .workDoneProgressCreate;
      case .initialized:
        return true;
      case .shuttingDown:
        return false;
      case .exited:
        return false;
    }
  }

  /// Returns whether an incoming server→client notification with [method] is
  /// allowed in this state.
  ///
  /// Per LSP 3.17, while the client is awaiting the `initialize` response
  /// ([LspState.initializing]), servers may send `window/showMessage`,
  /// `window/logMessage`, `telemetry/event`, `$/progress`, `$/logTrace`, and
  /// `$/cancelRequest`.
  bool isClientNotificationAllowed(NotificationMethod method) {
    switch (this) {
      case .uninitialized:
        return method == .cancelRequest;
      case .initializing:
        return method == .showMessage ||
            method == .logMessage ||
            method == .event ||
            method == .progress ||
            method == .logTrace ||
            method == .cancelRequest;
      case .initialized:
        return true;
      case .shuttingDown:
        return method == .cancelRequest;
      case .exited:
        return false;
    }
  }
}
