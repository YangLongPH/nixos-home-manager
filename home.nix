{ config, pkgs, ... }:

{
  nixpkgs.config.allowUnfree = true;
  home.username = "yanglong";
  home.homeDirectory = "/home/yanglong";

  home.stateVersion = "25.11"; # Please read the comment before changing.

  home.packages = [
    # Google Chrome & Drive 
    (pkgs.symlinkJoin {
      name = "google-chrome-wrapped";
      paths = [ pkgs."google-chrome" ];
      buildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/google-chrome \
          --add-flags "--no-sandbox"
      '';
    })
   
    # Dev Tools & Editors
    pkgs.git
    pkgs.neovim
    pkgs.lazygit
    pkgs.lazydocker
    pkgs.ghostty
    pkgs.tmux

    # Runtimes & Languages (Node, Rust, Java Temurin)
    pkgs.nodejs_20       # Cài Node.js (Thay thế hoàn toàn cho nvm/npm trong Nix)
    pkgs.rustc
    pkgs.cargo
    # pkgs.temurin-bin-11  # Eclipse Temurin JDK 11
    pkgs.temurin-bin-21  # Eclipse Temurin JDK 21
    pkgs.terraform
    
    # CLI Utilities
    pkgs.tree
    pkgs.fd
    pkgs.glab            # GitLab CLI
    pkgs.gh              # GitHub CLI 
  ];

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    
    oh-my-zsh = {
      enable = true;
      plugins = [ "git" "sudo" "zoxide" "fzf" ];
      theme = "robbyrussell";
    };

    shellAliases = {
      ll = "ls -l";
      v = "nvim";
      g = "lazygit";
      d = "lazydocker";
    };
  };
  
  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.bat = {
    enable = true;
  };

  programs.git = {
    enable = true;
    
    userName = "YangLong";
    userEmail = "yanglong.ph@gmail.com";

    extraConfig = {
      init.defaultBranch = "main";
      core = {
        editor = "nvim";
      };
      pull = {
        rebase = true;
      };
    };

    ignores = [
      "*.swp"
      "*.swo"
      ".DS_Store"
      ".idea/"
      ".vscode/"
      "node_modules/"
    ];
  };

  home.file = {
  };

  home.sessionVariables = {
    JAVA_11_HOME = "${pkgs.temurin-bin-11}"; 
  };

  programs.home-manager.enable = true;
}
