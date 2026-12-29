# Copyright 2026 Ivan Kniazkov
# Distributed under the MIT license. See LICENSE.txt.
cmake_minimum_required(VERSION 3.16)

# Reproduce the results for 4b0d68b. The expected outcome is a rejected query.
if(NOT IS_ABSOLUTE "${GOAT_BIN_DIR}")
    message(FATAL_ERROR "Set GOAT_BIN_DIR to the absolute directory of all three trusted binaries")
endif()
include("${CMAKE_CURRENT_LIST_DIR}/capture.cmake")
if(WIN32)
    set(suffix ".exe")
endif()

function(check_reply name tool option code expected_out expected_err)
    capture("${name}" "${GOAT_BIN_DIR}/${tool}${suffix}" "${option}")
    file(READ "${REPORT_DIR}/${name}.stdout" actual_out)
    file(READ "${REPORT_DIR}/${name}.stderr" actual_err)
    if(NOT result STREQUAL "${code}" OR NOT actual_out STREQUAL "${expected_out}"
       OR NOT actual_err STREQUAL "${expected_err}")
        message(SEND_ERROR "Unexpected reply for ${name}. See ${REPORT_DIR}/${name}.*")
    endif()
endfunction()

set(ENV{GOAT_LANGUAGE} en)
check_reply(version goat --version 1 "" "Unknown option: '--version'")
check_reply(lower goat -v 1 "" "Unknown option: '-v'")
check_reply(upper goat -V 1 "" "Unknown option: '-V'")
capture(help "${GOAT_BIN_DIR}/goat${suffix}" --help)
file(READ "${REPORT_DIR}/help.stdout" help)
if(NOT result STREQUAL "1" OR NOT err_size EQUAL 0 OR NOT help MATCHES "^Usage: goat "
   OR help MATCHES "--version")
    message(SEND_ERROR "Unexpected help. See ${REPORT_DIR}/help.*")
endif()

check_reply(inspect goat-inspect --version 0 "goat-inspect 1 (module format v1)\n" "")
check_reply(merge goat-merge --version 0 "goat-merge 1 (module format v1)\n" "")
set(ENV{GOAT_LANGUAGE} ru)
check_reply(russian goat --version 1 "" "Неизвестный параметр командной строки: '--version'")
message(STATUS "Raw baseline results in ${REPORT_DIR}")
