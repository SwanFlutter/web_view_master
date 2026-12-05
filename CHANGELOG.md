# Changelog

All notable changes to this project are documented in this file.

## [1.0.0] - 2026-12-05

### Added
- Navigation interception through `onNavigationRequest`, with `navigate` and
  `prevent` decisions.
- `onCreateWindow` support for handling `target="_blank"` and `window.open()`
  requests where supported.
- Windows WebView2 controls for bounds, visibility, custom user agents, cache,
  cookies, JavaScript, CSS injection, page analytics, text search, screenshots,
  and navigation errors.
- `WebViewSettings.blockExternalSchemes` for Windows, enabled by default.
- An example app with a bundled navigation-test page, platform selector,
  settings controls, and a live WebView event log.

### Changed
- Navigation and popup callbacks return `Future<NavigationDecision>`.
- Native Android, iOS, and macOS host implementations now match the
  async/suspending Pigeon API.
- Windows reports navigation failures and keeps its native WebView aligned
  with the Flutter widget, hiding it when an overlay or another route covers it.
- The `WebViewWidget` has safe defaults that allow navigation and popup
  requests when no callback is supplied.

### Fixed
- Windows external URI schemes such as `myapp://`, `tel:`, `mailto:`, and
  `intent://` are intercepted instead of being handed to the operating system.
- Windows `window.open()` and target-window requests now honor the Dart
  decision, including blank popups and POST targets.
- WebView settings and lifecycle callbacks are applied before the first
  Windows navigation so initial events are not missed.
- The example's bundled HTML page no longer requests a fake `.local` hostname.

### Platform notes
- Linux is not implemented; its plugin methods return an explicit unsupported
  error.
- Feature availability differs by platform. See the platform matrix and API
  notes in the README.
