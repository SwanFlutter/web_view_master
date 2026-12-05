package com.example.web_view_master

import io.flutter.embedding.engine.plugins.FlutterPlugin

/** WebViewMasterPlugin */
class WebViewMasterPlugin :
    FlutterPlugin,
    WebViewMasterPluginApi {
    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        WebViewMasterPluginApi.setUp(flutterPluginBinding.binaryMessenger, this)
    }

    override fun getPlatformVersion(): String = "Android ${android.os.Build.VERSION.RELEASE}"

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        WebViewMasterPluginApi.setUp(binding.binaryMessenger, null)
    }
}
