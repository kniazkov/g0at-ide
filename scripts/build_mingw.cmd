@echo off
rem Copyright 2026 Ivan Kniazkov
rem Distributed under the MIT license. See LICENSE.txt.
setlocal
pushd "%~dp0.." || exit /b 1
cmake -S . -B build -G "MinGW Makefiles" -DCMAKE_BUILD_TYPE=Debug || goto failed
cmake --build build --config Debug --parallel || goto failed
cmake --install build --config Debug --prefix "%CD%\target" || goto failed
popd
exit /b 0

:failed
popd
exit /b 1
