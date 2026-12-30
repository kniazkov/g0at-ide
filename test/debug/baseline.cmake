# Copyright 2026 Ivan Kniazkov
# Distributed under the MIT license. See LICENSE.txt.
cmake_minimum_required(VERSION 3.16)

foreach(path GOAT_EXECUTABLE LOCATIONS REPORT_DIR)
    if(NOT IS_ABSOLUTE "${${path}}")
        message(FATAL_ERROR "Pass an absolute path for ${path}")
    endif()
endforeach()

# Keep test modules, including generated archives, away from the checkout.
# A previous build must never supply a missing result.
set(ENV{GOAT_LANGUAGE} en)
string(RANDOM LENGTH 12 token)
set(work "${REPORT_DIR}/Проект Goat ${token}")
file(MAKE_DIRECTORY "${work}/failure" "${work}/broken")
file(COPY "${CMAKE_CURRENT_LIST_DIR}/demo" DESTINATION "${work}")
configure_file("${work}/demo/app.gmod" "${work}/failure/app.gmod" COPYONLY)
configure_file("${CMAKE_CURRENT_LIST_DIR}/throw.goat" "${work}/failure/main.goat" COPYONLY)
configure_file("${work}/demo/app.gmod" "${work}/broken/app.gmod" COPYONLY)
file(READ "${work}/demo/main.goat" source)
string(REPLACE "return x * 2;" "return x * ;" broken "${source}")
file(WRITE "${work}/broken/main.goat" "${broken}")
file(WRITE "${work}/stdin" "")

# Compare complete text, allowing platform line endings but no hidden NUL suffix.
function(check_stream path expected)
    file(READ "${path}" text)
    file(READ "${path}" bytes HEX)
    if(NOT text STREQUAL "${expected}" OR bytes MATCHES "^([0-9a-f][0-9a-f])*00")
        message(SEND_ERROR "Unexpected output in ${path}. Expected [${expected}], got [${text}]")
    endif()
endfunction()

function(check name code out err executable)
    set(prefix "${REPORT_DIR}/${name}")
    execute_process(COMMAND "${executable}" ${ARGN}
        WORKING_DIRECTORY "${work}"
        INPUT_FILE "${work}/stdin"
        OUTPUT_FILE "${prefix}.stdout"
        ERROR_FILE "${prefix}.stderr"
        RESULT_VARIABLE result
        TIMEOUT 30)
    file(WRITE "${prefix}.result" "${result}\n")
    message(STATUS "${name}: ${executable} ${ARGN} -> ${result}")
    if(NOT result STREQUAL "${code}")
        message(SEND_ERROR "${name}: expected exit ${code}, got ${result}")
    endif()
    check_stream("${prefix}.stdout" "${out}")
    check_stream("${prefix}.stderr" "${err}")
endfunction()

check(source 0 "42\n" "" "${GOAT_EXECUTABLE}" demo/main.goat)
check(module 0 "42\n" "" "${GOAT_EXECUTABLE}" run demo/app.gmod -- "два слова" --help)
check(vm 0 "42\n" "" "${GOAT_EXECUTABLE}" run demo/app.gmod --native off --optimize none)

set(unknown "Unknown option: '--debug'")
check(debug 1 "" "${unknown}" "${GOAT_EXECUTABLE}" --debug)
check(debug-source 1 "" "${unknown}" "${GOAT_EXECUTABLE}" --debug demo/main.goat)
check(debug-module 1 "" "${unknown}" "${GOAT_EXECUTABLE}" run demo/app.gmod --debug)

string(CONCAT diagnostic "Fatal error in 'main.goat', 2.16: "
    "Unexpected token ';', expression expected at this position\n")
check(syntax 1 "" "${diagnostic}" "${GOAT_EXECUTABLE}" run broken/app.gmod --native off --optimize none)

# A thrown value is a terminal diagnostic, never a stop event or an inspected local.
string(CONCAT trace "Uncaught exception: 21\n"
    "  at demo@1.0.0: main.goat:2:10, twice\n"
    "  at demo@1.0.0: main.goat:4:16, <top-level>\n")
check(exception 1 "" "${trace}" "${GOAT_EXECUTABLE}" run failure/app.gmod --native off --optimize none)

file(READ "${CMAKE_CURRENT_LIST_DIR}/locations.txt" map)
foreach(level none all)
    check(build-${level} 0 "${source}" "" "${GOAT_EXECUTABLE}" build demo/app.gmod
        --native off --optimize ${level} --module-dir ${level} --print-source-code)
    check(map-${level} 0 "${map}" "" "${LOCATIONS}" "${level}/demo/1.0.0.gbin")
endforeach()
file(REMOVE_RECURSE "${work}")
message(STATUS "Debugger study results in ${REPORT_DIR}")
