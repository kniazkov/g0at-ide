# Copyright 2026 Ivan Kniazkov
# Distributed under the MIT license. See LICENSE.txt.

cmake_minimum_required(VERSION 3.16)
project(goat-ide LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)
if(MSVC)
    add_compile_options(/W4)
elseif(CMAKE_C_COMPILER_ID MATCHES "GNU|Clang")
    add_compile_options(-Wall -Wextra -Wpedantic)
endif()

add_library(goat-ide-model STATIC
    src/model/window_state.c
    src/model/window_state.h
)
target_include_directories(goat-ide-model PUBLIC src)

include(CTest)
if(BUILD_TESTING)
    add_executable(window_state_test test/src/window_state.c)
    target_link_libraries(window_state_test PRIVATE goat-ide-model)
    add_test(NAME model.window_state COMMAND window_state_test)

    add_executable(version_fixture test/src/version_fixture.c)
    add_test(NAME research.goat_version
        COMMAND "${CMAKE_COMMAND}"
            "-DFIXTURE=$<TARGET_FILE:version_fixture>"
            "-DREPORT_DIR=${CMAKE_CURRENT_BINARY_DIR}/version-fixture"
            -P "${CMAKE_CURRENT_SOURCE_DIR}/test/version/contract.cmake")
    set_tests_properties(research.goat_version PROPERTIES TIMEOUT 30)
endif()

option(GOAT_IDE_BUILD_UI "Build the GTK application" ON)
if(NOT GOAT_IDE_BUILD_UI)
    return()
endif()

find_package(PkgConfig REQUIRED)
pkg_check_modules(GTK4 REQUIRED IMPORTED_TARGET gtk4 gio-2.0>=2.74)

add_executable(goat-ide WIN32
    src/main.c
    src/ui/main_window.c
    src/ui/main_window.h
)
target_link_libraries(goat-ide PRIVATE goat-ide-model PkgConfig::GTK4)

if(MSVC)
    target_link_options(goat-ide PRIVATE /ENTRY:mainCRTStartup)
endif()

install(TARGETS goat-ide RUNTIME DESTINATION .)

if(MINGW)
    get_filename_component(mingw_bin "${CMAKE_C_COMPILER}" DIRECTORY)
    pkg_get_variable(pixbuf_abi gdk-pixbuf-2.0 gdk_pixbuf_binary_version)
    configure_file(scripts/windows_runtime.cmake.in windows_runtime.cmake @ONLY)
    install(FILES LICENSE.txt DESTINATION .)
    install(SCRIPT "${CMAKE_CURRENT_BINARY_DIR}/windows_runtime.cmake")
endif()
