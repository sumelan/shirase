_: {
  programs.lazygit = {
    enable = true;
    settings = {
      disableStartupPopups = true;
      notARepository = "skip";
      promptToReturnFromSubprocess = false;
      update.method = "never";
      git = {
        commit.signOff = true;
        parseEmoji = true;
      };
      gui = {
        theme = {
          # https://github.com/catppuccin/lazygit/blob/main/themes/frappe/pink.yml
          activeBorderColor = ["#f4b8e4" "bold"];
          inactiveBorderColor = ["#a5adce"];
          searchingActiveBorderColor = ["#e5c890"];
          optionsTextColor = ["#8caaee"];
          selectedLineBgColor = ["#414559"];
          inactiveViewSelectedLineBgColor = ["#737994"];
          cherryPickedCommitFgColor = ["#f4b8e4"];
          cherryPickedCommitBgColor = ["#51576d"];
          markedBaseCommitFgColor = ["#8caaee"];
          markedBaseCommitBgColor = ["#e5c890"];
          unstagedChangesColor = ["#e78284"];
          defaultFgColor = ["#c6d0f5"];
          authorColors = {
            "*" = "#babbf1";
          };
        };
        showListFooter = false;
        showRandomTip = false;
        showCommandLog = false;
        showBottomLine = false;
        nerdFontsVersion = "3";
      };
    };
  };
}
