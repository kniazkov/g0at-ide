# Goat IDE

A cross-platform IDE for writing and debugging [Goat](https://github.com/kniazkov/g0at)
programs. The first build opens an empty GTK 4 window.

## Build and run

Use a C11 compiler, CMake 3.16+, pkg-config and GTK 4 with GLib 2.74+.
Run the commands below from the repository root.

### Linux and macOS

Install the dependencies with `sudo apt install build-essential cmake pkg-config libgtk-4-dev`
on Ubuntu 24.04 or `brew install cmake pkgconf gtk4` on macOS with Xcode Command Line Tools.
On Intel Macs, CI uses GTK and its build dependencies from conda-forge.

```sh
./scripts/build.sh
./target/goat-ide
```

### Windows (x64)

To **run** a portable build, extract the entire ZIP and open `goat-ide.exe`.
Keep the DLLs and the `lib` and `share` directories next to it. No MSYS2
installation or PATH changes are needed.

To **build**, install the toolchain and GTK in the **MSYS2 UCRT64** shell.

```sh
pacman -S --needed mingw-w64-ucrt-x86_64-{gcc,make,cmake,pkgconf,gtk4}
```

Then run the following in **PowerShell** from the repository root.
Adjust the MSYS2 path if needed. The PATH change lasts for this session only.

```powershell
$env:Path = "C:\msys64\ucrt64\bin;$env:Path"
pkg-config --modversion gtk4 gio-2.0
.\scripts\build_mingw.cmd
.\target\goat-ide.exe
```

In Command Prompt, use `set "PATH=C:\msys64\ucrt64\bin;%PATH%"` instead
of the PowerShell assignment.

If CMake reports missing `gtk4` or `gio-2.0` after switching from MINGW64,
check that `Get-Command cmake, gcc, pkg-config` finds all three in
`ucrt64\bin` and that the version check above prints both versions.
Reset the cached compiler and package paths once (CMake 3.24+).

```powershell
cmake --fresh -S . -B build -G "MinGW Makefiles" -DCMAKE_BUILD_TYPE=Debug
.\scripts\build_mingw.cmd
```

The script replaces the generated `target\` directory and creates
`build\goat-ide-windows-x86_64.zip` with the same contents.

## Test the window model

After a regular build, run `ctest -C Debug --output-on-failure` from `build/`.
To build and test just the C11 model without GTK or a display, run these
commands from the repository root.

```sh
cmake -S . -B build/model -DGOAT_IDE_BUILD_UI=OFF -DCMAKE_BUILD_TYPE=Debug
cmake --build build/model --config Debug
cd build/model
ctest -C Debug --output-on-failure
```

The `model.window_state` test starts one window in running mode and destroys
it. The other window stays ready with no project. The test also checks mode
transitions and creation of a fresh window state.

## Check the interpreter version interface

The [version study (Russian)](docs/goat-version.md) covers Goat revision
[`4b0d68b`](https://github.com/kniazkov/g0at/tree/4b0d68b9a100cc2556453ee65b5f8e5cefa0db5f).
It exits with code 1 for `goat --version`. [Goat #1405](https://github.com/kniazkov/g0at/pull/1405)
added this query. The [later build](https://github.com/kniazkov/g0at/tree/7a213f997e43d88288340c86099ed066dc35b9db)
reports `goat 0.0.1`.

Run these independent experiments only on trusted binaries. The first runs
all three pinned tools and passes when it reproduces the missing interface.
The second runs only the specified interpreter and requires the
single-line reply `goat MAJOR.MINOR.PATCH`, exit code 0 and empty stderr.

```sh
cmake -DGOAT_BIN_DIR=/absolute/path/to/pinned/bin -DREPORT_DIR=build/baseline -P test/version/baseline.cmake
cmake -DGOAT_EXECUTABLE=/absolute/path/to/goat -DREPORT_DIR=build/candidate -P test/version/probe.cmake
```

Each command records the process result, stdout and stderr separately.
The timeout is five seconds. Regular CTest runs use a controlled fixture
and require no Goat installation. The UI does not run these experiments.

## Check the debugger interface

The [debugger study (Russian)](docs/goat-debugger.md) uses the real interpreter
and its bytecode decoder. Run this separate build from the IDE repository root
with a trusted Goat checkout. Use a fresh build directory for each revision.

```sh
git clone https://github.com/kniazkov/g0at.git build/goat-source
git -C build/goat-source checkout --detach 4b0d68b9a100cc2556453ee65b5f8e5cefa0db5f
cmake -S test/debug -B build/debugger "-DGOAT_SOURCE_DIR=$PWD/build/goat-source" -DCMAKE_BUILD_TYPE=Release
cmake --build build/debugger --parallel 4 --target debug_locations
cd build/debugger
ctest -R '^research[.]goat_debugger$' --output-on-failure
```

In PowerShell, select UCRT64 as above and add `-G "MinGW Makefiles"` to
the configure command. The experiment needs a C compiler and no GTK.
It checks the output of `twice(21)`, the **rejection** of `--debug`, real
diagnostics and the instruction positions for both optimization levels.
See `build/debugger/report/` for the process results and both streams.
Live debugging depends on [Goat #1411](https://github.com/kniazkov/g0at/issues/1411).

[Main window specification (Russian)](docs/main-window.md) ·
[Project decisions (Russian)](docs/decisions.md) · [MIT license](LICENSE.txt)
