# Copyright 2026 Ivan Kniazkov
# Distributed under the MIT license. See LICENSE.txt.

cmake_minimum_required(VERSION 3.16)
project(goat-ide LANGUAGES C)

find_package(PkgConfig REQUIRED)
pkg_check_modules(GTK4 REQUIRED IMPORTED_TARGET gtk4 gio-2.0>=2.74)

add_executable(goat-ide WIN32
    src/main.c
    src/ui/main_window.c
    src/ui/main_window.h
)
set_target_properties(goat-ide PROPERTIES
    C_STANDARD 11
    C_STANDARD_REQUIRED ON
    C_EXTENSIONS OFF
)
target_link_libraries(goat-ide PRIVATE PkgConfig::GTK4)

if(MSVC)
    target_compile_options(goat-ide PRIVATE /W4)
    target_link_options(goat-ide PRIVATE /ENTRY:mainCRTStartup)
elseif(CMAKE_C_COMPILER_ID MATCHES "GNU|Clang")
    target_compile_options(goat-ide PRIVATE -Wall -Wextra -Wpedantic)
endif()

install(TARGETS goat-ide RUNTIME DESTINATION .)

if(MINGW)
    get_filename_component(mingw_bin "${CMAKE_C_COMPILER}" DIRECTORY)
    pkg_get_variable(pixbuf_abi gdk-pixbuf-2.0 gdk_pixbuf_binary_version)
    configure_file(scripts/windows_runtime.cmake.in windows_runtime.cmake @ONLY)
    install(FILES LICENSE.txt DESTINATION .)
    install(SCRIPT "${CMAKE_CURRENT_BINARY_DIR}/windows_runtime.cmake")
endif()
