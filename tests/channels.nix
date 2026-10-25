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
  context = args: mainChannel:
    (import ../core/constructors.nix {
      inputs = flake.inputs;
      lib = flake.inputs.nixpkgs.lib;
      config.flake = flake;
      withSystem = _: f: f args;
    }).flake.lib.core.mkOutputContext ({
      name = "channel-test";
      inherit system;
      target = { host = "channel-test"; platform = "linux"; kind = "system"; };
    } // mainChannel);
  checks = {
    channelNames = builtins.attrNames shared.channels == names;
    defaultChannel = shared.pkgs.hello.drvPath == shared.channels.unstable.hello.drvPath;
    defaultConstructor =
      (context (isolated "unstable") { }).pkgs.hello.drvPath
      == shared.channels.unstable.hello.drvPath;
    selectionAndLaziness = builtins.all (name:
      let
        args = isolated name;
        ctx = context args { mainChannel = name; };
      in
      builtins.attrNames args.channels == names
      && args.channels.${name}.config.allowUnfree
      && ctx.pkgs.hello.drvPath == shared.channels.${name}.hello.drvPath
      && ctx.specialArgs.channels.${name}.hello.drvPath == ctx.pkgs.hello.drvPath
    ) names;
  };
in
assert builtins.all (passed: passed) (builtins.attrValues checks);
checks
