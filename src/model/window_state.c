/**
 * @file window_state.c
 * @copyright 2026 Ivan Kniazkov
 * @brief Lifetime and mode transitions of a single IDE window.
 */

#include "window_state.h"

#include <stdlib.h>

/** @brief State private to one window. */
struct window_state_t {
    project_t *project; /**< Borrowed project, if any. */
    window_mode_t mode; /**< Current execution mode. */
};

window_state_t *create_window_state(void) {
    window_state_t *state = malloc(sizeof(*state));
    if (state != NULL) {
        state->project = NULL;
        state->mode = WINDOW_MODE_READY;
    }
    return state;
}

void destroy_window_state(window_state_t *state) {
    free(state);
}

project_t *window_state_project(const window_state_t *state) {
    return state->project;
}

void window_state_set_project(window_state_t *state, project_t *project) {
    state->project = project;
}

window_mode_t window_state_mode(const window_state_t *state) {
    return state->mode;
}

bool window_state_change_mode(window_state_t *state, window_mode_t mode) {
    bool allowed;
    switch (state->mode) {
        case WINDOW_MODE_READY:
            allowed = mode == WINDOW_MODE_RUNNING || mode == WINDOW_MODE_DEBUGGING;
            break;
        case WINDOW_MODE_RUNNING:
            allowed = mode == WINDOW_MODE_READY;
            break;
        case WINDOW_MODE_DEBUGGING:
            allowed = mode == WINDOW_MODE_PAUSED || mode == WINDOW_MODE_READY;
            break;
        case WINDOW_MODE_PAUSED:
            allowed = mode == WINDOW_MODE_DEBUGGING || mode == WINDOW_MODE_READY;
            break;
        default:
            return false;
    }
    if (allowed)
        state->mode = mode;
    return allowed;
}
