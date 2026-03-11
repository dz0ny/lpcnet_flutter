# lpcnet_flutter

Flutter FFI plugin wrapping [Xiph LPCNet](https://github.com/xiph/LPCNet) for low-bitrate voice encoding and decoding.

## Status

This package was extracted from the MeshCore SAR workspace and is intended to be usable as a standalone Flutter plugin.

Current integration notes:

- Dart API lives in `lib/lpcnet_flutter.dart`
- Android uses CMake-based native builds
- iOS and macOS use CocoaPods with an amalgamated C source entrypoint
- LPCNet source and model data are vendored under `src/lpcnet`

## Source provenance

Vendored LPCNet sources are based on upstream revision `2d22197`, paired with the matching published model bundle.

## Android ABI note

The current Android plugin build is limited to:

- `arm64-v8a`
- `x86_64`

This avoids upstream LPCNet 32-bit ARM NEON build issues in the bundled source snapshot.
