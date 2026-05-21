{ config, pkgs, lib, ... }:

let
  nixgl = import <nixgl> { inherit pkgs; };
  
  gpuWrapper = nixgl.nixGLIntel; 
in
{
  nixpkgs.config.allowUnfree = true;
  home.username = "yanglong";
  home.homeDirectory = "/home/yanglong";

  home.stateVersion = "25.11"; # Please read the comment before changing.
  targets.genericLinux.enable = true;

  home.packages = [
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
    (pkgs.writeShellScriptBin "ghostty-gl" ''
      exec ${gpuWrapper}/bin/nixGLIntel ${pkgs.ghostty}/bin/ghostty "$@"
    '')

    # Sway
    pkgs.swaybg        # Wallpaper utility for Wayland
    pkgs.font-awesome  # Icons for Waybar styling
    pkgs.grim
    pkgs.slurp
    pkgs.sway-contrib.grimshot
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
      theme = "Monokai Pro";
      cursor-style = "block";
      background-opacity = 0.9;
      background-blur = true;
    };
  };

  # Rofi Configuration (Application Launcher)
  programs.rofi = {
    enable = true;
    package = pkgs.rofi; # Native Wayland fork of Rofi
    theme = "solarized"; # High-contrast base theme, easily overrideable via CSS
    font = "JetBrainsMono Nerd Font 11";
  };

  # Waybar Configuration (Status Bar)
  programs.waybar = {
    enable = true;
    
    # Wrap Waybar with nixGLIntel so it handles GPU textures smoothly on Ubuntu
    package = pkgs.symlinkJoin {
      name = "waybar-wrapped";
      paths = [ pkgs.waybar ];
      buildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/waybar \
          --prefix PATH : ${gpuWrapper}/bin
      '';
    };

    settings = {
      mainBar = {
        layer = "top";
        position = "top";
        height = 32;
        modules-left = [ "sway/workspaces" "sway/mode" ];
        modules-center = [ "clock" ];
        modules-right = [ "pulseaudio" "cpu" "memory" "tray" ];

        "sway/workspaces" = {
          disable-scroll = true;
          all-outputs = true;
        };
        clock = {
          format = "{:%H:%M | %d-%m-%Y}";
          tooltip-format = "<big>{:%Y %B}</big>\n<tt><small>{calendar}</small></tt>";
        };
        cpu = { format = "  {usage}%"; };
	memory = { format = "󰘚  {used}GB"; };
        pulseaudio = {
          format = "{icon}  {volume}%";
          format-muted = "  Muted";
          format-icons = { default = [ "" "" "" ]; };
        };
      };
    };

    # Sleek, dark CSS matching the Ruixi-rebirth aesthetic
    style = ''
      * {
        border: none;
        font-family: "JetBrainsMono Nerd Font", "Font Awesome 6 Free", "Font Awesome 6 Brands", sans-serif;
        font-size: 13px;
      }
      window#waybar {
        background-color: rgba(26, 27, 38, 0.85);
        color: #c0caf5;
        border-bottom: 2px solid #3b4261;
      }
      #workspaces button {
        padding: 0 5px;
        color: #7aa2f7;
      }
      #workspaces button.focused {
        color: #bb9af7;
        border-bottom: 2px solid #bb9af7;
      }
      #clock, #cpu, #memory, #pulseaudio, #tray {
        padding: 0 10px;
        margin: 4px 2px;
        background-color: #24283b;
        border-radius: 4px;
      }
    '';
  };



  xdg.desktopEntries = {
    ghostty = {
      name = "Ghostty";
      genericName = "Terminal Emulator";
      exec = "ghostty-gl";
      icon = "com.mitchellh.ghostty";
      terminal = false;
      categories = [ "System" "TerminalEmulator" ];
    };

    "com.mitchellh.ghostty" = {
      name = "Ghostty (Original)";
      exec = "ghostty";
      noDisplay = true;
    };
  };

  # Manage input method list configuration (Defaults to English and Vietnamese Bamboo)
  xdg.configFile."fcitx5/profile".text = ''
    [Groups/0]
    # Input method group name
    Name=Default
    # Input method list: English is primary, Vietnamese is secondary
    Default Layout=us
    KeepCurrentState=False
    LocalLayout=

    [Groups/0/Items/0]
    Name=keyboard-us
    Layout=

    [Groups/0/Items/1]
    Name=bamboo
    Layout=

    [GroupOrder]
    0=Default
  '';

  # Manage hotkeys for switching between English and Vietnamese (e.g., Ctrl + Space)
  xdg.configFile."fcitx5/config".text = ''
    [Hotkey]
    # Hotkeys to toggle between input methods
    TriggerKeys=Control+Space
    # Dedicated hotkey to deactivate the Vietnamese input method
    DeactivateKeys=
    
    [Behavior]
    # Share input state seamlessly across all application windows
    ShareInputState=All
  '';

  # Enable and configure Sway Window Manager
  wayland.windowManager.sway = {
    enable = true;
    
    # Force Sway to use your Ubuntu AMD hardware drivers via nixGL
    package = pkgs.symlinkJoin {
      name = "sway-wrapped";
      paths = [ pkgs.sway ];
      buildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/sway \
          --prefix PATH : ${gpuWrapper}/bin
      '';
    };

    config = {
      bars = [ { command = "waybar"; } ];
      # Use your custom Ghostty script as the default terminal modifier
      terminal = "ghostty-gl"; 
      
      modifier = "Mod4"; # Use the Super/Windows key as the main modifier

      # Basic keybindings example
      keybindings = let
         modifier = config.wayland.windowManager.sway.config.modifier;
      in pkgs.lib.mkOptionDefault {
        "${modifier}+Return" = "exec ghostty-gl";
	"${modifier}+d" = "exec rofi -show drun -show-icons";
        "${modifier}+Shift+q" = "kill";
	"Mod4+Print" = "exec ${pkgs.sway-contrib.grimshot}/bin/grimshot save active";
        "Print" = "exec ${pkgs.sway-contrib.grimshot}/bin/grimshot save screen";
        "Mod4+Shift+Print" = "exec ${pkgs.sway-contrib.grimshot}/bin/grimshot save area";
        "Mod4+Control+Print" = "exec ${pkgs.sway-contrib.grimshot}/bin/grimshot savecopy active";
      };

      # Automatically start Fcitx5 background daemon when Sway boots up
      startup = [
        # { command = "fcitx5 -d --replace"; }
	{ command = "swaybg -i ~/Pictures/07dc6c393cff22b0d1ac4110cf61304e.jpg -m fill"; }
	{ command = "sh -c 'sleep 1 && swaymsg workspace 1'"; }
      ];
    };

    # Essential environment variables for Wayland app compatibility on Ubuntu
    extraSessionCommands = ''
      export XDG_CURRENT_DESKTOP=sway
      export XDG_SESSION_TYPE=wayland
      
      # Hardware acceleration fixes for your AMD graphics
      export WLR_NO_HARDWARE_CURSORS=1
      
      # Direct GTK and Qt apps to target Fcitx5 input method architecture
      export XMODIFIERS="@im=fcitx5"
      export QT_IM_MODULE="fcitx5"
      export GTK_IM_MODULE="fcitx5"
    '';
  };

  home.file = {
  };

  home.sessionVariables = {
    # JAVA_11_HOME = "${pkgs.temurin-bin-11}"; 
  };

  programs.home-manager.enable = true;
}

