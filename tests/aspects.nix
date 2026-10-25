# Evaluation only: no builds or bootable host configuration required.
# nix eval --impure --json --no-write-lock-file --expr 'import ./tests/aspects.nix { flake = builtins.getFlake (toString ./.); }'
{ flake }:
let
  modules = flake.modules.nixos;
  evaluate = selected:
    (flake.lib.core.mkNixosOutput {
      system = "x86_64-linux";
      modules = selected;
    }).config;
  plasma = evaluate [ modules.plasma ];
  sudo = evaluate [
    modules.sudo
    { custom.primaryUser = "check"; }
  ];
  combined = evaluate [
    modules.sudo
    modules.docker
    { custom.primaryUser = "check"; }
  ];
  checks = {
    plasma = plasma.services.desktopManager.plasma6.enable
      && plasma.custom.desktop.displayManager.defaultSession == "plasma"
      && plasma.custom.desktop.displayManager.defaultSessionCmd == "startplasma-wayland";
    sudo = sudo.security.sudo.enable
      && !sudo.security.sudo.wheelNeedsPassword
      && sudo.users.users.check.extraGroups == [ "wheel" ];
    sharedPrimaryUserContract = combined.virtualisation.docker.enable
      && builtins.sort builtins.lessThan combined.users.users.check.extraGroups == [ "docker" "wheel" ];
  };
in
assert builtins.all (passed: passed) (builtins.attrValues checks);
checks
