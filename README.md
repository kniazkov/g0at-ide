# Goat IDE

A cross-platform IDE for writing and debugging [Goat](https://github.com/kniazkov/g0at)
programs. The first build opens an empty GTK 4 window.

## Build and run

Use a C11 compiler, CMake 3.16+, pkg-config and GTK 4 with GLib 2.74+.
Run the commands below from the repository root.

### Linux and macOS

Install the dependencies with `sudo apt install build-essential cmake pkg-config libgtk-4-dev`
on Ubuntu 24.04 or `brew install cmake pkgconf gtk4` on macOS with Xcode Command Line Tools.

```sh
./scripts/build.sh
./target/goat-ide
```

### Windows

Install the toolchain and GTK in an MSYS2 UCRT64 shell.

```sh
pacman -S --needed mingw-w64-ucrt-x86_64-{gcc,make,cmake,pkgconf,gtk4}
```

In Command Prompt, adjust the MSYS2 path if needed.

```bat
set "PATH=C:\msys64\ucrt64\bin;%PATH%"
scripts\build_mingw.cmd
target\goat-ide.exe
```

[Project decisions (Russian)](docs/decisions.md) · [MIT license](LICENSE.txt)
