{pkgs, ...}: let
  inherit (pkgs.lib) concatStringsSep;
in {
  environment.systemPackages = [pkgs.difftastic];

  programs.git = {
    enable = true;

    config = {
      init = {
        defaultBranch = "main";
      };
      alias = {
        # blame with ignore whitespace and track movement across all commits
        blame = "blame -w -C -C -C";
        diff = "diff --word-diff";
      };
      branch = {
        master = {
          merge = "refs/heads/master";
        };
        main = {
          merge = "refs/heads/main";
        };
        sort = "-committerdate";
      };
      core = let
        gitignores = [
          ".direnv"
          ".devenv"
          ".envrc"
          ".jj"
          "node_modules"
        ];
      in {
        excludesFile = pkgs.writeText ".gitignore" (concatStringsSep "\n" gitignores);
      };
      diff = {
        tool = "difftastic";

        guitool = "code";
        colorMoved = "default";
      };
      difftool = {
        difftastic = {
          cmd = "difft $LOCAL $REMOTE";
        };

        format = {
          pretty = "format:%C(yellow)%h%Creset -%C(red)%d%Creset %s %Cgreen(%ar) %C(bold blue)<%an>%Creset";
        };
        merge = {
          conflictstyle = "diff3";
        };
        pull = {
          rebase = true;
        };
        push = {
          default = "current";
        };
        # reuse record resolution: git automatically resolves conflicts using the recorded resolution
        rerere = {
          enabled = true;
          autoUpdate = true;
        };
        user = {
          name = "sumelan";
          email = "sumelan@proton.me";
        };
      };
    };
  };

  custom.fileSystem = {
    persist.home.directories = [
      ".config/gitbutler"
    ];
  };
}
