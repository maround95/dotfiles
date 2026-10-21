{ ... }:
{
  flake.modules.homeManager.rofi =
    {
      lib,
      pkgs,
      config,
      ...
    }:
    let
      openProjectScript = pkgs.writeShellApplication {
        name = "select-project";
        runtimeInputs = [
          pkgs.zoxide
          pkgs.rofi
          pkgs.kitty
        ];
        text = ''
          dir="$(zoxide query --list | rofi -dmenu -i -matching fuzzy)"
          if [[ -n "$dir" ]]; then
            kitty --title="Project: $dir" --directory="$dir"
          fi
        '';
      };
    in
    {
      options.custom.desktop.projectPicker = lib.mkOption {
        type = lib.types.package;
        default = openProjectScript;
        description = "Packaged launcher used to select and open a project directory.";
      };

      config = {
        home.packages = with pkgs; [ rofi gojq ] ++ [ config.custom.desktop.projectPicker ];
        xdg.configFile."rofi/config.rasi".source = ./config.rasi;
      };
    };
}
