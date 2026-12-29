/**
 * @file version_fixture.c
 * @copyright 2026 Ivan Kniazkov
 * @brief Controlled replies for the interpreter version experiment.
 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#ifdef _WIN32
#    include <fcntl.h>
#    include <io.h>
#    include <windows.h>
#else
#    include <unistd.h>
#endif

int main(int argc, char **argv) {
    const char *test = getenv("GOAT_TEST_CASE");
    if (!test || argc != 2 || strcmp(argv[1], "--version") != 0 || getchar() != EOF)
        return 2;
#ifdef _WIN32
    _setmode(_fileno(stdout), _O_BINARY);
#endif
    if (strcmp(test, "timeout") == 0) {
#ifdef _WIN32
        Sleep(10000);
#else
        sleep(10);
#endif
        return 3;
    }
    if (strcmp(test, "nul") == 0)
        putchar('\0');
    const char *output = getenv("GOAT_TEST_STDOUT");
    if (output)
        fputs(output, stdout);
    if (strcmp(test, "warning") == 0)
        fputs("diagnostic\n", stderr);
    return strcmp(test, "failure") == 0 ? 1 : 0;
}
