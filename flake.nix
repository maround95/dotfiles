{
  description = "Target-first flake starter";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    stable.url = "github:NixOS/nixpkgs/nixos-24.11";
    unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    unstable-small.url = "github:NixOS/nixpkgs/nixos-unstable-small";

    flake-parts.url = "github:hercules-ci/flake-parts";
    nix-wrapper-modules = {
      url = "github:nix-community/nix-wrapper-modules/e40208b34e08f764e6b972eb0ee919706e960eb2";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    duxshell = {
      url = "github:duxlabs-dev/dux-shell/v2.0.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    fenix.url = "github:nix-community/fenix";
    firefox-addons = {
      url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hyprland = {
      url = "github:hyprwm/Hyprland/76edafffc68951a66b094806659ac4823e22c624";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hardware.url = "github:nixos/nixos-hardware/master";
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    lanzaboote = {
      url = "github:nix-community/lanzaboote";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nvim-maroun = {
      url = "github:maround95/nvim-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    workmux.url = "github:raine/workmux/16c9ecb5da576d68d93946a430dd471b7405a60d";

    # Optional private/secrets flake.
    # If present, core will import layered modules from:
    #   inputs.secrets.modules.secrets.<family>.<system>.common
    #   inputs.secrets.modules.secrets.<family>.<system>.outputs.<outputName>.modules
    #   inputs.secrets.modules.secrets.home.<system>.outputs.<outputName>.users.<user>
    # Present layers must be lists; missing layers are []. Output identity, not hostname.

    secrets = {
      url = "github:maround95/secrets-stub";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    darwin = {
      url = "github:LnL7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      debug = true;

      systems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];

      imports = [
        ./core
        ./aspects
        ./profiles
        ./outputs
        ./wrappers
      ];
    };
}
