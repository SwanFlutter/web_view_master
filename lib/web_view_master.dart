
import 'web_view_master_platform_interface.dart';

class WebViewMaster {
  Future<String?> getPlatformVersion() {
    return WebViewMasterPlatform.instance.getPlatformVersion();
  }
}
