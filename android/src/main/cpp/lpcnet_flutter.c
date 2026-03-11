/**
 * Thin shim that keeps LPCNet symbols visible to Dart FFI.
 */
#include "lpcnet.h"

void *_lpcnet_flutter_keep_symbols(void) {
    return (void *)lpcnet_encoder_create;
}
