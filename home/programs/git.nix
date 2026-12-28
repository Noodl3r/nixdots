{
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "Noodl3r";
        email = "echelon.r6s@gmail.com";
      };
      sendemail = {
        smtpServer = "smtp.gmail.com";
        smtpServerPort = 587;
        smtpEncryption = "tls";
        smtpUser = "echelon.r6s@gmail.com";
      };
      github.user = "Noodl3r";
      init.defaultBranch = "main";
      push.autoSetupRemote = true;
      pull.rebase = true;
    };
    includes = [
      { path = "~/.git-email-credentials"; }
    ];
  };
}
