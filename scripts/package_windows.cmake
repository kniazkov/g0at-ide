# Copyright 2026 Ivan Kniazkov
# Distributed under the MIT license. See LICENSE.txt.
cmake_minimum_required(VERSION 3.16)

get_filename_component(root "${CMAKE_CURRENT_LIST_DIR}/.." ABSOLUTE)
set(build "${root}/build")
set(stage "${build}/portable")
set(target "${root}/target")
set(archive "goat-ide-windows-x86_64.zip")

# Never resolve dependencies from a previous installation. Keep the last
# successful package available if installing or archiving the new one fails.
file(REMOVE_RECURSE "${stage}")
execute_process(COMMAND "${CMAKE_COMMAND}" --install "${build}" --config Debug --prefix "${stage}"
                RESULT_VARIABLE result)
if(NOT result EQUAL 0 OR NOT EXISTS "${stage}/libgtk-4-1.dll")
    message(FATAL_ERROR "Portable installation failed. Check the MSYS2 UCRT64 toolchain.")
endif()
execute_process(COMMAND "${CMAKE_COMMAND}" -E tar cf "${build}/${archive}.tmp" --format=zip .
                WORKING_DIRECTORY "${stage}" RESULT_VARIABLE result)
if(NOT result EQUAL 0)
    message(FATAL_ERROR "Could not create ${archive}")
endif()

set(previous "${build}/previous-target")
if(EXISTS "${target}")
    file(REMOVE_RECURSE "${previous}")
    file(RENAME "${target}" "${previous}")
endif()
execute_process(COMMAND "${CMAKE_COMMAND}" -E rename "${stage}" "${target}" RESULT_VARIABLE result)
if(NOT result EQUAL 0)
    if(EXISTS "${previous}")
        file(RENAME "${previous}" "${target}")
    endif()
    message(FATAL_ERROR "Could not publish ${target}")
endif()
file(RENAME "${build}/${archive}.tmp" "${build}/${archive}")
message(STATUS "Portable build: ${target}")
message(STATUS "Archive: ${build}/${archive}")
