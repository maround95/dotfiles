# Evaluation only: no builds or bootable host configuration required.
# nix eval --impure --json --no-write-lock-file --expr 'import ./tests/boot-settings.nix { flake = builtins.getFlake (toString ./.); }'
{ flake }:
let
  inherit (flake.inputs.nixpkgs) lib;
  pkgs = flake.allSystems.x86_64-linux._module.args.pkgs;
  modules = flake.modules.nixos;
  evaluate = selected:
    flake.inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      inherit pkgs;
      specialArgs.inputs = flake.inputs;
      modules = selected ++ [ {
        boot.loader.timeout = 7;
        boot.loader.systemd-boot.consoleMode = "max";
        boot.loader.systemd-boot.editor = false;
      } ];
    };
  regular = evaluate [ modules.boot-systemd-boot ];
  secure = evaluate [ modules.boot-secureboot ];
  combined = evaluate [ modules.boot-systemd-boot modules.boot-secureboot ];
  shared = evaluate [ ../aspects/system/boot/systemd-boot-settings.nix ];
  settings = evaluated: evaluated.config.custom.system.boot.systemd-boot.settings;
  defaults = {
    timeout = 7;
    console-mode = "max";
    editor = false;
    default = "nixos-*";
  };
  overridden = evaluate [ modules.boot-systemd-boot {
    custom.system.boot.systemd-boot.settings.timeout = 2;
  } ];
  forcedField = evaluate [ modules.boot-systemd-boot {
    custom.system.boot.systemd-boot.settings.timeout = 2;
  } ({ lib, ... }: {
    custom.system.boot.systemd-boot.settings.timeout = lib.mkForce 3;
  }) ];
  forcedWhole = evaluate [ modules.boot-systemd-boot ({ lib, ... }: {
    custom.system.boot.systemd-boot.settings = lib.mkForce { editor = true; };
  }) ];
  freeform = evaluate [ modules.boot-systemd-boot {
    custom.system.boot.systemd-boot.settings = {
      timeout = null;
      auto-entries = false;
    };
  } ];
  checks = {
    regularIndependent = settings regular == defaults
      && regular.config.boot.loader.systemd-boot.enable
      && regular.config.boot.loader.systemd-boot.configurationLimit == 8
      && regular.config.boot.loader.efi.canTouchEfiVariables
      && lib.hasInfix "/loader/loader.conf" regular.config.boot.loader.systemd-boot.extraInstallCommands;
    secureIndependent = settings secure == defaults
      && secure.config.boot.lanzaboote.settings == defaults
      && secure.config.boot.lanzaboote.enable
      && secure.config.boot.lanzaboote.pkiBundle == "/etc/secureboot"
      && !secure.config.boot.loader.systemd-boot.enable;
    combinedImports = settings combined == defaults
      && combined.config.boot.lanzaboote.settings == defaults
      && !combined.config.boot.loader.systemd-boot.enable
      && builtins.length combined.options.custom.system.boot.systemd-boot.settings.declarations == 1;
    sharedDoesNotEnable = settings shared == defaults
      && !shared.config.boot.loader.systemd-boot.enable
      && !(shared.config.boot ? lanzaboote);
    oneFieldOverride = settings overridden == defaults // { timeout = 2; };
    forcedFieldOverride = settings forcedField == defaults // { timeout = 3; };
    forcedWholeOverride = settings forcedWhole == { editor = true; };
    freeformAndNull = settings freeform == defaults // { timeout = null; auto-entries = false; };
  };
  failed = builtins.attrNames (lib.filterAttrs (_: passed: !passed) checks);
in
assert lib.assertMsg (failed == [ ]) "Boot settings evaluations failed: ${lib.concatStringsSep ", " failed}";
checks
