/**
 * @file window_state.c
 * @copyright 2026 Ivan Kniazkov
 * @brief Exercise window lifetimes and execution modes without a display.
 */

#include "model/window_state.h"

#include <stdio.h>
#include <stdlib.h>

/* The window only borrows a project. No file system or project loader is needed. */
struct project_t {
    int id;
};

/* Keep checks active in Release builds too. */
#define CHECK(condition)                                                                           \
    do {                                                                                           \
        if (!(condition)) {                                                                        \
            fprintf(stderr, "%s:%d: %s failed\n", __FILE__, __LINE__, #condition);                 \
            exit(EXIT_FAILURE);                                                                    \
        }                                                                                          \
    } while (0)

static void check_window_lifetime(void) {
    project_t project = {1};
    window_state_t *first = create_window_state();
    window_state_t *second = create_window_state();
    CHECK(first != NULL && second != NULL && first != second);
    CHECK(window_state_mode(first) == WINDOW_MODE_READY);
    CHECK(window_state_project(first) == NULL);

    window_state_set_project(first, &project);
    CHECK(window_state_project(first) == &project);
    CHECK(window_state_change_mode(first, WINDOW_MODE_RUNNING));
    CHECK(window_state_mode(first) == WINDOW_MODE_RUNNING);
    CHECK(window_state_mode(second) == WINDOW_MODE_READY);
    CHECK(window_state_project(second) == NULL);
    destroy_window_state(first);

    CHECK(window_state_mode(second) == WINDOW_MODE_READY);
    CHECK(window_state_project(second) == NULL);
    window_state_set_project(second, &project);
    CHECK(window_state_change_mode(second, WINDOW_MODE_DEBUGGING));
    window_state_t *replacement = create_window_state();
    CHECK(replacement != NULL);
    CHECK(window_state_mode(replacement) == WINDOW_MODE_READY);
    CHECK(window_state_project(replacement) == NULL);
    CHECK(window_state_mode(second) == WINDOW_MODE_DEBUGGING);
    CHECK(window_state_project(second) == &project);
    window_state_set_project(second, NULL);
    CHECK(window_state_project(second) == NULL);
    destroy_window_state(replacement);
    destroy_window_state(second);
}

static void check_mode_changes(void) {
    window_state_t *state = create_window_state();
    CHECK(state != NULL);
    CHECK(!window_state_change_mode(state, WINDOW_MODE_READY));
    CHECK(!window_state_change_mode(state, WINDOW_MODE_PAUSED));
    CHECK(window_state_mode(state) == WINDOW_MODE_READY);

    CHECK(window_state_change_mode(state, WINDOW_MODE_RUNNING));
    CHECK(!window_state_change_mode(state, WINDOW_MODE_RUNNING));
    CHECK(!window_state_change_mode(state, WINDOW_MODE_DEBUGGING));
    CHECK(!window_state_change_mode(state, WINDOW_MODE_PAUSED));
    CHECK(window_state_mode(state) == WINDOW_MODE_RUNNING);
    CHECK(window_state_change_mode(state, WINDOW_MODE_READY));

    CHECK(window_state_change_mode(state, WINDOW_MODE_DEBUGGING));
    CHECK(!window_state_change_mode(state, WINDOW_MODE_DEBUGGING));
    CHECK(!window_state_change_mode(state, WINDOW_MODE_RUNNING));
    CHECK(window_state_change_mode(state, WINDOW_MODE_PAUSED));
    CHECK(!window_state_change_mode(state, WINDOW_MODE_PAUSED));
    CHECK(!window_state_change_mode(state, WINDOW_MODE_RUNNING));
    CHECK(window_state_mode(state) == WINDOW_MODE_PAUSED);
    CHECK(window_state_change_mode(state, WINDOW_MODE_DEBUGGING));
    CHECK(window_state_change_mode(state, WINDOW_MODE_READY));

    CHECK(window_state_change_mode(state, WINDOW_MODE_DEBUGGING));
    CHECK(window_state_change_mode(state, WINDOW_MODE_PAUSED));
    CHECK(window_state_change_mode(state, WINDOW_MODE_READY));
    CHECK(window_state_project(state) == NULL);
    destroy_window_state(state);
}

int main(void) {
    check_window_lifetime();
    check_mode_changes();
    return EXIT_SUCCESS;
}
