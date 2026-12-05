#include "include/web_view_master/web_view_master_plugin.h"

#include <flutter_linux/flutter_linux.h>
#include <gtk/gtk.h>
#include <sys/utsname.h>

#include <cstring>

#include "messages.g.h"
#include "web_view_master_plugin_private.h"

#define WEB_VIEW_MASTER_PLUGIN(obj) \
  (G_TYPE_CHECK_INSTANCE_CAST((obj), web_view_master_plugin_get_type(), \
                              WebViewMasterPlugin))

struct _WebViewMasterPlugin {
  GObject parent_instance;
};

G_DEFINE_TYPE(WebViewMasterPlugin, web_view_master_plugin, g_object_get_type())

gchar* web_view_master_plugin_get_platform_version() {
  struct utsname uname_data = {};
  uname(&uname_data);
  return g_strdup_printf("Linux %s", uname_data.version);
}

static WebViewMasterWebViewMasterPluginApiGetPlatformVersionResponse *handle_get_platform_version(gpointer user_data) {
  // The plugin instance is unused in this simple example, but more complex
  // plugins may have plugin state to access here.
  // WebViewMasterPlugin* self = WEB_VIEW_MASTER_PLUGIN(user_data);

  g_autofree gchar *version = web_view_master_plugin_get_platform_version();
  return web_view_master_web_view_master_plugin_api_get_platform_version_response_new(version);
}

static void web_view_master_plugin_dispose(GObject* object) {
  G_OBJECT_CLASS(web_view_master_plugin_parent_class)->dispose(object);
}

static void web_view_master_plugin_class_init(WebViewMasterPluginClass* klass) {
  G_OBJECT_CLASS(klass)->dispose = web_view_master_plugin_dispose;
}

static void web_view_master_plugin_init(WebViewMasterPlugin* self) {}

void web_view_master_plugin_register_with_registrar(FlPluginRegistrar* registrar) {
  WebViewMasterPlugin* plugin = WEB_VIEW_MASTER_PLUGIN(
      g_object_new(web_view_master_plugin_get_type(), nullptr));

  static WebViewMasterWebViewMasterPluginApiVTable api_vtable = {
    .get_platform_version = handle_get_platform_version
  };
  web_view_master_web_view_master_plugin_api_set_method_handlers(
    fl_plugin_registrar_get_messenger(registrar), nullptr,
    &api_vtable, g_object_ref(plugin), g_object_unref);

  g_object_unref(plugin);
}
