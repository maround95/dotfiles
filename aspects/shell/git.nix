{ ... }:
{
  flake.modules.nixos.git = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.git ];
  };

  flake.modules.homeManager.git = { lib, config, ... }: {
    options.custom.identity = {
      name = lib.mkOption {
        type = lib.types.str;
        default = "Maroun";
        description = "Display name used by user-scoped tools such as Git.";
      };

      email = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Email address used by user-scoped tools such as Git.";
      };
    };

    config.programs.delta = {
      enable = true;
      enableGitIntegration = true;
      options = {
        navigate = true;
      };
    };

    config.programs.git = {
      enable = true;
      settings = {
        init.defaultBranch = "main";
        pull.rebase = true;
        push.autoSetupRemote = true;
        core.whitespace = "trailing-space,space-before-tab";
        stash.showUntrackedFiles = "all";
        user = {
          name = config.custom.identity.name;
        } // lib.optionalAttrs (config.custom.identity.email != null) {
          email = config.custom.identity.email;
        };
        merge.conflictStyle = "zdiff3";
        # pager.log = false;
      };
    };

    config.programs.zsh.shellAliases = {
      fix-worktree-fetch = ''git config remote.origin.fetch "+refs/heads/*:refs/remotes/origin/*"'';
      gs = "git status";
      gsol = "git status --oneline";
      gf = "git fetch";
      gfa = "git fetch --all";
      gp = "git pull";
      gP = "git push";
      gPf = "git push --force";
      gco = "git checkout";

      gwl = "git worktree list";

      gl = "git log";
      glol = "git log --oneline";

      gap = "git apply";
      gapc = "git apply --check";
      gapr = "git apply -R";

      gra = "git rebase --abort";
      grc = "git rebase --continue";
      grcnh = "git -c core.hooksPath=/dev/null rebase --continue";

      gcp = "git cherry-pick";
      gcpa = "git cherry-pick --abort";
      gcpc = "git cherry-pick --continue";
      gcpcnh = "git -c core.hooksPath=/dev/null cherry-pick --continue";
    };
  };
}
