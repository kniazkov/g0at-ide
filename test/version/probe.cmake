# Copyright 2026 Ivan Kniazkov
# Distributed under the MIT license. See LICENSE.txt.
cmake_minimum_required(VERSION 3.16)

if(NOT GOAT_EXECUTABLE)
    message(FATAL_ERROR "Set GOAT_EXECUTABLE to a trusted interpreter's absolute path")
endif()
include("${CMAKE_CURRENT_LIST_DIR}/capture.cmake")
probe_version(version "${GOAT_EXECUTABLE}")
if(NOT status STREQUAL "ok")
    message(FATAL_ERROR "No interpreter version (${status}). See ${REPORT_DIR}/version.*")
endif()
message(STATUS "Goat version ${version}")
