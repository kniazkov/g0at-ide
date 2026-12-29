/**
 * @file main_window.c
 * @copyright 2026 Ivan Kniazkov
 * @brief Main window creation and activation.
 */

#include "main_window.h"

#include "model/window_state.h"

/** @brief Release the model when GTK finalizes its window. */
static void release_window_state(gpointer data) {
    destroy_window_state(data);
}

void show_main_window(GtkApplication *application, gpointer user_data) {
    (void)user_data;
    GtkWindow *window = gtk_application_get_active_window(application);
    if (window == NULL) {
        window_state_t *state = create_window_state();
        if (state == NULL)
            g_error("Could not allocate the window state");
        window = GTK_WINDOW(gtk_application_window_new(application));
        g_object_set_data_full(G_OBJECT(window), "goat-window-state", state, release_window_state);
        gtk_window_set_title(window, "Goat IDE");
        gtk_window_set_default_size(window, 960, 640);
    }
    gtk_window_present(window);
}
