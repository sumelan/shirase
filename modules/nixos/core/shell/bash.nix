{
  config,
  pkgs,
  ...
}: let
  inherit (pkgs.lib) getExe;
in {
  programs.bash = let
    histFile = "/persist${config.hjem.users.sumelan.xdg.data.directory}/bash/.bash_history";
  in {
    enable = true;
    completion.enable = true;
    shellAliases = {
      ehistory = "nvim ${histFile}";
    };

    interactiveShellInit = let
      flags = "--cmd cd";
    in
      # sh
      ''
        HISTFILE=${histFile}
        mkdir -p "$(dirname "$HISTFILE")"

        # Change cursor with support for inside/outside tmux
        function _set_cursor() {
            if [[ $TMUX = "" ]]; then
              echo -ne $1
            else
              echo -ne "\ePtmux;\e\e$1\e\\"
            fi
        }

        function _set_block_cursor() {
            _set_cursor '\e[2 q'
        }
        function _set_beam_cursor() {
            _set_cursor '\e[6 q'
        }

        # set starting cursor to blinking beam
        # echo -e -n "\x1b[\x35 q"
        _set_beam_cursor

        eval "$(${getExe pkgs.zoxide} init bash ${flags} )"

        if [[ :$SHELLOPTS: =~ :(vi|emacs): ]]; then
          eval "$(${getExe pkgs.fzf} --bash)"
        fi
      '';
  };

  custom.fileSystem = {
    persist.home.directories = [
      ".local/share/bash"
    ];
    cache.home.directories = [
      ".local/share/zoxide"
    ];
  };
}
