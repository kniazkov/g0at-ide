/**
 * @file locations.c
 * @copyright 2026 Ivan Kniazkov
 * @brief Print the static source map of a test module without executing it.
 */

#include "lib/files/binary_file.h"
#include "lib/memory/allocate.h"
#include "module/module_container.h"
#include "vm/bytecode.h"

#include <inttypes.h>
#include <stdio.h>
#include <stdlib.h>

/** @brief Use the same container and bytecode checks as the pinned Goat build. */
static bytecode_t *load_image(const char *path) {
    const size_t limit = 1024 * 1024;
    size_t size;
    void *archive = read_binary_file(path, limit, &size);
    if (!archive) {
        fprintf(stderr, "Cannot read %s\n", path);
        return NULL;
    }
    goat_module_container *container = NULL;
    goat_container_status status =
        goat_module_container_read(archive, size, limit, &container, NULL);
    FREE(archive);
    if (status != GOAT_CONTAINER_OK) {
        fprintf(stderr, "%s: %s\n", path, goat_container_status_string(status));
        return NULL;
    }
    zip_view_t view = goat_module_container_bytecode(container);
    bytecode_t *image = decode_bytecode_image(view.data, view.size);
    goat_module_container_free(container);
    if (!image)
        fprintf(stderr, "Invalid bytecode in %s\n", path);
    return image;
}

/** @brief Print instructions in address order, including generated positions (0, 0). */
int main(int argc, char **argv) {
    if (argc != 2)
        return EXIT_FAILURE;
    bytecode_t *image = load_image(argv[1]);
    if (!image)
        return EXIT_FAILURE;
    puts("pc opcode file function line column");
    for (size_t i = 0; i < image->location_count; ++i) {
        const bytecode_location_t *location = &image->locations[i];
        for (uint32_t j = 0; j < location->count; ++j) {
            uint32_t pc = location->first + j;
            printf("%" PRIu32 " %u %" PRIu32 " %" PRIu32 " %" PRIu32 " %" PRIu32 "\n",
                   pc,
                   (unsigned)image->instructions[pc].opcode,
                   location->file,
                   location->function,
                   location->line,
                   location->column);
        }
    }
    free_bytecode(image);
    return fflush(stdout) == 0 && !ferror(stdout) ? EXIT_SUCCESS : EXIT_FAILURE;
}
