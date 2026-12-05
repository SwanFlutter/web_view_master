
# WebView Master

[![pub package](https://img.shields.io/pub/v/web_view_master.svg)](https://pub.dev/packages/web_view_master)
[![Pub Points](https://img.shields.io/pub/points/web_view_master)](https://pub.dev/packages/web_view_master/score)
[![Popularity](https://img.shields.io/pub/popularity/web_view_master)](https://pub.dev/packages/web_view_master)
[![Pub Likes](https://img.shields.io/pub/likes/web_view_master)](https://pub.dev/packages/web_view_master)
[![GitHub issues](https://img.shields.io/github/issues/SwanFlutter/web_view_master)](https://github.com/SwanFlutter/web_view_master/issues)
[![GitHub forks](https://img.shields.io/github/forks/SwanFlutter/web_view_master)](https://github.com/SwanFlutter/web_view_master/network/members)
[![GitHub stars](https://img.shields.io/github/stars/SwanFlutter/web_view_master?style=social)](https://github.com/SwanFlutter/web_view_master/stargazers)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)
[![Flutter Platform](https://img.shields.io/badge/platform-android%20%7C%20ios%20%7C%20macos%20%7C%20windows-lightgrey)](https://pub.dev/packages/web_view_master)

A Flutter WebView plugin for Android, iOS, macOS, and Windows. Linux is not
implemented yet.

---

<img width="1024" height="1024" alt="Copilot_20260901_075458" src="https://github.com/user-attachments/assets/4acd9d75-30a7-4830-a2f9-d1deff166893" />




## Features

- Native WebViews: Android `android.webkit.WebView`, Apple `WKWebView`, and
  Windows WebView2.
- Load URLs with headers or render an HTML string.
- Run JavaScript, inject CSS, inspect selected text, and query page analytics.
- Observe page lifecycle, progress, resource errors, and navigation requests.
- Intercept `target="_blank"` and `window.open()` requests where supported.
- Controller utilities for history, cache, cookies, screenshots, and page
  sharing. Availability and behavior vary by platform.
- Custom loading and error widgets.
- Native notification helpers. Notification behavior and permission flows vary
  by platform; see [Platform Support](#platform-support).

## Installation

### 🚀 **Super Simple Installation**

1. Add this to your package's `pubspec.yaml` file:

```yaml
dependencies:
  web_view_master: ^1.0.0
```

2. Run:

```bash
flutter pub get
```

3. **That's it!** 🎉
   - All permissions are automatically configured
   - No additional setup required
   - Ready to use immediately

## Permissions

The Android plugin manifest adds the Internet and notification permissions,
along with camera, microphone, location, and storage declarations. Android
runtime permissions may still require user consent. The plugin does not expose
a general WebView permission-request callback for camera, microphone, or
location, so adding a manifest permission alone does not guarantee those web
features will work.

On iOS, add the relevant usage-description keys to the app's `Info.plist` if
your app uses protected resources through web content:

```xml
<!-- Only if your web content uses camera -->
<key>NSCameraUsageDescription</key>
<string>This app needs camera access for web-based camera features</string>

<!-- Only if your web content uses microphone -->
<key>NSMicrophoneUsageDescription</key>
<string>This app needs microphone access for web-based audio features</string>

<!-- Only if your web content uses location -->
<key>NSLocationWhenInUseUsageDescription</key>
<string>This app needs location access for web-based location features</string>
```

Basic WebView use does not require these usage-description keys. macOS apps
that load remote content may need the network-client entitlement; see
[macOS setup](#macos).

## Usage

### Basic Usage

```dart
import 'package:flutter/material.dart';
import 'package:web_view_master/web_view_master.dart';

class MyWebView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('WebView Master')),
      body: WebViewWidget(
        initialUrl: 'https://flutter.dev',
        onWebViewCreated: (WebViewController controller) {
          // WebView is ready to use
        },
        onPageFinished: (String url) {
          print('Page finished loading: $url');
        },
      ),
    );
  }
}
```

### Advanced Usage with Controller

```dart
class AdvancedWebView extends StatefulWidget {
  @override
  _AdvancedWebViewState createState() => _AdvancedWebViewState();
}

class _AdvancedWebViewState extends State<AdvancedWebView> {
  WebViewController? _controller;
  bool _isLoading = false;
  int _progress = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Advanced WebView'),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () => _controller?.reload(),
          ),
          IconButton(
            icon: Icon(Icons.arrow_back),
            onPressed: () => _controller?.goBack(),
          ),
          IconButton(
            icon: Icon(Icons.arrow_forward),
            onPressed: () => _controller?.goForward(),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_isLoading)
            LinearProgressIndicator(value: _progress / 100),
          Expanded(
            child: WebViewWidget(
              initialUrl: 'https://flutter.dev',
              settings: WebViewSettings(
                enableJavaScript: true,
                enableDomStorage: true,
                enableZoom: true,
                userAgent: 'MyApp/1.0',
              ),
              onWebViewCreated: (controller) {
                _controller = controller;
              },
              onPageStarted: (url) {
                setState(() => _isLoading = true);
              },
              onPageFinished: (url) {
                setState(() => _isLoading = false);
              },
              onProgressChanged: (progress) {
                setState(() => _progress = progress.progress);
              },
              onWebResourceError: (error) {
                print('Error: ${error.description}');
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _executeJavaScript,
        child: Icon(Icons.code),
      ),
    );
  }

  void _executeJavaScript() async {
    if (_controller != null) {
      final result = await _controller!.evaluateJavaScript('document.title');
      print('Page title: $result');
    }
  }
}
```

### Navigation Control

Control which URLs the WebView is allowed to navigate to, and intercept new-window requests:

```dart
WebViewWidget(
  initialUrl: 'https://example.com',

  // Called for every main-frame navigation.
  // Return NavigationDecision.prevent to block,
  // NavigationDecision.navigate to allow.
  onNavigationRequest: (req) async {
    if (req.url.contains('ads.com')) return NavigationDecision.prevent;
    return NavigationDecision.navigate;
  },

  // Called when a page tries to open a new window
  // (target="_blank" links, window.open(), etc.).
  // Return NavigationDecision.navigate to load the URL
  // inside this WebView instead of an external browser.
  onCreateWindow: (req) async {
    // Allow all popups to open inside this WebView
    return NavigationDecision.navigate;
  },
)
```

### Custom Headers and POST Requests

```dart
// Load URL with custom headers
_controller?.loadUrl(
  'https://api.example.com/data',
  headers: {
    'Authorization': 'Bearer your-token',
    'Content-Type': 'application/json',
  },
);

// Load HTML content
_controller?.loadHtmlString(
  '<html><body><h1>Hello World!</h1></body></html>',
  baseUrl: 'https://example.com',
);
```

### JavaScript Execution

```dart
// Execute JavaScript and get result
final result = await _controller?.evaluateJavaScript('''
  (function() {
    return {
      title: document.title,
      url: window.location.href,
      userAgent: navigator.userAgent
    };
  })();
''');

print('JavaScript result: $result');
```

### Complete Example with Notifications

```dart
import 'package:flutter/material.dart';
import 'package:web_view_master/web_view_master.dart';

class WebViewWithNotifications extends StatefulWidget {
  @override
  _WebViewWithNotificationsState createState() => _WebViewWithNotificationsState();
}

class _WebViewWithNotificationsState extends State<WebViewWithNotifications> {
  WebViewController? _controller;
  bool _notificationsEnabled = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('WebView with Notifications'),
        actions: [
          IconButton(
            icon: Icon(_notificationsEnabled ? Icons.notifications : Icons.notifications_off),
            onPressed: _toggleNotifications,
          ),
        ],
      ),
      body: WebViewWidget(
        initialUrl: 'https://example.com',
        onWebViewCreated: (controller) {
          _controller = controller;
        },
        onPageFinished: (url) async {
          if (_controller != null && !_notificationsEnabled) {
            await _enableNotifications();
          }
        },
      ),
    );
  }

  Future<void> _toggleNotifications() async {
    if (_controller == null) return;

    if (_notificationsEnabled) {
      await _controller!.disableWebNotifications();
      setState(() => _notificationsEnabled = false);
    } else {
      await _enableNotifications();
    }
  }

  Future<void> _enableNotifications() async {
    if (_controller == null) return;

    final permission =
        await _controller!.requestNotificationPermission();
    if (permission != 'granted') return;

    final enabled = await _controller!.enableWebNotifications();
    setState(() => _notificationsEnabled = enabled);
  }
}
```

### Notifications

Notification support depends on the native platform and OS permission. Request
permission explicitly where required, then enable the WebView integration:

```dart
final status = await controller.requestNotificationPermission();
debugPrint('Notification permission: $status');

if (status == 'granted') {
  final enabled = await controller.enableWebNotifications();
  debugPrint('Web notifications enabled: $enabled');
}
```

`requestNotificationPermission()` may return `requested` on Android while the
system prompt is pending. Check `hasNotificationPermission()` again after the
user responds. `NotificationHelper.requestPermission()` returns `true` only
when permission is already granted; it returns `false` for denied or pending
requests.

`onWebNotificationReceived` is available on `WebViewWidget`, but the current
native backends do not emit this callback yet. `WebNotification` can still be
used to send a notification through `NotificationHelper`.

The helper can also send a native notification directly:

```dart
if (!await NotificationHelper.areNotificationsEnabled()) {
  final granted = await NotificationHelper.requestPermission();
  if (!granted) return; // On Android, the system prompt may still be pending.
}
await NotificationHelper.initialize();

await NotificationHelper.showWebNotification(
  WebNotification(
    title: 'Payment update',
    body: 'Your payment was received.',
    origin: 'my-app',
    tag: 'payment',
  ),
);

await NotificationHelper.showImageNotification(
  title: 'Receipt',
  message: 'Your receipt is ready.',
  imageUrl: 'https://example.com/receipt.png',
);

await NotificationHelper.showNotificationWithActions(
  title: 'Payment complete',
  message: 'Choose what to do next.',
  actions: [
    {'title': 'View receipt', 'route': '/receipt'},
    {'title': 'Close', 'route': '/close'},
  ],
);
```

The helper logs native errors and its display methods return `Future<void>`;
they do not report delivery confirmation to the caller. Notification APIs are
not implemented on Linux and some operations are platform-specific.

## API Reference

### `WebViewMaster`

| Member | Return type | Description |
|---|---|---|
| `getPlatformVersion()` | `Future<String?>` | Return the host OS version, or `null` if unavailable. |
| `createController(...)` | `Future<WebViewController>` | Static convenience wrapper around `WebViewController.create`. |

```dart
final version = await WebViewMaster().getPlatformVersion();
debugPrint('Running on $version');
```

### `WebViewWidget`

| Property | Type | Description |
|---|---|---|
| `initialUrl` | `String` | URL loaded when the native WebView is created. Use `about:blank` when you will immediately call `loadHtmlString`. |
| `headers` | `Map<String, String>?` | Headers for the initial URL request. |
| `settings` | `WebViewSettings?` | Initial WebView configuration. |
| `onWebViewCreated` | `Function(WebViewController)?` | Receives the controller after creation. |
| `onPageStarted` / `onPageFinished` | `Function(String)?` | Page lifecycle callbacks. |
| `onProgressChanged` | `Function(WebViewProgress)?` | Receives a progress value from 0 to 100. |
| `onWebResourceError` | `Function(WebViewError)?` | Receives a platform-reported resource/navigation error. Codes and descriptions can differ by platform. |
| `onNavigationRequest` | `Future<NavigationDecision> Function(NavigationRequest)?` | Decide whether to allow or block a main-frame navigation. |
| `onCreateWindow` | `Future<NavigationDecision> Function(CreateWindowRequest)?` | Android and Windows: decide whether to discard a popup or load its URL in this WebView. |
| `onWebNotificationReceived` | `Function(WebNotification)?` | Reserved callback; current native backends do not emit it yet. |
| `showLoadingIndicator` | `bool` | Show the built-in loading overlay while loading. |
| `loadingWidget` | `Widget?` | Replace the initial loading widget. |
| `errorWidget` | `Widget Function(WebViewError)?` | Replace the built-in error screen. |
| `backgroundColor` | `Color?` | Background shown behind the WebView. |

```dart
WebViewWidget(
  initialUrl: 'https://example.com',
  showLoadingIndicator: true,
  loadingWidget: const Center(child: CircularProgressIndicator()),
  errorWidget: (error) => Center(
    child: Text('Could not load ${error.url}: ${error.description}'),
  ),
  onNavigationRequest: (request) async {
    if (request.url.startsWith('myapp://')) {
      return NavigationDecision.prevent;
    }
    return NavigationDecision.navigate;
  },
)
```

### `WebViewController`

| Method / property | Return type | Description |
|---|---|---|
| `WebViewController.create(...)` | `Future<WebViewController>` | Create a low-level controller and native WebView. Supply callbacks and settings as needed. It does not create a visible platform-view widget. |
| `webViewId` | `int` | Native WebView identifier. |
| `loadUrl(url, {headers})` | `Future<void>` | Navigate to a URL, optionally with request headers. |
| `loadHtmlString(html, {baseUrl})` | `Future<void>` | Render HTML; Android/iOS/macOS use `baseUrl` for relative links. Windows currently ignores it. |
| `evaluateJavaScript(script)` | `Future<String?>` | Run JavaScript and return the platform's string result. |
| `goBack()` / `goForward()` / `reload()` | `Future<void>` | Navigate history or reload. |
| `canGoBack()` / `canGoForward()` | `Future<bool>` | Check navigation history. |
| `getCurrentUrl()` / `getTitle()` | `Future<String?>` | Read current page URL or title. |
| `clearCache()` / `clearCookies()` | `Future<void>` | Clear WebView cache or cookies. Cookie scope may be shared by other WebViews on the same platform. |
| `setUserAgent(userAgent)` | `Future<void>` | Set the WebView user-agent string. |
| `enableWebNotifications()` / `disableWebNotifications()` | `Future<bool>` | Inject a JavaScript notification shim on Android/iOS; macOS returns success without changing behavior, and Windows reports unsupported. This does not emit `onWebNotificationReceived`. |
| `hasNotificationPermission()` | `Future<bool>` | Check the native notification permission. |
| `requestNotificationPermission()` | `Future<String>` | Request permission; returns `granted`, `denied`, or (Android while the prompt is pending) `requested`. |
| `shareCurrentPage()` | `Future<void>` | Android/iOS open the system share sheet; Windows copies the URL to the clipboard; macOS accepts the call but does nothing. |
| `enablePullToRefresh(enabled)` | `Future<void>` | Compatibility API; pull-to-refresh is not implemented on the current native platforms. |
| `findInPage(searchText)` / `clearFindMatches()` | `Future<String?>` / `Future<void>` | Search the current document and clear selection/highlights. Search behavior varies by platform. |
| `takeScreenshot()` | `Future<String?>` | Capture the WebView as a base64-encoded PNG. |
| `injectCSS(css)` | `Future<void>` | Add a style element to the current document. |
| `getSelectedText()` | `Future<String?>` | Read the current text selection. |
| `getPageAnalytics()` | `Future<Map<String, dynamic>?>` | Read available page/browser properties. Returned keys vary by platform. |
| `isDarkModeEnabled()` | `Future<bool>` | Check the page's `prefers-color-scheme: dark` media query. |
| `setBounds(left, top, right, bottom)` | `Future<void>` | Set physical-pixel bounds; intended for Windows WebView2 integration. |
| `setVisible(visible)` | `Future<void>` | Show/hide the native view; intended for Windows WebView2 integration. `WebViewWidget` manages this automatically. |
| `dispose()` | `void` | Destroy the native WebView and release its resources. |

When using a controller directly, remember to dispose it:

```dart
final controller = await WebViewMaster.createController(
  initialUrl: 'https://example.com',
  onPageFinished: (url) => debugPrint('Loaded $url'),
);
final title = await controller.getTitle();
controller.dispose();
```

With `WebViewWidget`, the widget owns the controller lifecycle; use
`onWebViewCreated` to retain it and do not separately dispose it while the
widget is still mounted.

Other controller operations can be combined as needed:

```dart
await controller.setUserAgent('MyApp/1.0');
final url = await controller.getCurrentUrl();
final title = await controller.getTitle();
final canGoBack = await controller.canGoBack();
final canGoForward = await controller.canGoForward();

await controller.clearCache();
await controller.clearCookies();

if (canGoBack) {
  await controller.goBack();
} else if (canGoForward) {
  await controller.goForward();
} else {
  await controller.reload();
}

debugPrint('$title ($url)');
```

`setBounds()` and `setVisible()` are low-level Windows-only controls. Normal
applications should let `WebViewWidget` manage them.

For custom Windows embedding only, the bounds use physical-pixel edge
coordinates (`right` and `bottom`, not width and height):

```dart
await controller.setBounds(0, 0, 800, 600);
await controller.setVisible(true);
```

### `WebViewSettings`

| Property | Type | Default | Current behavior |
|---|---|---:|---|
| `enableJavaScript` | `bool` | `true` | Applied by Android, iOS, macOS, and Windows. |
| `enableDomStorage` | `bool` | `true` | Applied on Android; WKWebView manages storage itself. Windows currently ignores this value. |
| `userAgent` | `String?` | `null` | Applied where the native implementation supports it. |
| `supportMultipleWindows` | `bool` | `false` | Controls popup support on Windows. Android currently enables native popup support regardless of this value; iOS/macOS do not implement popup callbacks. |
| `blockExternalSchemes` | `bool` | `true` | Windows-only control for schemes WebView2 cannot render. |
| `enableZoom` | `bool` | `true` | Present in the Dart settings model, but not currently forwarded through the native create API. |
| `enableBuiltInZoomControls`, `displayZoomControls` | `bool` | `false` | Present in the Dart settings model, but not currently forwarded through the native create API. |
| `allowFileAccess`, `allowContentAccess` | `bool` | `true` | Present in the Dart settings model, but not currently forwarded through the native create API. |
| `allowFileAccessFromFileURLs`, `allowUniversalAccessFromFileURLs` | `bool` | `false` | Present in the Dart settings model, but not currently forwarded through the native create API. |
| `enableSafeBrowsing` | `bool` | `true` | Present in the Dart settings model, but not currently forwarded through the native create API. |
| `toMap()` | `Map<String, dynamic>` | — | Serialize the settings object. This does not mean every field is applied by each native backend. |

Only the settings that are carried in the native create message affect native
configuration. Unsupported/reserved settings are listed explicitly above so
they are not mistaken for active security controls.

On Android, the native implementation currently enables file/content access and
allows mixed HTTP/HTTPS content regardless of the corresponding Dart settings.
Do not treat the unused settings above as security restrictions; avoid loading
untrusted content.

## Error Handling

Use the callback to log or present errors. Error codes are native and therefore
platform-specific; the numeric examples below are Android WebView error codes.
Windows uses `-10` for a blocked external URI scheme.

```dart
onWebResourceError: (WebViewError error) {
  debugPrint(
    'WebView error ${error.errorCode} for ${error.url}: '
    '${error.description}',
  );
},
```

### `NotificationHelper`

| Method | Return type | Description |
|---|---|---|
| `initialize()` | `Future<bool>` | Check permission and mark the helper initialized if already granted; it does not request permission. |
| `showWebNotification(notification)` | `Future<void>` | Ask the native platform to display a notification. |
| `areNotificationsEnabled()` | `Future<bool>` | Check the current native permission state. |
| `requestPermission()` | `Future<bool>` | Request permission; returns `true` only when the result is `granted`. |
| `showImageNotification({title, message, imageUrl})` | `Future<void>` | Display an image notification where supported. |
| `showNotificationWithActions({title, message, actions})` | `Future<void>` | Display a notification with action maps (`title` and `route`) where supported. |

These helper methods log errors internally; the display methods do not return a
delivery result. Native notification methods are not implemented on Windows or
Linux.

### WebNotification Class

| Property | Type | Description |
|----------|------|-------------|
| `origin` | `String?` | The origin of the notification |
| `title` | `String?` | The notification title |
| `body` | `String?` | The notification body text |
| `tag` | `String?` | The notification tag for grouping |

### Other public models

| Type | Members / behavior |
|---|---|
| `NavigationDecision` | `navigate` allows a request; `prevent` blocks it. |
| `NavigationRequest` | `url`, `isForMainFrame`. Passed to `onNavigationRequest`. |
| `CreateWindowRequest` | `url`, `isDialog`, `isUserGesture`. Passed to `onCreateWindow`; `url` may be empty for a blank popup. |
| `WebViewProgress` | `progress` (0–100) and `url`; the URL may be empty on some platforms. |
| `WebViewError` | `url`, `errorCode`, `description`. Native error codes are platform-specific. |
| `WebViewRequest` | Data model with `url`, `headers`, `method`, and `body`, plus `toMap()`. It is not currently accepted by a controller method. |
| `WebViewCookie` | Cookie data model with `toMap()` and `fromMap()`; it is not currently accepted by a controller method. |

```dart
import 'dart:convert';
import 'dart:typed_data';

final request = WebViewRequest(
  url: 'https://example.com',
  method: 'POST',
  headers: {'Content-Type': 'text/plain'},
  body: Uint8List.fromList(utf8.encode('example')),
);
final requestMap = request.toMap();

final cookie = WebViewCookie.fromMap({
  'name': 'session',
  'value': 'abc123',
  'domain': 'example.com',
});
final cookieMap = cookie.toMap();
```

`WebViewRequest` and `WebViewCookie` are serialization models only; the
controller does not currently accept them for requests or cookie management.

### `WebViewMasterPlatform`

`WebViewMasterPlatform.instance` is the public extension point for custom
platform implementations. Its low-level API mirrors the controller methods
above and adds `createWebView(...)`, `setCallbacks(...)`, `disposeWebView(id)`,
and direct native notification methods:
`showNativeNotification(...)`, `showImageNotification(...)`, and
`showNotificationWithActions(...)`. Most applications should use
`WebViewWidget`, `WebViewController`, or `NotificationHelper` instead.

## Platform Support

| Platform | Minimum version | WebView implementation | Notification notes |
|---|---|---|---|
| Android | API 24 (Android 7.0) | `android.webkit.WebView` | Native notification support; Android 13+ permission may be requested through the controller. |
| iOS | iOS 15 | `WKWebView` | Native notifications use Apple's UserNotifications APIs. The web-notification shim does not emit `onWebNotificationReceived`. |
| macOS | macOS 12 with Swift Package Manager; the CocoaPods spec declares 10.11 | `WKWebView` | Native notification methods exist; WebView notification enable/disable are success stubs. |
| Windows | Windows 10+ and WebView2 Runtime | WebView2 | Native and Web notifications are not implemented. |
| Linux | — | Not implemented | Plugin methods return `Not supported on Linux yet`. |

### Platform Setup

#### Android

The plugin manifest is merged into the app manifest and declares Internet,
network-state, notification, camera, microphone, location, and legacy storage
permissions. Android runtime permissions still require user consent. The
plugin does not currently implement a WebView permission-request delegate for
camera, microphone, or location.

The Android plugin requires API 24 or later. No Android NDK setup is required
by this plugin.

#### iOS

Minimum deployment target: **iOS 15.0**.

WebKit is linked by the plugin. Add the usage-description keys below only if
the app uses these protected resources. This plugin does not currently provide
a general callback for approving WebView camera, microphone, or location
permission requests.

Optional: Add these keys to your `ios/Runner/Info.plist` only if your web content requires them:

```xml
<key>NSCameraUsageDescription</key>
<string>Camera access is needed for web-based camera features.</string>

<key>NSMicrophoneUsageDescription</key>
<string>Microphone access is needed for web-based audio features.</string>

<key>NSLocationWhenInUseUsageDescription</key>
<string>Location access is needed for web-based location features.</string>
```

#### macOS

The Swift package declares macOS 12.0; the CocoaPods spec declares macOS 10.11.
Use a deployment target compatible with the integration method and your
application's Swift toolchain.

WebKit is linked automatically. For sandboxed apps that load remote URLs,
ensure `macos/Runner/DebugProfile.entitlements` and
`macos/Runner/Release.entitlements` include the network-client entitlement:

```xml
<key>com.apple.security.network.client</key>
<true/>
```

#### Windows

Requires **Windows 10 or later** with the [Microsoft Edge WebView2 Runtime](https://developer.microsoft.com/en-us/microsoft-edge/webview2/) installed. The WebView2 SDK is fetched automatically during build via CMake FetchContent.

If WebView2 Runtime is not installed on the target machine, the plugin will fail to initialize. You can bundle the Evergreen Bootstrapper or check at runtime using the WebView2 detection API.

No additional dependencies or manual setup are required. The `WebView2Loader.dll` is copied to the output directory automatically during build.

Windows `shareCurrentPage()` copies the current URL to the clipboard. Native
notifications and Web Notifications are not implemented on Windows.

**Deep links and payment gateways.** WebView2 hands any URI scheme it cannot
render itself — `myapp://`, `tel:`, `mailto:`, `intent://`, bank deep links — to
the operating system, which opens the registered app (usually the default
browser). The plugin blocks that by default, reports the URL through
`onNavigationRequest`, and raises `onWebResourceError` with code `-10`, so a
gateway that returns to your own scheme can be handled in Dart:

```dart
onNavigationRequest: (request) async {
  if (request.url.startsWith('myapp://')) {
    handlePaymentResult(Uri.parse(request.url));
    return NavigationDecision.prevent;
  }
  return NavigationDecision.navigate;
},
```

Set `WebViewSettings(blockExternalSchemes: false)` to get the old behaviour of
letting Windows open such links itself.

**Rendering.** WebView2 draws into its own child window on top of the Flutter
surface, so Flutter widgets cannot be painted over it. Place overlays beside the
WebView (for example in a `Column`) rather than in a `Stack` above it. The
plugin hides the native view automatically while a dialog or another route
covers it.

### Advanced Features

WebView Master includes many advanced features for enhanced user experience:

#### 🔗 Share Current Page

```dart
// Android/iOS: system share sheet. Windows: copy URL. macOS: no-op.
await controller.shareCurrentPage();
```

#### 🔍 Find in Page

```dart
// Search for text in the current page
final result = await controller.findInPage('search term');
print('Search result: $result');

// Clear search highlights
await controller.clearFindMatches();
```

#### 📷 Take Screenshot

```dart
// Capture screenshot of current page
final base64Image = await controller.takeScreenshot();
if (base64Image != null) {
  // Convert base64 to image and display or save
  final bytes = base64Decode(base64Image);
  // Use bytes to create Image widget or save to file
}
```

#### 🎨 Inject Custom CSS

```dart
// Inject custom CSS to modify page appearance
await controller.injectCSS('''
  body {
    background-color: #f0f8ff !important;
    color: #333 !important;
  }

  h1, h2, h3 {
    color: #007bff !important;
    text-shadow: 1px 1px 2px rgba(0,0,0,0.1) !important;
  }
''');
```

#### 📋 Get Selected Text

```dart
// Get currently selected text on the page
final selectedText = await controller.getSelectedText();
if (selectedText != null && selectedText.isNotEmpty) {
  print('Selected text: $selectedText');
}
```

#### 📊 Page Analytics

```dart
// Get comprehensive analytics about the current page
final analytics = await controller.getPageAnalytics();
if (analytics != null) {
  print('Page URL: ${analytics['url']}');
  print('Page Title: ${analytics['title']}');
  print('Screen Size: ${analytics['screenWidth']}x${analytics['screenHeight']}');
  // Available keys vary by platform.
}
```

#### 🌙 Dark Mode Detection

```dart
// Check if the page has dark mode enabled
final isDarkMode = await controller.isDarkModeEnabled();
print('Dark mode: ${isDarkMode ? 'enabled' : 'disabled'}');
```

#### Pull-to-refresh compatibility method

```dart
// API retained for compatibility; currently a no-op on supported platforms.
await controller.enablePullToRefresh(true);
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support

If you encounter any issues or have questions, please file an issue on the [GitHub repository](https://github.com/SwanFlutter/web_view_master/issues).

