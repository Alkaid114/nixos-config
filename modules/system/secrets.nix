{
  inputs,
  pkgs,
  ...
}:
{
  imports = [ inputs.agenix.nixosModules.default ];

  age = {
    identityPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];

    secrets.sing-box-subscription = {
      file = ../../secrets/sing-box-subscription.age;
      mode = "0400";
    };
  };

  environment.systemPackages = [ inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default ];
}
