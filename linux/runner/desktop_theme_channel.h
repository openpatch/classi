#ifndef RUNNER_DESKTOP_THEME_CHANNEL_H_
#define RUNNER_DESKTOP_THEME_CHANNEL_H_

#include <flutter_linux/flutter_linux.h>
#include <gtk/gtk.h>

// Exposes the GTK theme (named colors, interface fonts, GNOME accent color)
// to Dart on the "org.openpatch.classi/desktop_theme" channel and lets Dart
// color the header bar so the window frame matches the app.
//
// The channel lives as long as `window`. `header_bar` may be null when the
// window manager draws a traditional title bar.
void desktop_theme_channel_attach(FlView* view, GtkWindow* window,
                                  GtkWidget* header_bar);

// Background of the GTK theme's windows, for the view's first paint.
gboolean desktop_theme_lookup_background(GtkWidget* widget, GdkRGBA* color);

#endif  // RUNNER_DESKTOP_THEME_CHANNEL_H_
