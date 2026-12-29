/**
 * @file main.c
 * @copyright 2026 Ivan Kniazkov
 * @brief Entry point for Goat IDE.
 */

#include "ui/main_window.h"

/**
 * @brief Run the GTK application until the last window closes.
 * @param argc Number of command-line arguments.
 * @param argv Command-line arguments passed to GTK.
 * @return The application exit status.
 */
int main(int argc, char **argv) {
    GtkApplication *application =
        gtk_application_new("com.kniazkov.GoatIDE", G_APPLICATION_DEFAULT_FLAGS);
    g_signal_connect(application, "activate", G_CALLBACK(show_main_window), NULL);
    int status = g_application_run(G_APPLICATION(application), argc, argv);
    g_object_unref(application);
    return status;
}
