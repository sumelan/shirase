set shell := ["nu", "-c"]

# env
export NH_FLAKE := `echo $env.PWD`
export HOSTNAME := `hostname`
export NIXPKGS_ALLOW_UNFREE := "1"

[group('DEFAULT')]
[doc('List the recipes.')]
@default:
    just --list --unsorted

[group('CHECK')]
[doc('Check whether the flake evaluates and run its tests.')]
@check:
    git add -A
    nix flake check

[group('OPTIMISE')]
[doc('Replace identical files in the store by hard links.')]
@optimise:
    nix-store --optimise -v

[group('REBUILD')]
[doc('Build and activate the new configuration.')]
@test *opt:
    git add -A
    nh os test {{ opt }}

[group('REBUILD')]
[doc('Build and activate the new configuration, and make it the boot default.')]
@switch *opt:
    git add -A
    nh os switch {{ opt }}

[group('CLEAN')]
[doc('Clean all profiles but keep 5 generations.')]
@clean:
    nh clean all --keep 5

[group('UPDATE')]
[doc('Interactively update inputs witn diff.')]
@update:
    tack-diff
    git add -A

[group('GIT')]
[doc('Show changes between commit and working tree.')]
@diff:
    comview watch -- git diff HEAD
    git add -A

[group('GIT')]
[doc('Show HEAD.')]
@show:
    comview watch -- git show HEAD
    git add -A

[group('EVAL')]
[doc('Evaluate Nix expression on current host.')]
@eval:
    $env.NIX_SHOW_STATS = "1"
    nix eval .#nixosConfigurations.{{ HOSTNAME }}.config.system.build.toplevel --substituters " " --option eval-cache false --raw --read-only

[group('EVAL')]
[doc('Measure eval time on current host')]
@time:
    hyperfine 'nix eval .#nixosConfigurations.{{ HOSTNAME }}.config.system.build.toplevel --substituters " " --option eval-cache false --raw --read-only'
