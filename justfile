# Embedded firmware task runner
# Usage: just <task>
# Install just: cargo install just  OR  brew install just

# Default: show available tasks
default:
    @just --list

# Configure + build
build:
    cmake -B {{BUILD_DIR}} \
      -DCMAKE_BUILD_TYPE={{CMAKE_BUILD_TYPE}} \
      -DCMAKE_EXPORT_COMPILE_COMMANDS=ON \
      -DCMAKE_TOOLCHAIN_FILE=cmake/arm-none-eabi.cmake
    cmake --build {{BUILD_DIR}} --parallel
    @echo "Binary size:"
    arm-none-eabi-size {{BUILD_DIR}}/*.elf

# Flash via OpenOCD (ST-Link)
flash:
    openocd \
      -f interface/stlink.cfg \
      -f target/{{MCU_OPENOCD_TARGET}}.cfg \
      -c "program {{BUILD_DIR}}/firmware.elf verify reset exit"

# Flash via J-Link
flash-jlink:
    JLinkExe -device {{MCU_JLINK_DEVICE}} -if SWD -speed 4000 \
      -CommandFile scripts/jlink_flash.jlink

# Open serial monitor (Ctrl+] to exit)
monitor:
    python -m serial.tools.miniterm {{SERIAL_PORT}} {{SERIAL_BAUD}} \
      --rts 0 --dtr 0

# Build + flash in one step
deploy: build flash

# Run unit tests (host, no hardware required)
test:
    cmake -B build-test -DBUILD_TESTS=ON
    cmake --build build-test
    ctest --test-dir build-test --output-on-failure

# Format all C/C++ files
format:
    find . -name "*.c" -o -name "*.cpp" -o -name "*.h" \
      | grep -v build \
      | xargs clang-format -i --style=file

# Static analysis
lint:
    clang-tidy -p {{BUILD_DIR}} $(find . -name "*.c" | grep -v build)

# Remove build artifacts
clean:
    rm -rf {{BUILD_DIR}} build-test
