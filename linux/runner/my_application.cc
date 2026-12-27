#include "my_application.h"

#include <flutter_linux/flutter_linux.h>

#include "flutter/generated_plugin_registrant.h"

namespace {

constexpr char kWindowChromeChannel[] = "soco/window_chrome";
constexpr char kLightBackgroundHex[] = "#F7F6F3";
constexpr char kDarkBackgroundHex[] = "#111110";
constexpr GdkRGBA kTransparentColor = {0.0, 0.0, 0.0, 0.0};
constexpr GdkWindowState kUnroundedWindowStateMask =
    static_cast<GdkWindowState>(
        GDK_WINDOW_STATE_MAXIMIZED | GDK_WINDOW_STATE_FULLSCREEN |
        GDK_WINDOW_STATE_TILED | GDK_WINDOW_STATE_TOP_TILED |
        GDK_WINDOW_STATE_RIGHT_TILED | GDK_WINDOW_STATE_BOTTOM_TILED |
        GDK_WINDOW_STATE_LEFT_TILED);

constexpr char kLightChromeCss[] = R"(
window.soco-window,
window.soco-window:backdrop {
  background-color: #F7F6F3;
  color: #141413;
  border-top-left-radius: 12px;
  border-top-right-radius: 12px;
  border-bottom-left-radius: 12px;
  border-bottom-right-radius: 12px;
}
window.soco-window.maximized,
window.soco-window.maximized:backdrop,
window.soco-window.tiled,
window.soco-window.tiled:backdrop,
window.soco-window.tiled-top,
window.soco-window.tiled-top:backdrop,
window.soco-window.tiled-right,
window.soco-window.tiled-right:backdrop,
window.soco-window.tiled-bottom,
window.soco-window.tiled-bottom:backdrop,
window.soco-window.tiled-left,
window.soco-window.tiled-left:backdrop,
window.soco-window.fullscreen,
window.soco-window.fullscreen:backdrop,
window.soco-window.solid-csd,
window.soco-window.solid-csd:backdrop,
window.soco-window.ssd,
window.soco-window.ssd:backdrop,
window.soco-window.soco-unrounded,
window.soco-window.soco-unrounded:backdrop {
  border-top-left-radius: 0;
  border-top-right-radius: 0;
  border-bottom-left-radius: 0;
  border-bottom-right-radius: 0;
}
window.soco-window.csd decoration,
window.soco-window.csd decoration:backdrop {
  border-radius: 12px;
}
window.soco-window.maximized decoration,
window.soco-window.maximized decoration:backdrop,
window.soco-window.tiled decoration,
window.soco-window.tiled decoration:backdrop,
window.soco-window.tiled-top decoration,
window.soco-window.tiled-top decoration:backdrop,
window.soco-window.tiled-right decoration,
window.soco-window.tiled-right decoration:backdrop,
window.soco-window.tiled-bottom decoration,
window.soco-window.tiled-bottom decoration:backdrop,
window.soco-window.tiled-left decoration,
window.soco-window.tiled-left decoration:backdrop,
window.soco-window.fullscreen decoration,
window.soco-window.fullscreen decoration:backdrop,
window.soco-window.solid-csd decoration,
window.soco-window.solid-csd decoration:backdrop,
window.soco-window.ssd decoration,
window.soco-window.ssd decoration:backdrop,
window.soco-window.soco-unrounded decoration,
window.soco-window.soco-unrounded decoration:backdrop {
  border-radius: 0;
}
headerbar.soco-headerbar {
  background-color: #F7F6F3;
  background-image: none;
  color: #141413;
  border-top: none;
  border-left: none;
  border-right: none;
  border-bottom: 1px solid #D8D5CE;
  border-top-left-radius: 12px;
  border-top-right-radius: 12px;
  box-shadow: none;
  text-shadow: none;
  -gtk-icon-shadow: none;
}
headerbar.soco-headerbar:backdrop {
  background-color: #F7F6F3;
  background-image: none;
  color: #66645E;
  border-bottom-color: #D8D5CE;
  border-top-left-radius: 12px;
  border-top-right-radius: 12px;
  box-shadow: none;
}
window.soco-window.maximized headerbar.soco-headerbar,
window.soco-window.maximized headerbar.soco-headerbar:backdrop,
window.soco-window.tiled headerbar.soco-headerbar,
window.soco-window.tiled headerbar.soco-headerbar:backdrop,
window.soco-window.tiled-top headerbar.soco-headerbar,
window.soco-window.tiled-top headerbar.soco-headerbar:backdrop,
window.soco-window.tiled-right headerbar.soco-headerbar,
window.soco-window.tiled-right headerbar.soco-headerbar:backdrop,
window.soco-window.tiled-bottom headerbar.soco-headerbar,
window.soco-window.tiled-bottom headerbar.soco-headerbar:backdrop,
window.soco-window.tiled-left headerbar.soco-headerbar,
window.soco-window.tiled-left headerbar.soco-headerbar:backdrop,
window.soco-window.fullscreen headerbar.soco-headerbar,
window.soco-window.fullscreen headerbar.soco-headerbar:backdrop,
window.soco-window.solid-csd headerbar.soco-headerbar,
window.soco-window.solid-csd headerbar.soco-headerbar:backdrop,
window.soco-window.ssd headerbar.soco-headerbar,
window.soco-window.ssd headerbar.soco-headerbar:backdrop,
window.soco-window.soco-unrounded headerbar.soco-headerbar,
window.soco-window.soco-unrounded headerbar.soco-headerbar:backdrop {
  border-top-left-radius: 0;
  border-top-right-radius: 0;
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
  border-top-left-radius: 12px;
  border-top-right-radius: 12px;
  border-bottom-left-radius: 12px;
  border-bottom-right-radius: 12px;
}
window.soco-window.maximized,
window.soco-window.maximized:backdrop,
window.soco-window.tiled,
window.soco-window.tiled:backdrop,
window.soco-window.tiled-top,
window.soco-window.tiled-top:backdrop,
window.soco-window.tiled-right,
window.soco-window.tiled-right:backdrop,
window.soco-window.tiled-bottom,
window.soco-window.tiled-bottom:backdrop,
window.soco-window.tiled-left,
window.soco-window.tiled-left:backdrop,
window.soco-window.fullscreen,
window.soco-window.fullscreen:backdrop,
window.soco-window.solid-csd,
window.soco-window.solid-csd:backdrop,
window.soco-window.ssd,
window.soco-window.ssd:backdrop,
window.soco-window.soco-unrounded,
window.soco-window.soco-unrounded:backdrop {
  border-top-left-radius: 0;
  border-top-right-radius: 0;
  border-bottom-left-radius: 0;
  border-bottom-right-radius: 0;
}
window.soco-window.csd decoration,
window.soco-window.csd decoration:backdrop {
  border-radius: 12px;
}
window.soco-window.maximized decoration,
window.soco-window.maximized decoration:backdrop,
window.soco-window.tiled decoration,
window.soco-window.tiled decoration:backdrop,
window.soco-window.tiled-top decoration,
window.soco-window.tiled-top decoration:backdrop,
window.soco-window.tiled-right decoration,
window.soco-window.tiled-right decoration:backdrop,
window.soco-window.tiled-bottom decoration,
window.soco-window.tiled-bottom decoration:backdrop,
window.soco-window.tiled-left decoration,
window.soco-window.tiled-left decoration:backdrop,
window.soco-window.fullscreen decoration,
window.soco-window.fullscreen decoration:backdrop,
window.soco-window.solid-csd decoration,
window.soco-window.solid-csd decoration:backdrop,
window.soco-window.ssd decoration,
window.soco-window.ssd decoration:backdrop,
window.soco-window.soco-unrounded decoration,
window.soco-window.soco-unrounded decoration:backdrop {
  border-radius: 0;
}
headerbar.soco-headerbar {
  background-color: #111110;
  background-image: none;
  color: #F2F0EB;
  border-top: none;
  border-left: none;
  border-right: none;
  border-bottom: 1px solid #2E2E2A;
  border-top-left-radius: 12px;
  border-top-right-radius: 12px;
  box-shadow: none;
  text-shadow: none;
  -gtk-icon-shadow: none;
}
headerbar.soco-headerbar:backdrop {
  background-color: #111110;
  background-image: none;
  color: #8F8C84;
  border-bottom-color: #2E2E2A;
  border-top-left-radius: 12px;
  border-top-right-radius: 12px;
  box-shadow: none;
}
window.soco-window.maximized headerbar.soco-headerbar,
window.soco-window.maximized headerbar.soco-headerbar:backdrop,
window.soco-window.tiled headerbar.soco-headerbar,
window.soco-window.tiled headerbar.soco-headerbar:backdrop,
window.soco-window.tiled-top headerbar.soco-headerbar,
window.soco-window.tiled-top headerbar.soco-headerbar:backdrop,
window.soco-window.tiled-right headerbar.soco-headerbar,
window.soco-window.tiled-right headerbar.soco-headerbar:backdrop,
window.soco-window.tiled-bottom headerbar.soco-headerbar,
window.soco-window.tiled-bottom headerbar.soco-headerbar:backdrop,
window.soco-window.tiled-left headerbar.soco-headerbar,
window.soco-window.tiled-left headerbar.soco-headerbar:backdrop,
window.soco-window.fullscreen headerbar.soco-headerbar,
window.soco-window.fullscreen headerbar.soco-headerbar:backdrop,
window.soco-window.solid-csd headerbar.soco-headerbar,
window.soco-window.solid-csd headerbar.soco-headerbar:backdrop,
window.soco-window.ssd headerbar.soco-headerbar,
window.soco-window.ssd headerbar.soco-headerbar:backdrop,
window.soco-window.soco-unrounded headerbar.soco-headerbar,
window.soco-window.soco-unrounded headerbar.soco-headerbar:backdrop {
  border-top-left-radius: 0;
  border-top-right-radius: 0;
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
  gboolean has_rgba_visual;
  gboolean rgba_enabled;
  gboolean is_dark;
  gboolean is_rounded;
  GdkWindowState window_state;
};

G_DEFINE_TYPE(MyApplication, my_application, GTK_TYPE_APPLICATION)

static gboolean compute_is_window_rounded(MyApplication* self) {
  return self->rgba_enabled &&
         ((self->window_state & kUnroundedWindowStateMask) == 0);
}

static void sync_unrounded_style_class(MyApplication* self) {
  if (self->window == nullptr) {
    return;
  }
  GtkStyleContext* context =
      gtk_widget_get_style_context(GTK_WIDGET(self->window));
  if (self->rgba_enabled) {
    gtk_style_context_remove_class(context, "soco-unrounded");
  } else {
    gtk_style_context_add_class(context, "soco-unrounded");
  }
}

static void notify_window_rounded_changed(MyApplication* self) {
  if (self->window_chrome_channel == nullptr) {
    return;
  }
  g_autoptr(FlValue) args = fl_value_new_bool(self->is_rounded);
  fl_method_channel_invoke_method(self->window_chrome_channel,
                                  "setWindowRounded", args, nullptr, nullptr,
                                  nullptr);
}

static void update_window_rounded_state(MyApplication* self,
                                        gboolean notify_dart) {
  gboolean next_rounded = compute_is_window_rounded(self);
  if (self->is_rounded == next_rounded) {
    return;
  }
  self->is_rounded = next_rounded;
  if (notify_dart) {
    notify_window_rounded_changed(self);
  }
}

static void apply_fl_view_background(MyApplication* self) {
  if (self->view == nullptr) {
    return;
  }
  if (self->rgba_enabled) {
    fl_view_set_background_color(self->view, &kTransparentColor);
    return;
  }
  GdkRGBA background_color = {0.0, 0.0, 0.0, 1.0};
  gdk_rgba_parse(&background_color,
                 self->is_dark ? kDarkBackgroundHex : kLightBackgroundHex);
  fl_view_set_background_color(self->view, &background_color);
}

static void composited_changed_cb(MyApplication* self, GdkScreen* screen) {
  self->rgba_enabled =
      self->has_rgba_visual && gdk_screen_is_composited(screen);
  sync_unrounded_style_class(self);
  apply_fl_view_background(self);
  update_window_rounded_state(self, TRUE);
}

static gboolean window_state_event_cb(GtkWidget* widget,
                                      GdkEventWindowState* event,
                                      gpointer user_data) {
  (void)widget;
  MyApplication* self = MY_APPLICATION(user_data);
  self->window_state = event->new_window_state;
  update_window_rounded_state(self, TRUE);
  return FALSE;
}

static void apply_window_chrome_theme(MyApplication* self, gboolean is_dark) {
  self->is_dark = is_dark;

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

  apply_fl_view_background(self);
}

static void window_chrome_method_call_cb(FlMethodChannel* channel,
                                         FlMethodCall* method_call,
                                         gpointer user_data) {
  (void)channel;
  MyApplication* self = MY_APPLICATION(user_data);
  g_autoptr(FlMethodResponse) response = nullptr;
  const gchar* method = fl_method_call_get_name(method_call);

  if (g_strcmp0(method, "setBrightness") == 0) {
    FlValue* args = fl_method_call_get_args(method_call);
    const gchar* mode = nullptr;
    if (args != nullptr && fl_value_get_type(args) == FL_VALUE_TYPE_STRING) {
      mode = fl_value_get_string(args);
    }

    if (g_strcmp0(mode, "dark") == 0) {
      apply_window_chrome_theme(self, TRUE);
      g_autoptr(FlValue) result = fl_value_new_bool(self->is_rounded);
      response = FL_METHOD_RESPONSE(fl_method_success_response_new(result));
    } else if (g_strcmp0(mode, "light") == 0) {
      apply_window_chrome_theme(self, FALSE);
      g_autoptr(FlValue) result = fl_value_new_bool(self->is_rounded);
      response = FL_METHOD_RESPONSE(fl_method_success_response_new(result));
    } else {
      response = FL_METHOD_RESPONSE(fl_method_error_response_new(
          "INVALID_ARGUMENT", "Expected 'light' or 'dark'.", nullptr));
    }
  } else if (g_strcmp0(method, "getWindowRounded") == 0) {
    g_autoptr(FlValue) result = fl_value_new_bool(self->is_rounded);
    response = FL_METHOD_RESPONSE(fl_method_success_response_new(result));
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
  GtkWidget* toplevel = gtk_widget_get_toplevel(GTK_WIDGET(view));
  gtk_widget_show(toplevel);
  GdkWindow* gdk_window = gtk_widget_get_window(toplevel);
  if (gdk_window != nullptr) {
    self->window_state = gdk_window_get_state(gdk_window);
    update_window_rounded_state(self, TRUE);
  }
}

// Implements GApplication::activate.
static void my_application_activate(GApplication* application) {
  MyApplication* self = MY_APPLICATION(application);

  GtkWindow* window =
      GTK_WINDOW(gtk_application_window_new(GTK_APPLICATION(application)));
  self->window = window;

  GdkScreen* screen = gtk_window_get_screen(window);
  if (screen == nullptr) {
    screen = gdk_screen_get_default();
  }
  self->has_rgba_visual = FALSE;
  self->rgba_enabled = FALSE;
  self->window_state = static_cast<GdkWindowState>(0);
  if (screen != nullptr) {
    GdkVisual* rgba_visual = gdk_screen_get_rgba_visual(screen);
    if (rgba_visual != nullptr) {
      gtk_widget_set_visual(GTK_WIDGET(window), rgba_visual);
      self->has_rgba_visual = TRUE;
      self->rgba_enabled = gdk_screen_is_composited(screen);
    }
    g_signal_connect_object(screen, "composited-changed",
                            G_CALLBACK(composited_changed_cb), self,
                            G_CONNECT_SWAPPED);
  }

  gtk_window_set_default_size(window, 1280, 720);
  GdkGeometry geometry = {};
  geometry.min_width = 360;
  geometry.min_height = 560;
  gtk_window_set_geometry_hints(window, nullptr, &geometry, GDK_HINT_MIN_SIZE);
  gtk_window_set_title(window, "Soco");
  gtk_style_context_add_class(gtk_widget_get_style_context(GTK_WIDGET(window)),
                              "soco-window");
  sync_unrounded_style_class(self);
  update_window_rounded_state(self, FALSE);
  g_signal_connect_object(window, "window-state-event",
                          G_CALLBACK(window_state_event_cb), self,
                          static_cast<GConnectFlags>(0));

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
  self->has_rgba_visual = FALSE;
  self->rgba_enabled = FALSE;
  self->is_dark = FALSE;
  self->is_rounded = FALSE;
  self->window_state = static_cast<GdkWindowState>(0);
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

static void my_application_init(MyApplication* self) {
  self->has_rgba_visual = FALSE;
  self->rgba_enabled = FALSE;
  self->is_dark = FALSE;
  self->is_rounded = FALSE;
  self->window_state = static_cast<GdkWindowState>(0);
}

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
