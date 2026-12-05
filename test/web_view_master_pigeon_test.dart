import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:web_view_master/web_view_master_pigeon.dart';
import 'package:web_view_master/src/messages.g.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('getPlatformVersion', () async {
    final api = FakeWebViewMasterPluginApi(platformVersion: '42');
    final plugin = PigeonWebViewMaster(api: api);

    expect(await plugin.getPlatformVersion(), '42');
  });
}

/// Fake implementation of the Pigeon API that provides a pre-set response.
class FakeWebViewMasterPluginApi implements WebViewMasterPluginApi {
  FakeWebViewMasterPluginApi({required this.platformVersion});

  final String platformVersion;

  @override
  Future<String> getPlatformVersion() async {
    return platformVersion;
  }

  @override
  // ignore: non_constant_identifier_names
  BinaryMessenger? get pigeonVar_binaryMessenger => null;

  @override
  // ignore: non_constant_identifier_names
  String get pigeonVar_messageChannelSuffix => '';
}
