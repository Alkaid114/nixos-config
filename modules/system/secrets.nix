{
  inputs,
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
}
