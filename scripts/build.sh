#!/usr/bin/env bash
# Copyright 2026 Ivan Kniazkov
# Distributed under the MIT license. See LICENSE.txt.
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
cmake -S . -B build -DCMAKE_BUILD_TYPE=Debug
cmake --build build --config Debug --parallel
cmake --install build --config Debug --prefix "$PWD/target"
