{
  pkgs ? import <nixpkgs> {
    config = {
      allowUnfree = true;
      cudaSupport = true;
    };
  },
}:

let
  cudaStdenv = pkgs.cudaPackages.backendStdenv;
  llvm23 = pkgs.llvmPackages_23;
  cudaToolkit = pkgs.cudaPackages.cudatoolkit;
  cudaNvcc = pkgs.cudaPackages.cuda_nvcc;

  # clangdWithGcc = pkgs.writeShellScriptBin "clangd" ''
  #   exec env LC_ALL=C ${llvm23.clang-tools}/bin/clangd \
  #     --query-driver=${cudaStdenv.cc}/bin/g++,${cudaStdenv.cc}/bin/gcc \
  #     --compile-commands-dir=build/default \
  #     "$@"
  # '';
  clangdWithGcc = pkgs.writeShellScriptBin "clangd" ''
    exec ${pkgs.clang-tools}/bin/clangd \
      --compile-commands-dir=build/default \
      "$@"
  '';

  clangdConfig = pkgs.writeText ".clangd" ''
    CompileFlags:
      CompilationDatabase: build/default
      Remove:
        - -forward-unknown-to-host-compiler
        - "--generate-code*"
        - --use_fast_math
        - --expt-relaxed-constexpr
        - --extended-lambda
        - -Xcompiler*
        - -rdc=true
        - -arch=*
      Add:
        - --cuda-path=${cudaToolkit}
        - --cuda-gpu-arch=sm_89
        - -xcuda
        - --no-cuda-version-check
        - -isystem${cudaStdenv.cc}/include/c++/${cudaStdenv.cc.version}
        - -isystem${cudaStdenv.cc}/include/c++/${cudaStdenv.cc.version}/x86_64-unknown-linux-gnu
  '';

  cmakeWithNixCompiler = pkgs.writeShellScriptBin "cmake" ''
    exec ${pkgs.cmake}/bin/cmake \
      -DCMAKE_C_COMPILER=${cudaStdenv.cc}/bin/gcc \
      -DCMAKE_CXX_COMPILER=${cudaStdenv.cc}/bin/g++ \
      "$@"
  '';
in

pkgs.mkShell.override { stdenv = cudaStdenv; } {
  packages =
    with pkgs;
    [
      cmakeWithNixCompiler
      ninja
      python3
      gnumake
      clangdWithGcc
      llvm23.clang-tools
    ]
    ++ (with pkgs.cudaPackages; [
      cudatoolkit
      markForCudatoolkitRootHook
      setupCudaHook
    ]);

  shellHook = ''
    export CC=${cudaStdenv.cc}/bin/gcc
    export CXX=${cudaStdenv.cc}/bin/g++
    export CUDA_PATH=${cudaToolkit}
    export CUDAToolkit_ROOT=${cudaToolkit}
    export CUDACXX=${cudaNvcc}/bin/nvcc

    ln -sf ${clangdConfig} .clangd
    echo "[nix-shell] .clangd -> ${clangdConfig}"
  '';
}
