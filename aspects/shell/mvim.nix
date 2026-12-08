{ inputs, ... }:
{
  flake.modules.homeManager.nvim =
    {
      pkgs,
      config,
      ...
    }:
    let
      themeToNvim = {
        nightfox = "nightfox";
        "rose-pine" = "rose-pine";
      };
      nvimColorscheme = themeToNvim.${config.custom.theme.colorscheme} or "nightfox";
      mvim = inputs.nvim-maroun.wrappers.mvim.wrap {
        inherit pkgs;
        navigation = config.custom.tmux.navigation or { };
        envDefault.MVIM_COLORSCHEME = nvimColorscheme;
      };

    in
    {
      home.packages = [
        pkgs.vim
        mvim
      ];
      home.sessionVariables.EDITOR = "mvim";

      programs.zsh.shellAliases.v = "mvim";
    };
}
