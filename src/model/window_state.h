/**
 * @file window_state.h
 * @copyright 2026 Ivan Kniazkov
 * @brief Project and execution state of one IDE window.
 */

#pragma once

#include <stdbool.h>

/** @brief Project owned by the caller. */
typedef struct project_t project_t;

/** @brief Independent state owned by one window. */
typedef struct window_state_t window_state_t;

/** @brief Execution mode shown by the window. */
typedef enum {
    WINDOW_MODE_READY,     /**< No active program. */
    WINDOW_MODE_RUNNING,   /**< Running without the debugger. */
    WINDOW_MODE_DEBUGGING, /**< Running under the debugger. */
    WINDOW_MODE_PAUSED     /**< Stopped in the debugger. */
} window_mode_t;

/**
 * @brief Create the state of a ready window with no project.
 * @return Owned state or NULL on allocation failure.
 */
window_state_t *create_window_state(void);

/** @brief Release the window state without destroying its borrowed project. */
void destroy_window_state(window_state_t *state);

/** @brief Return the borrowed project, or NULL for a window without a project. */
project_t *window_state_project(const window_state_t *state);

/**
 * @brief Attach a project or detach it by passing NULL.
 * @param state Window to update.
 * @param project Borrowed until replaced, detached or the window state is destroyed.
 */
void window_state_set_project(window_state_t *state, project_t *project);

/** @brief Return the current execution mode. */
window_mode_t window_state_mode(const window_state_t *state);

/**
 * @brief Change the mode without starting or stopping a process.
 * A ready window can run or debug a program. Only a debug session can pause
 * and resume. Any active session can finish and return to ready.
 * @return True on a transition. Repeated or invalid requests leave the state unchanged.
 */
bool window_state_change_mode(window_state_t *state, window_mode_t mode);
