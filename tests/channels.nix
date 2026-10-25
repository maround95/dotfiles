# Evaluation only. Unselected sources throw before they can be imported.
{ flake }:
let
  system = "x86_64-linux";
  shared = flake.allSystems.${system}._module.args;
  names = [ "stable" "unstable" "unstable-small" ];
  isolated = selected:
    ((import ../core/pkgs.nix {
      inputs = builtins.listToAttrs (map (name: {
        inherit name;
        value = if name == selected then flake.inputs.${name}
          else throw "Unselected channel forced: ${name}";
      }) names);
    }).perSystem { inherit system; })._module.args;
  output = args: mainChannel:
    (import ../core/constructors.nix {
      inputs = flake.inputs;
      lib = flake.inputs.nixpkgs.lib;
      config.flake = flake;
      withSystem = _: f: f args;
    }).flake.lib.core.mkNixosOutput ({
      name = "channel-test";
      inherit system;
      modules = [ ({ channels, lib, ... }: {
        options.channelProvenance = lib.mkOption { type = lib.types.str; };
        config.channelProvenance = channels.${mainChannel.mainChannel or "unstable"}.hello.drvPath;
      }) ];
    } // mainChannel);
  checks = {
    nixpkgsAlias = flake.inputs.nixpkgs.outPath == flake.inputs.unstable.outPath;
    channelNames = builtins.attrNames shared.channels == names;
    defaultChannel = shared.pkgs.hello.drvPath == shared.channels.unstable.hello.drvPath;
    defaultConstructor =
      (output (isolated "unstable") { }).pkgs.hello.drvPath
      == shared.channels.unstable.hello.drvPath;
    selectionAndLaziness = builtins.all (name:
      let
        args = isolated name;
        selected = output args { mainChannel = name; };
      in
      builtins.attrNames args.channels == names
      && args.channels.${name}.config.allowUnfree
      && selected.pkgs.hello.drvPath == shared.channels.${name}.hello.drvPath
      && selected.config.channelProvenance == selected.pkgs.hello.drvPath
    ) names;
  };
in
assert builtins.all (passed: passed) (builtins.attrValues checks);
checks
