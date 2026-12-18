{ inputs, ... }:
[
  (final: prev: {
    nur = inputs.nur.legacyPackages.${prev.stdenv.hostPlatform.system};
  })
]
