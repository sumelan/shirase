{pkgs}: let
  inherit
    (pkgs.lib)
    concatStringsSep
    concatLists
    mapAttrsToList
    ;

  # which kind of dataset each subcommand completes
  groups = {
    fs = [
      "snapshot"
      "snap"
      "receive"
      "recv"
      "create"
      "mount"
      "unmount"
      "share"
      "unshare"
      "promote"
      "upgrade"
      "userspace"
      "groupspace"
      "projectspace"
      "project"
      "allow"
      "unallow"
      "load-key"
      "unload-key"
      "change-key"
      "wait"
      "zone"
      "unzone"
      "rewrite"
      "program"
    ];
    snap = ["rollback" "clone" "send" "redact" "hold" "holds" "release" "bookmark" "diff"];
    all = ["list" "get" "set" "inherit" "destroy" "rename"];
  };
  plain = ["version"];

  types = {
    fs = "filesystem,volume";
    snap = "snapshot";
    all = "filesystem,volume,snapshot";
  };

  completer = n: t: ''
    def "nu-complete zfs ${n}" [] { try { ^zfs list -H -o name -t ${t} | lines } catch { [] } }
  '';

  externs = concatStringsSep "\n" (
    [''extern "zfs" [ ...args: string ]'']
    ++ concatLists (mapAttrsToList
      (g: subs: map (s: ''extern "zfs ${s}" [ ...args: string@"nu-complete zfs ${g}" ]'') subs)
      groups)
    ++ map (s: ''extern "zfs ${s}" [ ...args: string ]'') plain
  );
in
  pkgs.writers.writeNu "zfs-extern.nu"
  (concatStringsSep "" (mapAttrsToList completer types)
    + externs
    + "\n")
