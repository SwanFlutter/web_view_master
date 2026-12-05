#ifndef FLUTTER_PLUGIN_WEB_VIEW_MASTER_PLUGIN_H_
#define FLUTTER_PLUGIN_WEB_VIEW_MASTER_PLUGIN_H_

#include <flutter/method_channel.h>
#include <flutter/plugin_registrar_windows.h>

#include <memory>

#include "messages.g.h"

namespace web_view_master {

class WebViewMasterPlugin : public flutter::Plugin, public WebViewMasterPluginApi {
 public:
  static void RegisterWithRegistrar(flutter::PluginRegistrarWindows *registrar);

  WebViewMasterPlugin();

  virtual ~WebViewMasterPlugin();

  // Disallow copy and assign.
  WebViewMasterPlugin(const WebViewMasterPlugin&) = delete;
  WebViewMasterPlugin& operator=(const WebViewMasterPlugin&) = delete;

  ErrorOr<std::string> GetPlatformVersion() override;
};

}  // namespace web_view_master

#endif  // FLUTTER_PLUGIN_WEB_VIEW_MASTER_PLUGIN_H_
