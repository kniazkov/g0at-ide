# Copyright 2026 Ivan Kniazkov
# Distributed under the MIT license. See LICENSE.txt.

# This separate project uses the interpreter's private decoder. The IDE itself
# neither links the VM nor requires a Goat checkout to build or run its tests.
cmake_minimum_required(VERSION 3.16)
project(goat-debug-study LANGUAGES C)

set(GOAT_SOURCE_DIR "" CACHE PATH "Trusted Goat source checkout")
if(NOT EXISTS "${GOAT_SOURCE_DIR}/src/vm/bytecode.h")
    message(FATAL_ERROR "Set GOAT_SOURCE_DIR to the root of the Goat checkout")
endif()
# Only register this experiment, not thousands of upstream tests whose
# executables are excluded from this build.
set(BUILD_TESTING OFF)
add_subdirectory("${GOAT_SOURCE_DIR}" interpreter EXCLUDE_FROM_ALL)

add_executable(debug_locations locations.c)
set_target_properties(debug_locations PROPERTIES C_STANDARD 11 C_STANDARD_REQUIRED ON C_EXTENSIONS OFF)
target_link_libraries(debug_locations PRIVATE core m)
add_dependencies(debug_locations goat)

enable_testing()
add_test(NAME research.goat_debugger
    COMMAND "${CMAKE_COMMAND}"
        "-DGOAT_EXECUTABLE=$<TARGET_FILE:goat>"
        "-DLOCATIONS=$<TARGET_FILE:debug_locations>"
        "-DREPORT_DIR=${CMAKE_CURRENT_BINARY_DIR}/report"
        -P "${CMAKE_CURRENT_SOURCE_DIR}/baseline.cmake")
set_tests_properties(research.goat_debugger PROPERTIES TIMEOUT 120)
