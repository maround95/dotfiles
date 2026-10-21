{ ... }:
{
  flake.modules.homeManager.swayosd = { pkgs, ... }: {
    home.packages = [ pkgs.swayosd ];
  };
}
