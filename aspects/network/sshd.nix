{ ... }:
{
  flake.modules.nixos.sshd = { ... }: {
    services.openssh = {
      enable = true;
      settings = {
        PasswordAuthentication = false;
      };
    };
  };
}
