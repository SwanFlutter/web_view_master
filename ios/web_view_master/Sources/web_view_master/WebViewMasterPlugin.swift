import Flutter
import UIKit

public class WebViewMasterPlugin: NSObject, FlutterPlugin, WebViewMasterPluginApi {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let instance = WebViewMasterPlugin()
    WebViewMasterPluginApiSetup.setUp(binaryMessenger: registrar.messenger(), api: instance)
  }

  public func getPlatformVersion() throws -> String {
    return "iOS " + UIDevice.current.systemVersion
  }
}
