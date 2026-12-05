import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'web_view_master_pigeon.dart';

abstract class WebViewMasterPlatform extends PlatformInterface {
  /// Constructs a WebViewMasterPlatform.
  WebViewMasterPlatform() : super(token: _token);

  static final Object _token = Object();

  static WebViewMasterPlatform _instance = PigeonWebViewMaster();

  /// The instance of [WebViewMasterPlatform] to use.
  ///
  /// Defaults to [PigeonWebViewMaster].
  static WebViewMasterPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [WebViewMasterPlatform] when
  /// they register themselves.
  static set instance(WebViewMasterPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
