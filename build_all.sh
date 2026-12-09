#!/bin/bash
# Build script for both v1.0 and v1.1 variants with configurable options

print_usage() {
    echo "Usage: $0 [options]"
    echo ""
    echo "Options:"
    echo "  --test              Enable display test mode"
    echo "  --dither-fast       Enable fast BW dithering"  
    echo "  --dither-best       Enable best quality BW dithering"
    echo "  --spi-40            Set SPI speed to 40MHz (stable)"
    echo "  --spi-62.5          Set SPI speed to 62.5MHz (fast, default)"
    echo "  --offset-x=N        Set X offset relative to default (+/- pixels)"
    echo "  --offset-y=N        Set Y offset relative to default (+/- pixels)"
    echo "  --clean             Clean build directory first"
    echo "  --help              Show this help"
    echo ""
    echo "Examples:"
    echo "  $0                      # Default build (62.5MHz SPI)"
    echo "  $0 --test               # Test mode build"
    echo "  $0 --spi-40             # Stable 40MHz SPI build"
    echo "  $0 --dither-fast        # Fast dither build"
    echo "  $0 --clean --test       # Clean + test mode build"
}

# Parse command line arguments
CMAKE_ARGS=""
CLEAN_BUILD=false

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Locate Ninja from PATH or the Pico SDK installation
NINJA_BIN="$(command -v ninja || true)"
if [ -z "$NINJA_BIN" ] && [ -x "$HOME/.pico-sdk/ninja/v1.12.1/ninja" ]; then
    NINJA_BIN="$HOME/.pico-sdk/ninja/v1.12.1/ninja"
fi

if [ -z "$NINJA_BIN" ]; then
    echo "Error: Ninja not found. Install Ninja or add it to PATH." >&2
    exit 1
fi

while [[ $# -gt 0 ]]; do
    case $1 in
        --test)
            CMAKE_ARGS="$CMAKE_ARGS -DENABLE_DISPLAY_TEST=ON"
            shift
            ;;
        --dither-fast)
            CMAKE_ARGS="$CMAKE_ARGS -DENABLE_BW_DITHER=ON -DDITHER_MODE=FAST"
            shift
            ;;
        --dither-best)
            CMAKE_ARGS="$CMAKE_ARGS -DENABLE_BW_DITHER=ON -DDITHER_MODE=BEST"
            shift
            ;;
        --spi-40)
            CMAKE_ARGS="$CMAKE_ARGS -DSPI_SPEED=40"
            shift
            ;;
        --spi-62.5)
            CMAKE_ARGS="$CMAKE_ARGS -DSPI_SPEED=62.5"
            shift
            ;;
        --offset-x=*)
            CMAKE_ARGS="$CMAKE_ARGS -DOFFSET_X=${1#*=}"
            shift
            ;;
        --offset-y=*)
            CMAKE_ARGS="$CMAKE_ARGS -DOFFSET_Y=${1#*=}"
            shift
            ;;
        --clean)
            CLEAN_BUILD=true
            shift
            ;;
        --help)
            print_usage
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            print_usage
            exit 1
            ;;
    esac
done

echo "Building DMG Boy Display - All Variants"
echo "======================================"

# Clean if requested
if [ "$CLEAN_BUILD" = true ]; then
    echo "Cleaning build directory..."
    rm -rf build
fi

mkdir -p build
cd build

# Configure and build
echo "Configuring project with options: $CMAKE_ARGS"
cmake .. -G Ninja -DCMAKE_MAKE_PROGRAM="$NINJA_BIN" $CMAKE_ARGS

echo "Building both variants..."
"$NINJA_BIN"

echo ""
echo "Build Results:"
echo "=============="
ls -la *.uf2 2>/dev/null | grep -E "(v1_0|v1_1)" || true

echo ""
echo "Files ready for flashing:"
echo "  dmg_boy_display_v1_0.uf2   - For v1.0 hardware"
echo "  dmg_boy_display_v1_1.uf2   - For v1.1 hardware"