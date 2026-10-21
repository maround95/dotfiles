{ ... }:
{
  flake.modules.homeManager.rofi = { lib, pkgs, config, ... }:
    let
      openProjectScript = pkgs.writeShellScriptBin "select-project.sh" ''
        dir=$(zoxide query --list | rofi -dmenu -i -matching fuzzy)
        if [[ "$dir" != "" ]]; then
            foot --title="Project: $dir" --working-directory="$dir"
        fi
      '';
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
