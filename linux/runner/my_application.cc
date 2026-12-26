#include "my_application.h"

#include <flutter_linux/flutter_linux.h>

#include "flutter/generated_plugin_registrant.h"

namespace {

constexpr char kWindowChromeChannel[] = "soco/window_chrome";
constexpr char kLightBackgroundHex[] = "#F7F6F3";
constexpr char kDarkBackgroundHex[] = "#111110";

constexpr char kLightChromeCss[] = R"(
window.soco-window,
window.soco-window:backdrop {
  background-color: #F7F6F3;
  color: #141413;
}
headerbar.soco-headerbar {
  background-color: #F7F6F3;
  background-image: none;
  color: #141413;
  border-top: none;
  border-left: none;
  border-right: none;
  border-bottom: 1px solid #D8D5CE;
  box-shadow: none;
  text-shadow: none;
  -gtk-icon-shadow: none;
}
headerbar.soco-headerbar:backdrop {
  background-color: #F7F6F3;
  background-image: none;
  color: #66645E;
  border-bottom-color: #D8D5CE;
  box-shadow: none;
}
headerbar.soco-headerbar .title {
  color: #141413;
  font-weight: 600;
}
headerbar.soco-headerbar:backdrop .title {
  color: #66645E;
}
headerbar.soco-headerbar button.titlebutton {
  background-color: transparent;
  background-image: none;
  color: #141413;
  border-color: transparent;
  box-shadow: none;
  text-shadow: none;
  -gtk-icon-shadow: none;
}
headerbar.soco-headerbar button.titlebutton:hover {
  background-color: rgba(20, 20, 19, 0.07);
  background-image: none;
  color: #141413;
}
headerbar.soco-headerbar button.titlebutton:active {
  background-color: rgba(20, 20, 19, 0.12);
  background-image: none;
}
headerbar.soco-headerbar:backdrop button.titlebutton {
  background-color: transparent;
  background-image: none;
  color: #66645E;
  border-color: transparent;
  box-shadow: none;
}
)";

constexpr char kDarkChromeCss[] = R"(
window.soco-window,
window.soco-window:backdrop {
  background-color: #111110;
  color: #F2F0EB;
}
headerbar.soco-headerbar {
  background-color: #111110;
  background-image: none;
  color: #F2F0EB;
  border-top: none;
  border-left: none;
  border-right: none;
  border-bottom: 1px solid #2E2E2A;
  box-shadow: none;
  text-shadow: none;
  -gtk-icon-shadow: none;
}
headerbar.soco-headerbar:backdrop {
  background-color: #111110;
  background-image: none;
  color: #8F8C84;
  border-bottom-color: #2E2E2A;
  box-shadow: none;
}
headerbar.soco-headerbar .title {
  color: #F2F0EB;
  font-weight: 600;
}
headerbar.soco-headerbar:backdrop .title {
  color: #8F8C84;
}
headerbar.soco-headerbar button.titlebutton {
  background-color: transparent;
  background-image: none;
  color: #F2F0EB;
  border-color: transparent;
  box-shadow: none;
  text-shadow: none;
  -gtk-icon-shadow: none;
}
headerbar.soco-headerbar button.titlebutton:hover {
  background-color: rgba(242, 240, 235, 0.08);
  background-image: none;
  color: #F2F0EB;
}
headerbar.soco-headerbar button.titlebutton:active {
  background-color: rgba(242, 240, 235, 0.14);
  background-image: none;
}
headerbar.soco-headerbar:backdrop button.titlebutton {
  background-color: transparent;
  background-image: none;
  color: #8F8C84;
  border-color: transparent;
  box-shadow: none;
}
)";

gboolean detect_initial_dark_preference() {
  GSettingsSchemaSource* source = g_settings_schema_source_get_default();
  if (source != nullptr) {
    g_autoptr(GSettingsSchema) schema = g_settings_schema_source_lookup(
        source, "org.gnome.desktop.interface", TRUE);
    if (schema != nullptr &&
        g_settings_schema_has_key(schema, "color-scheme")) {
      g_autoptr(GSettings) settings =
          g_settings_new("org.gnome.desktop.interface");
      g_autofree gchar* scheme =
          g_settings_get_string(settings, "color-scheme");
      if (g_strcmp0(scheme, "prefer-dark") == 0) {
        return TRUE;
      }
      if (g_strcmp0(scheme, "prefer-light") == 0) {
        return FALSE;
      }
    }
  }

  GtkSettings* gtk_settings = gtk_settings_get_default();
  if (gtk_settings != nullptr) {
    gboolean prefer_dark = FALSE;
    g_autofree gchar* theme_name = nullptr;
    g_object_get(gtk_settings, "gtk-application-prefer-dark-theme",
                 &prefer_dark, "gtk-theme-name", &theme_name, nullptr);
    if (prefer_dark) {
      return TRUE;
    }
    if (theme_name != nullptr &&
        (g_str_has_suffix(theme_name, "-dark") ||
         g_str_has_suffix(theme_name, "-Dark"))) {
      return TRUE;
    }
  }

  return FALSE;
}

}  // namespace

struct _MyApplication {
  GtkApplication parent_instance;
  char** dart_entrypoint_arguments;
  GtkWindow* window;
  GtkHeaderBar* header_bar;
  FlView* view;
  GtkCssProvider* css_provider;
  FlMethodChannel* window_chrome_channel;
};

G_DEFINE_TYPE(MyApplication, my_application, GTK_TYPE_APPLICATION)

static void apply_window_chrome_theme(MyApplication* self, gboolean is_dark) {
  GtkSettings* gtk_settings = gtk_settings_get_default();
  if (gtk_settings != nullptr) {
    g_object_set(gtk_settings, "gtk-application-prefer-dark-theme", is_dark,
                 nullptr);
  }

  if (self->css_provider != nullptr) {
    g_autoptr(GError) error = nullptr;
    const gchar* css = is_dark ? kDarkChromeCss : kLightChromeCss;
    if (!gtk_css_provider_load_from_data(self->css_provider, css, -1, &error)) {
      g_warning("Failed to apply Soco window chrome CSS: %s", error->message);
    }
  }

  if (self->view != nullptr) {
    GdkRGBA background_color;
    gdk_rgba_parse(&background_color,
                   is_dark ? kDarkBackgroundHex : kLightBackgroundHex);
    fl_view_set_background_color(self->view, &background_color);
  }
}

static void window_chrome_method_call_cb(FlMethodChannel* channel,
                                         FlMethodCall* method_call,
                                         gpointer user_data) {
  (void)channel;
  MyApplication* self = MY_APPLICATION(user_data);
  g_autoptr(FlMethodResponse) response = nullptr;

  if (g_strcmp0(fl_method_call_get_name(method_call), "setBrightness") == 0) {
    FlValue* args = fl_method_call_get_args(method_call);
    const gchar* mode = nullptr;
    if (args != nullptr && fl_value_get_type(args) == FL_VALUE_TYPE_STRING) {
      mode = fl_value_get_string(args);
    }

    if (g_strcmp0(mode, "dark") == 0) {
      apply_window_chrome_theme(self, TRUE);
      response = FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
    } else if (g_strcmp0(mode, "light") == 0) {
      apply_window_chrome_theme(self, FALSE);
      response = FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
    } else {
      response = FL_METHOD_RESPONSE(fl_method_error_response_new(
          "INVALID_ARGUMENT", "Expected 'light' or 'dark'.", nullptr));
    }
  } else {
    response = FL_METHOD_RESPONSE(fl_method_not_implemented_response_new());
  }

  g_autoptr(GError) error = nullptr;
  if (!fl_method_call_respond(method_call, response, &error)) {
    g_warning("Failed to send window chrome response: %s", error->message);
  }
}

// Called when first Flutter frame received.
static void first_frame_cb(MyApplication* self, FlView* view) {
  (void)self;
  gtk_widget_show(gtk_widget_get_toplevel(GTK_WIDGET(view)));
}

// Implements GApplication::activate.
static void my_application_activate(GApplication* application) {
  MyApplication* self = MY_APPLICATION(application);

  GtkWindow* window =
      GTK_WINDOW(gtk_application_window_new(GTK_APPLICATION(application)));
  self->window = window;
  gtk_window_set_default_size(window, 1280, 720);
  GdkGeometry geometry = {};
  geometry.min_width = 360;
  geometry.min_height = 560;
  gtk_window_set_geometry_hints(window, nullptr, &geometry, GDK_HINT_MIN_SIZE);
  gtk_window_set_title(window, "Soco");
  gtk_style_context_add_class(gtk_widget_get_style_context(GTK_WIDGET(window)),
                              "soco-window");

  GtkHeaderBar* header_bar = GTK_HEADER_BAR(gtk_header_bar_new());
  self->header_bar = header_bar;
  gtk_header_bar_set_title(header_bar, "Soco");
  gtk_header_bar_set_show_close_button(header_bar, TRUE);
  gtk_style_context_add_class(
      gtk_widget_get_style_context(GTK_WIDGET(header_bar)), "soco-headerbar");
  gtk_widget_show(GTK_WIDGET(header_bar));
  gtk_window_set_titlebar(window, GTK_WIDGET(header_bar));

  g_clear_object(&self->css_provider);
  self->css_provider = gtk_css_provider_new();
  GdkScreen* screen = gdk_screen_get_default();
  if (screen != nullptr) {
    gtk_style_context_add_provider_for_screen(
        screen, GTK_STYLE_PROVIDER(self->css_provider),
        GTK_STYLE_PROVIDER_PRIORITY_APPLICATION);
  }

  g_autoptr(FlDartProject) project = fl_dart_project_new();
  fl_dart_project_set_dart_entrypoint_arguments(
      project, self->dart_entrypoint_arguments);

  FlView* view = fl_view_new(project);
  self->view = view;
  apply_window_chrome_theme(self, detect_initial_dark_preference());
  gtk_widget_show(GTK_WIDGET(view));
  gtk_container_add(GTK_CONTAINER(window), GTK_WIDGET(view));

  // Show the window when Flutter renders.
  // Requires the view to be realized so we can start rendering.
  g_signal_connect_swapped(view, "first-frame", G_CALLBACK(first_frame_cb),
                           self);
  gtk_widget_realize(GTK_WIDGET(view));

  fl_register_plugins(FL_PLUGIN_REGISTRY(view));

  FlBinaryMessenger* messenger =
      fl_engine_get_binary_messenger(fl_view_get_engine(view));
  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  g_clear_object(&self->window_chrome_channel);
  self->window_chrome_channel = fl_method_channel_new(
      messenger, kWindowChromeChannel, FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(
      self->window_chrome_channel, window_chrome_method_call_cb, self, nullptr);

  gtk_widget_grab_focus(GTK_WIDGET(view));
}

// Implements GApplication::local_command_line.
static gboolean my_application_local_command_line(GApplication* application,
                                                  gchar*** arguments,
                                                  int* exit_status) {
  MyApplication* self = MY_APPLICATION(application);
  // Strip out the first argument as it is the binary name.
  self->dart_entrypoint_arguments = g_strdupv(*arguments + 1);

  g_autoptr(GError) error = nullptr;
  if (!g_application_register(application, nullptr, &error)) {
    g_warning("Failed to register: %s", error->message);
    *exit_status = 1;
    return TRUE;
  }

  g_application_activate(application);
  *exit_status = 0;

  return TRUE;
}

// Implements GApplication::startup.
static void my_application_startup(GApplication* application) {
  G_APPLICATION_CLASS(my_application_parent_class)->startup(application);
}

// Implements GApplication::shutdown.
static void my_application_shutdown(GApplication* application) {
  G_APPLICATION_CLASS(my_application_parent_class)->shutdown(application);
}

// Implements GObject::dispose.
static void my_application_dispose(GObject* object) {
  MyApplication* self = MY_APPLICATION(object);
  g_clear_object(&self->window_chrome_channel);
  g_clear_object(&self->css_provider);
  g_clear_pointer(&self->dart_entrypoint_arguments, g_strfreev);
  self->window = nullptr;
  self->header_bar = nullptr;
  self->view = nullptr;
  G_OBJECT_CLASS(my_application_parent_class)->dispose(object);
}

static void my_application_class_init(MyApplicationClass* klass) {
  G_APPLICATION_CLASS(klass)->activate = my_application_activate;
  G_APPLICATION_CLASS(klass)->local_command_line =
      my_application_local_command_line;
  G_APPLICATION_CLASS(klass)->startup = my_application_startup;
  G_APPLICATION_CLASS(klass)->shutdown = my_application_shutdown;
  G_OBJECT_CLASS(klass)->dispose = my_application_dispose;
}

static void my_application_init(MyApplication* self) {}

MyApplication* my_application_new() {
  // Set the program name to the application ID, which helps various systems
  // like GTK and desktop environments map this running application to its
  // corresponding .desktop file. This ensures better integration by allowing
  // the application to be recognized beyond its binary name.
  g_set_prgname(APPLICATION_ID);

  return MY_APPLICATION(g_object_new(my_application_get_type(),
                                     "application-id", APPLICATION_ID, "flags",
                                     G_APPLICATION_NON_UNIQUE, nullptr));
}
