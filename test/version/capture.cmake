# Copyright 2026 Ivan Kniazkov
# Distributed under the MIT license. See LICENSE.txt.

# Keep the raw streams separate, including line endings. Pass neither a project
# file nor interactive input to the explicitly selected executable.
if(NOT DEFINED REPORT_DIR)
    set(REPORT_DIR "${CMAKE_CURRENT_BINARY_DIR}/build/goat-version")
endif()
get_filename_component(REPORT_DIR "${REPORT_DIR}" ABSOLUTE)
file(MAKE_DIRECTORY "${REPORT_DIR}")
file(WRITE "${REPORT_DIR}/stdin" "")

function(capture name executable option)
    if(NOT IS_ABSOLUTE "${executable}")
        message(FATAL_ERROR "Pass an absolute path to the trusted executable")
    endif()
    set(prefix "${REPORT_DIR}/${name}")
    string(RANDOM LENGTH 12 token)
    set(work "${REPORT_DIR}/work-${token}")
    file(MAKE_DIRECTORY "${work}")
    execute_process(COMMAND "${executable}" "${option}"
        WORKING_DIRECTORY "${work}"
        INPUT_FILE "${REPORT_DIR}/stdin"
        OUTPUT_FILE "${prefix}.stdout"
        ERROR_FILE "${prefix}.stderr"
        RESULT_VARIABLE result
        TIMEOUT 5)
    file(WRITE "${prefix}.result" "${result}\n")
    file(REMOVE_RECURSE "${work}")
    file(SIZE "${prefix}.stdout" out_size)
    file(SIZE "${prefix}.stderr" err_size)
    message(STATUS "${name}  ${executable} ${option}  result=${result}  stdout=${out_size}  stderr=${err_size}")
    set(result "${result}" PARENT_SCOPE)
    set(out_size "${out_size}" PARENT_SCOPE)
    set(err_size "${err_size}" PARENT_SCOPE)
endfunction()

# Classify the response to the proposed interface. Never parse a tool banner
# or a localized error as the interpreter's version.
function(probe_version name executable)
    capture("${name}" "${executable}" --version)
    set(version "")
    set(status invalid_output)
    if(result MATCHES "timeout")
        set(status timeout)
    elseif(NOT result MATCHES "^[0-9]+$")
        set(status process_error)
    elseif(NOT result STREQUAL "0")
        set(status nonzero_exit)
    elseif(err_size GREATER 0)
        set(status unexpected_stderr)
    elseif(out_size LESS_EQUAL 128)
        file(READ "${REPORT_DIR}/${name}.stdout" bytes HEX)
        # Check the bytes before CMake normalizes CRLF or truncates at NUL.
        if(bytes MATCHES "^([2-7][0-9a-f])+(0d)?0a$")
            file(READ "${REPORT_DIR}/${name}.stdout" line)
            set(number "(0|[1-9][0-9]*)")
            if(line MATCHES "^goat (${number}[.]${number}[.]${number})\r?\n$")
                set(version "${CMAKE_MATCH_1}")
                set(status ok)
            endif()
        endif()
    endif()
    set(status "${status}" PARENT_SCOPE)
    set(version "${version}" PARENT_SCOPE)
endfunction()
