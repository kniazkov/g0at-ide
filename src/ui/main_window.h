/**
 * @file main_window.h
 * @copyright 2026 Ivan Kniazkov
 * @brief Main window of Goat IDE.
 */

#pragma once

#include <gtk/gtk.h>

/**
 * @brief Present the main window, creating it on first activation.
 * @param application GTK application that owns the window.
 * @param user_data Unused data from the activation signal.
 */
void show_main_window(GtkApplication *application, gpointer user_data);
