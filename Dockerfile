# Start with an Alpine base image (musl libc enables full static linking)
FROM alpine:latest AS builder

RUN apk add --no-cache \
    build-base \
    cmake \
    git \
    ninja \
    python3 \
    linux-headers \
    musl-dev \
    zlib-static \
    zlib-dev \
    libstdc++-dev \
    libc-dev

ENV LLVM_VERSION=llvmorg-22.1.4

RUN mkdir -p /opt/llvm \
    && cd /opt/llvm \
    && git clone --depth=1 --branch $LLVM_VERSION https://github.com/llvm/llvm-project.git \
    && mkdir -p llvm-project/build \
    && cd llvm-project/build \
    && cmake -G Ninja \
        -DLLVM_ENABLE_PROJECTS="clang;clang-tools-extra" \
        -DCMAKE_BUILD_TYPE=MinSizeRel \
        -DCMAKE_EXE_LINKER_FLAGS="-static" \
        -DCMAKE_FIND_LIBRARY_SUFFIXES=".a" \
        -DLLVM_BUILD_STATIC=ON \
        -DLLVM_ENABLE_RTTI=ON \
        -DLLVM_ENABLE_TERMINFO=OFF \
        -DLLVM_ENABLE_LIBXML2=OFF \
        -DLLVM_ENABLE_ZLIB=OFF \
        -DLLVM_INCLUDE_TESTS=OFF \
        -DLLVM_INCLUDE_EXAMPLES=OFF \
        -DLLVM_INCLUDE_BENCHMARKS=OFF \
        -DCLANG_ENABLE_STATIC_ANALYZER=OFF \
        -DCLANG_ENABLE_ARCMT=OFF \
        ../llvm \
    && ninja clang-format clang-tidy \
    && strip bin/clang-format bin/clang-tidy

FROM scratch
COPY --from=builder /opt/llvm/llvm-project/build/bin/clang-format /clang-format
COPY --from=builder /opt/llvm/llvm-project/build/bin/clang-tidy /clang-tidy
