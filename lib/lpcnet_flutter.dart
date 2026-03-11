import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';
import 'package:ffi/ffi.dart';

enum LpcNetMode {
  mode1600;

  static const int sampleRateHz = 16000;
  static const int packetSamples = 640;
  static const int encodedBytes = 8;
  static const int packetDurationMs = 40;
  static const int bytesPerSecond = 200;
}

typedef _LpcNetEncoderCreateFn = Pointer<Void> Function();
typedef _LpcNetEncoderCreateDart = Pointer<Void> Function();
typedef _LpcNetEncoderDestroyFn = Void Function(Pointer<Void> st);
typedef _LpcNetEncoderDestroyDart = void Function(Pointer<Void> st);
typedef _LpcNetEncodeFn =
    Int32 Function(Pointer<Void> st, Pointer<Int16> pcm, Pointer<Uint8> buf);
typedef _LpcNetEncodeDart =
    int Function(Pointer<Void> st, Pointer<Int16> pcm, Pointer<Uint8> buf);

typedef _LpcNetDecoderCreateFn = Pointer<Void> Function();
typedef _LpcNetDecoderCreateDart = Pointer<Void> Function();
typedef _LpcNetDecoderDestroyFn = Void Function(Pointer<Void> st);
typedef _LpcNetDecoderDestroyDart = void Function(Pointer<Void> st);
typedef _LpcNetDecodeFn =
    Int32 Function(Pointer<Void> st, Pointer<Uint8> buf, Pointer<Int16> pcm);
typedef _LpcNetDecodeDart =
    int Function(Pointer<Void> st, Pointer<Uint8> buf, Pointer<Int16> pcm);

DynamicLibrary _loadLib() {
  if (Platform.isAndroid) return DynamicLibrary.open('liblpcnet_flutter.so');
  return DynamicLibrary.process();
}

class LpcNet {
  LpcNet._(this._encoder, this._decoder, this._lib);

  final Pointer<Void> _encoder;
  final Pointer<Void> _decoder;
  final DynamicLibrary _lib;

  late final _LpcNetEncodeDart _encode = _lib
      .lookupFunction<_LpcNetEncodeFn, _LpcNetEncodeDart>('lpcnet_encode');
  late final _LpcNetDecodeDart _decode = _lib
      .lookupFunction<_LpcNetDecodeFn, _LpcNetDecodeDart>('lpcnet_decode');

  static LpcNet create() {
    final lib = _loadLib();
    final createEncoder = lib
        .lookupFunction<_LpcNetEncoderCreateFn, _LpcNetEncoderCreateDart>(
          'lpcnet_encoder_create',
        );
    final createDecoder = lib
        .lookupFunction<_LpcNetDecoderCreateFn, _LpcNetDecoderCreateDart>(
          'lpcnet_decoder_create',
        );
    final encoder = createEncoder();
    final decoder = createDecoder();
    if (encoder == nullptr || decoder == nullptr) {
      throw StateError('Failed to create LPCNet encoder/decoder');
    }
    return LpcNet._(encoder, decoder, lib);
  }

  Uint8List encode(Int16List pcmSamples) {
    if (pcmSamples.isEmpty) return Uint8List(0);
    if (pcmSamples.length % LpcNetMode.packetSamples != 0) {
      throw ArgumentError(
        'LPCNet expects chunks aligned to ${LpcNetMode.packetSamples} samples',
      );
    }

    final packetCount = pcmSamples.length ~/ LpcNetMode.packetSamples;
    final result = Uint8List(packetCount * LpcNetMode.encodedBytes);
    final pcmPtr = calloc<Int16>(LpcNetMode.packetSamples);
    final outPtr = calloc<Uint8>(LpcNetMode.encodedBytes);

    try {
      for (var i = 0; i < packetCount; i++) {
        final pcmOffset = i * LpcNetMode.packetSamples;
        for (var s = 0; s < LpcNetMode.packetSamples; s++) {
          pcmPtr[s] = pcmSamples[pcmOffset + s];
        }
        final rc = _encode(_encoder, pcmPtr, outPtr);
        if (rc != 0) {
          throw StateError('lpcnet_encode failed with code $rc');
        }
        final outOffset = i * LpcNetMode.encodedBytes;
        for (var b = 0; b < LpcNetMode.encodedBytes; b++) {
          result[outOffset + b] = outPtr[b];
        }
      }
    } finally {
      calloc.free(pcmPtr);
      calloc.free(outPtr);
    }

    return result;
  }

  Int16List decode(Uint8List encoded) {
    if (encoded.isEmpty) return Int16List(0);
    if (encoded.length % LpcNetMode.encodedBytes != 0) {
      throw ArgumentError(
        'LPCNet expects payloads aligned to ${LpcNetMode.encodedBytes} bytes',
      );
    }

    final packetCount = encoded.length ~/ LpcNetMode.encodedBytes;
    final result = Int16List(packetCount * LpcNetMode.packetSamples);
    final inPtr = calloc<Uint8>(LpcNetMode.encodedBytes);
    final pcmPtr = calloc<Int16>(LpcNetMode.packetSamples);

    try {
      for (var i = 0; i < packetCount; i++) {
        final inOffset = i * LpcNetMode.encodedBytes;
        for (var b = 0; b < LpcNetMode.encodedBytes; b++) {
          inPtr[b] = encoded[inOffset + b];
        }
        final rc = _decode(_decoder, inPtr, pcmPtr);
        if (rc != 0) {
          throw StateError('lpcnet_decode failed with code $rc');
        }
        final pcmOffset = i * LpcNetMode.packetSamples;
        for (var s = 0; s < LpcNetMode.packetSamples; s++) {
          result[pcmOffset + s] = pcmPtr[s];
        }
      }
    } finally {
      calloc.free(inPtr);
      calloc.free(pcmPtr);
    }

    return result;
  }

  void destroy() {
    final destroyEncoder = _lib
        .lookupFunction<_LpcNetEncoderDestroyFn, _LpcNetEncoderDestroyDart>(
          'lpcnet_encoder_destroy',
        );
    final destroyDecoder = _lib
        .lookupFunction<_LpcNetDecoderDestroyFn, _LpcNetDecoderDestroyDart>(
          'lpcnet_decoder_destroy',
        );
    destroyEncoder(_encoder);
    destroyDecoder(_decoder);
  }

  static Future<Uint8List> encodeInIsolate(Int16List pcm) {
    return Isolate.run(() {
      final codec = LpcNet.create();
      try {
        return codec.encode(pcm);
      } finally {
        codec.destroy();
      }
    });
  }

  static Future<Int16List> decodeInIsolate(Uint8List encoded) {
    return Isolate.run(() {
      final codec = LpcNet.create();
      try {
        return codec.decode(encoded);
      } finally {
        codec.destroy();
      }
    });
  }
}
