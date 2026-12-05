import 'package:flutter/foundation.dart';

import 'web_view_master_platform_interface.dart';
import 'src/messages.g.dart';

/// An implementation of [WebViewMasterPlatform] that uses Pigeon, for
/// non-web platforms.
class PigeonWebViewMaster extends WebViewMasterPlatform {
  /// Creates a new plugin implementation instance.
  PigeonWebViewMaster({@visibleForTesting WebViewMasterPluginApi? api})
    : _hostApi = api ?? WebViewMasterPluginApi();

  final WebViewMasterPluginApi _hostApi;

  @override
  Future<String?> getPlatformVersion() async {
    return _hostApi.getPlatformVersion();
  }
}
