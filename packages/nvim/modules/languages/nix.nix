{
  inputs,
  pkgs,
  ...
}: let
  inherit (pkgs.lib) getExe';
  nib = inputs.nib.packages.${pkgs.stdenv.hostPlatform.system}.default;
in {
  vim = {
    languages.nix = {
      enable = true;
      treesitter.enable = true;
      lsp.enable = false; # disables nil
      extraDiagnostics.enable = false; # disables statix + deadnix
      format = {
        enable = true;
        type = ["alejandra"];
      };
    };

    lsp.servers.nib = {
      cmd = [(getExe' nib "nib") "lsp"];
      filetypes = ["nix"];
      root_markers = [".nib.toml" "flake.nix" ".git"];
      # optional
      settings.nib.configuration.lint.ignore = ["unused-with"];
    };
  };
}
