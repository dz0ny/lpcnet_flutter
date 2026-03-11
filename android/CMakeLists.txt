cmake_minimum_required(VERSION 3.18)
project(lpcnet_flutter VERSION 0.1.0)

set(LPCNET_ROOT "${CMAKE_CURRENT_SOURCE_DIR}/../src/lpcnet")
set(LPCNET_SRC "${LPCNET_ROOT}/src")
set(LPCNET_INCLUDE "${LPCNET_ROOT}/include")

set(LPCNET_SOURCES
    ${LPCNET_SRC}/common.c
    ${LPCNET_SRC}/freq.c
    ${LPCNET_SRC}/kiss_fft.c
    ${LPCNET_SRC}/pitch.c
    ${LPCNET_SRC}/celt_lpc.c
    ${LPCNET_SRC}/nnet.c
    ${LPCNET_SRC}/lpcnet.c
    ${LPCNET_SRC}/lpcnet_dec.c
    ${LPCNET_SRC}/lpcnet_enc.c
    ${LPCNET_SRC}/ceps_codebooks.c
    ${LPCNET_SRC}/nnet_data.c
)

add_library(lpcnet_flutter SHARED
    src/main/cpp/lpcnet_flutter.c
    ${LPCNET_SOURCES}
)

target_include_directories(lpcnet_flutter PRIVATE
    ${LPCNET_INCLUDE}
    ${LPCNET_SRC}
)

target_compile_definitions(lpcnet_flutter PRIVATE
    LPCNET_BUILD=1
    DISABLE_DOT_PROD=1
)

find_library(log-lib log)
target_link_libraries(lpcnet_flutter ${log-lib} m)
