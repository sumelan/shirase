{pkgs}:
pkgs.buildGoModule (finalAttrs: {
  pname = "comview";
  version = "0.3.0";

  src = pkgs.fetchFromGitHub {
    owner = "rockorager";
    repo = "comview";
    tag = "v${finalAttrs.version}";
    hash = "sha256-9wAz+TwamMtNkBH0Og2wy2SPlM1QiQzuizRrkYq5EfM=";
  };

  vendorHash = "sha256-f7Q4+Bd22xnxkOWjgv4TzPmgZTNHhYvMtoVyl9anGzc=";

  subPackages = ["cmd/comview"];
  env.CGO_ENABLED = 0;
  ldflags = ["-s" "-w"];

  meta = {
    description = "Terminal diff viewer and code review tool";
    homepage = "https://github.com/rockorager/comview";
    license = pkgs.lib.licenses.mit;
    mainProgram = "comview";
  };
})
