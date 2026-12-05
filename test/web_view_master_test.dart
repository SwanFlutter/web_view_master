import 'package:flutter_test/flutter_test.dart';
import 'package:web_view_master/web_view_master.dart';
import 'package:web_view_master/web_view_master_pigeon.dart';
import 'package:web_view_master/web_view_master_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockWebViewMasterPlatform
    with MockPlatformInterfaceMixin
    implements WebViewMasterPlatform {
  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final initialPlatform = WebViewMasterPlatform.instance;

  test('PigeonWebViewMaster is the default instance', () {
    expect(initialPlatform, isInstanceOf<PigeonWebViewMaster>());
  });

  test('getPlatformVersion', () async {
    WebViewMaster webViewMasterPlugin = WebViewMaster();
    MockWebViewMasterPlatform fakePlatform = MockWebViewMasterPlatform();
    WebViewMasterPlatform.instance = fakePlatform;

    expect(await webViewMasterPlugin.getPlatformVersion(), '42');
  });
}
