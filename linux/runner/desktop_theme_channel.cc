#include "desktop_theme_channel.h"

namespace {

constexpr char kChannelName[] = "org.openpatch.classi/desktop_theme";
constexpr char kInterfaceSchema[] = "org.gnome.desktop.interface";

// libadwaita / adw-gtk3 names first, then the classic GTK3 theme names.
constexpr const char* kColorNames[] = {
    "window_bg_color",  "window_fg_color",  "view_bg_color",
    "card_bg_color",    "accent_bg_color",  "error_color",
    "theme_bg_color",   "theme_fg_color",   "theme_base_color",
    "theme_selected_bg_color",
};

struct DesktopThemeChannel {
  FlMethodChannel* channel;
  GtkWindow* window;
  GtkWidget* header_bar;
  GtkCssProvider* header_css;
  GSettings* interface_settings;
  FlValue* last_sent;
};

int64_t rgba_to_argb(const GdkRGBA* color) {
  auto channel = [](double value) {
    return static_cast<int64_t>(CLAMP(value, 0.0, 1.0) * 255.0 + 0.5);
  };
  return (channel(color->alpha) << 24) | (channel(color->red) << 16) |
         (channel(color->green) << 8) | channel(color->blue);
}

gchar* font_family(const gchar* font_name) {
  if (font_name == nullptr || *font_name == '\0') return nullptr;
  PangoFontDescription* description =
      pango_font_description_from_string(font_name);
  const char* family = pango_font_description_get_family(description);
  gchar* result =
      family != nullptr && *family != '\0' ? g_strdup(family) : nullptr;
  pango_font_description_free(description);
  return result;
}

GSettings* interface_settings_new() {
  GSettingsSchemaSource* source = g_settings_schema_source_get_default();
  if (source == nullptr) return nullptr;
  GSettingsSchema* schema =
      g_settings_schema_source_lookup(source, kInterfaceSchema, TRUE);
  if (schema == nullptr) return nullptr;
  g_settings_schema_unref(schema);
  return g_settings_new(kInterfaceSchema);
}

gboolean settings_has_key(GSettings* settings, const char* key) {
  GSettingsSchema* schema = nullptr;
  g_object_get(settings, "settings-schema", &schema, nullptr);
  gboolean result = schema != nullptr && g_settings_schema_has_key(schema, key);
  if (schema != nullptr) g_settings_schema_unref(schema);
  return result;
}

FlValue* collect_theme(DesktopThemeChannel* self) {
  FlValue* result = fl_value_new_map();

  FlValue* colors = fl_value_new_map();
  GtkStyleContext* context =
      gtk_widget_get_style_context(GTK_WIDGET(self->window));
  for (const char* name : kColorNames) {
    GdkRGBA color;
    if (gtk_style_context_lookup_color(context, name, &color)) {
      fl_value_set_string_take(colors, name,
                               fl_value_new_int(rgba_to_argb(&color)));
    }
  }
  fl_value_set_string_take(result, "colors", colors);

  gchar* font_name = nullptr;
  g_object_get(gtk_settings_get_default(), "gtk-font-name", &font_name,
               nullptr);
  g_autofree gchar* family = font_family(font_name);
  g_free(font_name);
  if (family != nullptr) {
    fl_value_set_string_take(result, "font", fl_value_new_string(family));
  }

  GSettings* settings = self->interface_settings;
  if (settings != nullptr) {
    if (settings_has_key(settings, "monospace-font-name")) {
      g_autofree gchar* name =
          g_settings_get_string(settings, "monospace-font-name");
      g_autofree gchar* monospace = font_family(name);
      if (monospace != nullptr) {
        fl_value_set_string_take(result, "monospace",
                                 fl_value_new_string(monospace));
      }
    }
    // Only an accent the user picked: the schema default ("blue") would
    // override the selection color of themes that are not Adwaita.
    if (settings_has_key(settings, "accent-color")) {
      g_autoptr(GVariant) user_value =
          g_settings_get_user_value(settings, "accent-color");
      if (user_value != nullptr) {
        g_autofree gchar* accent =
            g_settings_get_string(settings, "accent-color");
        fl_value_set_string_take(result, "accent",
                                 fl_value_new_string(accent));
      }
    }
  }
  return result;
}

// Sends the theme to Dart when it differs from what was sent last;
// "style-updated" also fires for focus and backdrop changes.
void notify_changed(DesktopThemeChannel* self) {
  FlValue* theme = collect_theme(self);
  if (self->last_sent != nullptr && fl_value_equal(self->last_sent, theme)) {
    fl_value_unref(theme);
    return;
  }
  if (self->last_sent != nullptr) fl_value_unref(self->last_sent);
  self->last_sent = theme;
  fl_method_channel_invoke_method(self->channel, "changed", theme, nullptr,
                                  nullptr, nullptr);
}

void set_header_bar(DesktopThemeChannel* self, FlValue* args) {
  if (self->header_bar == nullptr) return;
  FlValue* background = nullptr;
  FlValue* foreground = nullptr;
  if (args != nullptr && fl_value_get_type(args) == FL_VALUE_TYPE_MAP) {
    background = fl_value_lookup_string(args, "background");
    foreground = fl_value_lookup_string(args, "foreground");
  }
  g_autofree gchar* css = nullptr;
  if (background != nullptr &&
      fl_value_get_type(background) == FL_VALUE_TYPE_INT &&
      foreground != nullptr &&
      fl_value_get_type(foreground) == FL_VALUE_TYPE_INT) {
    const unsigned bg =
        static_cast<unsigned>(fl_value_get_int(background)) & 0xFFFFFF;
    const unsigned fg =
        static_cast<unsigned>(fl_value_get_int(foreground)) & 0xFFFFFF;
    css = g_strdup_printf(
        "headerbar, headerbar:backdrop {"
        " background: #%06x; color: #%06x; box-shadow: none; }",
        bg, fg);
  } else {
    css = g_strdup("");
  }
  g_autoptr(GError) error = nullptr;
  if (!gtk_css_provider_load_from_data(self->header_css, css, -1, &error)) {
    g_warning("Invalid header bar CSS: %s", error->message);
  }
}

void method_call_cb(FlMethodChannel* channel, FlMethodCall* call,
                    gpointer user_data) {
  auto* self = static_cast<DesktopThemeChannel*>(user_data);
  const gchar* name = fl_method_call_get_name(call);
  g_autoptr(GError) error = nullptr;
  if (g_strcmp0(name, "get") == 0) {
    g_autoptr(FlValue) theme = collect_theme(self);
    if (self->last_sent != nullptr) fl_value_unref(self->last_sent);
    self->last_sent = fl_value_ref(theme);
    fl_method_call_respond_success(call, theme, &error);
  } else if (g_strcmp0(name, "setHeaderBar") == 0) {
    set_header_bar(self, fl_method_call_get_args(call));
    fl_method_call_respond_success(call, nullptr, &error);
  } else {
    fl_method_call_respond_not_implemented(call, &error);
  }
  if (error != nullptr) {
    g_warning("desktop_theme channel: %s", error->message);
  }
}

void style_updated_cb(GtkWidget*, gpointer user_data) {
  notify_changed(static_cast<DesktopThemeChannel*>(user_data));
}

void settings_changed_cb(GObject*, GParamSpec*, gpointer user_data) {
  notify_changed(static_cast<DesktopThemeChannel*>(user_data));
}

void gsettings_changed_cb(GSettings*, gchar*, gpointer user_data) {
  notify_changed(static_cast<DesktopThemeChannel*>(user_data));
}

void channel_free(gpointer data) {
  auto* self = static_cast<DesktopThemeChannel*>(data);
  g_signal_handlers_disconnect_by_data(gtk_settings_get_default(), self);
  if (self->interface_settings != nullptr) {
    g_signal_handlers_disconnect_by_data(self->interface_settings, self);
    g_object_unref(self->interface_settings);
  }
  if (self->last_sent != nullptr) fl_value_unref(self->last_sent);
  g_object_unref(self->header_css);
  g_object_unref(self->channel);
  g_free(self);
}

}  // namespace

void desktop_theme_channel_attach(FlView* view, GtkWindow* window,
                                  GtkWidget* header_bar) {
  auto* self = g_new0(DesktopThemeChannel, 1);
  self->window = window;
  self->header_bar = header_bar;
  self->header_css = gtk_css_provider_new();
  if (header_bar != nullptr) {
    gtk_style_context_add_provider(gtk_widget_get_style_context(header_bar),
                                   GTK_STYLE_PROVIDER(self->header_css),
                                   GTK_STYLE_PROVIDER_PRIORITY_APPLICATION);
  }
  self->interface_settings = interface_settings_new();

  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  self->channel = fl_method_channel_new(
      fl_engine_get_binary_messenger(fl_view_get_engine(view)), kChannelName,
      FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(self->channel, method_call_cb,
                                            self, nullptr);

  // The window's style is updated, and these signals disconnected, before
  // the window data is freed.
  g_signal_connect(window, "style-updated", G_CALLBACK(style_updated_cb),
                   self);
  GtkSettings* settings = gtk_settings_get_default();
  g_signal_connect(settings, "notify::gtk-font-name",
                   G_CALLBACK(settings_changed_cb), self);
  g_signal_connect(settings, "notify::gtk-theme-name",
                   G_CALLBACK(settings_changed_cb), self);
  if (self->interface_settings != nullptr) {
    g_signal_connect(self->interface_settings, "changed",
                     G_CALLBACK(gsettings_changed_cb), self);
  }

  g_object_set_data_full(G_OBJECT(window), "classi-desktop-theme", self,
                         channel_free);
}

gboolean desktop_theme_lookup_background(GtkWidget* widget, GdkRGBA* color) {
  GtkStyleContext* context = gtk_widget_get_style_context(widget);
  return gtk_style_context_lookup_color(context, "window_bg_color", color) ||
         gtk_style_context_lookup_color(context, "theme_bg_color", color);
}
