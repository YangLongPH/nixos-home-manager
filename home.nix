{ config, pkgs, lib, ... }:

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
    # pkgs.ghostty
    pkgs.tmux

    # Runtimes & Languages (Node, Rust, Java Temurin)
    pkgs.nodejs_20
    pkgs.rustc
    pkgs.cargo
    pkgs.temurin-bin-21  # Eclipse Temurin JDK 21
    pkgs.terraform
    
    # CLI Utilities
    pkgs.tree
    pkgs.fd
    pkgs.glab            # GitLab CLI
    pkgs.gh              # GitHub CLI 
    pkgs.ripgrep
    pkgs.meslo-lg
  ];

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    
    oh-my-zsh = {
      enable = true;
      plugins = [
        "git"
        "mvn"
        "npm"
        "podman"
        "tmux"
        "wd"
        "command-not-found"
        "fancy-ctrl-z"
        "argocd"
        "docker"
        "docker-compose"
        "gh"
        "sudo"
        "kubectl"
        "terraform"
      ];
    };

    plugins = [
      {
        name = "powerlevel10k";
        src = pkgs.zsh-powerlevel10k;
        file = "share/zsh-powerlevel10k/powerlevel10k.zsh-theme";
      }
      {
        name = "powerlevel10k-config";
        src = ./p10k-config;
        file = "p10k.zsh";
      }
    ];

    initContent= lib.mkBefore ''
      # Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
      if [[ -r "''${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-''${USER}.zsh" ]]; then
        source "''${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-''${USER}.zsh"
      fi
    '';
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
    
    settings = {
      user = {
        name = "YangLong";
        email = "yanglong.ph@gmail.com";
      };
      init = {
        defaultBranch = "main";
	core.editor = "nvim";
	pull.rebase = "true";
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

  programs.ghostty = {
    enable = true;
    enableZshIntegration = true;
    settings = {
      command = "${pkgs.zsh}/bin/zsh --login";
      theme = "TokyoNight Night";
    };
  };

  home.file = {
  };

  home.sessionVariables = {
    # JAVA_11_HOME = "${pkgs.temurin-bin-11}"; 
  };

  programs.home-manager.enable = true;
}
