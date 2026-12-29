/**
 * @file main_window.c
 * @copyright 2026 Ivan Kniazkov
 * @brief Main window creation and activation.
 */

#include "main_window.h"

void show_main_window(GtkApplication *application, gpointer user_data) {
    (void)user_data;
    GtkWindow *window = gtk_application_get_active_window(application);
    if (window == NULL) {
        window = GTK_WINDOW(gtk_application_window_new(application));
        gtk_window_set_title(window, "Goat IDE");
        gtk_window_set_default_size(window, 960, 640);
    }
    gtk_window_present(window);
}
