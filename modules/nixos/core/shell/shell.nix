{
  self,
  inputs,
  pkgs,
  ...
}: let
  inherit
    (self.packages.${pkgs.stdenv.hostPlatform.system})
    broot
    ns
    starship
    yt-dlp
    ;

  comview = inputs.comview.packages.${pkgs.stdenv.hostPlatform.system}.default;

  bat = pkgs.symlinkJoin {
    name = "bat";
    paths = [pkgs.bat];
    nativeBuildInputs = [pkgs.makeWrapper];
    postBuild = ''
      wrapProgram $out/bin/bat \
        --set BAT_PAGER "moor" \
        --add-flags "--theme='Catppuccin Frappe'" \
        --add-flags "--style='header,grid,snip'"
    '';
    meta = {
      mainProgram = "bat";
      description = "Wrapped bat package";
    };
  };

  eza = pkgs.symlinkJoin {
    name = "eza";
    paths = [pkgs.eza];
    nativeBuildInputs = [pkgs.makeWrapper];
    postBuild = ''
      wrapProgram $out/bin/eza \
        --add-flags "--icons" \
        --add-flags "--group-directories-first" \
        --add-flags "--header" \
        --add-flags "--octal-permissions" \
        --add-flags "--hyperlink"
    '';
    meta = {
      mainProgram = "eza";
      description = "Wrapped eza package";
    };
  };

  just = let
    runtimeEnv = pkgs.buildEnv {
      name = "just-runtime-env";
      pathsToLink = ["/bin"];
      paths = builtins.attrValues {
        inherit (pkgs) hyperfine;
        inherit comview;
      };
    };
  in
    pkgs.symlinkJoin {
      name = "just";
      paths = [pkgs.just];
      nativeBuildInputs = [pkgs.makeWrapper];
      postBuild = ''
        wrapProgram $out/bin/just \
          --prefix PATH : ${runtimeEnv}/bin
      '';
      meta = {
        mainProgram = "just";
        description = "Wrapped just package";
      };
    };

  moor = pkgs.symlinkJoin {
    name = "moor";
    paths = [pkgs.moor];
    nativeBuildInputs = [pkgs.makeWrapper];
    postBuild = ''
      wrapProgram $out/bin/moor \
        --set MOOR '--statusbar=bold --style=catppuccin-frappe'
    '';
    meta = {
      mainProgram = "moor";
      description = "Wrapped moor package";
    };
  };

  ripgrep = let
    ignoreFiles = pkgs.writeText "rg-ignore" ''
      .envrc
      .direnv
      .devenv
      .ignore
      *.lock
      generated.nix
      generated.json
    '';
  in
    pkgs.symlinkJoin {
      name = "rg";
      paths = [pkgs.ripgrep];
      nativeBuildInputs = [pkgs.makeWrapper];
      postBuild = ''
        wrapProgram $out/bin/rg \
          --add-flags "--smart-case" \
          --add-flags "--ignore-file ${ignoreFiles}"
      '';
      meta = {
        mainProgram = "rg";
        description = "Wrapped ripgrep package";
      };
    };
in {
  environment = {
    systemPackages = builtins.attrValues {
      inherit
        (pkgs)
        curl
        gzip # GNU zip compression program
        htop
        jq
        killall
        trash-cli
        xdg-utils
        zoxide
        ;
      inherit
        bat
        eza
        just
        moor
        ns
        ripgrep
        starship
        yt-dlp
        ;

      broot = broot.override {
        extraConfig = {
          special_paths = {
            "/persist/.zfs/snapshot/autosnap_*" = {
              list = "never";
              sum = "never";
            };
          };
        };
        extraVerbs = [
          {
            invocation = "zsnap";
            key = "ctrl-z";
            internal = "focus /persist/.zfs/snapshot";
          }
        ];
      };
    };

    variables = {
      PAGER = "moor";
      SYSTEMD_PAGER = "moor";
      SYSTEMD_PAGERSECURE = "1";
      MANPAGER = ''moor'';
      EDITOR = "nvim";
      VISUAL = "nvim";
      NIXPKGS_ALLOW_UNFREE = "1";
    };
  };
}
