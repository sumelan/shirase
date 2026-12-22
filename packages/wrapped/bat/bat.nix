{
  self,
  pkgs,
}: let
  inherit (self.packages.${pkgs.stdenv.hostPlatform.system}) moor;
  runtimeEnv = pkgs.buildEnv {
    name = "bat-runtime-env";
    pathsToLink = ["/bin"];
    paths = [
      moor
    ];
  };
in
  pkgs.symlinkJoin {
    name = "bat";
    paths = with pkgs; [bat];
    nativeBuildInputs = with pkgs; [makeWrapper];
    postBuild = ''
      wrapProgram $out/bin/bat \
        --prefix PATH : ${runtimeEnv}/bin \
        --set BAT_PAGER "moor" \
        --add-flags "--theme='Catppuccin Frappe'" \
        --add-flags "--style='header,grid,snip'"
    '';
    meta = {
      mainProgram = "bat";
      description = "Wrapped bat package";
    };
  }
