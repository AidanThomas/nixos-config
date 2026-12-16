{
  pkgs,
  pkgs-unstable,
  settings,
  config,
  ...
}: let
  scripts =
    map (script: ./scripts/${script})
    (builtins.attrNames (builtins.readDir ./scripts));

  quickshellWithLottie = pkgs.symlinkJoin {
    name = "quickshell-with-lottie";
    paths = [pkgs-unstable.quickshell];
    nativeBuildInputs = [pkgs.makeWrapper];
    postBuild = let
      qtlottie = pkgs-unstable.kdePackages.qtlottie;
    in ''
      for executable in quickshell qs; do
        wrapProgram "$out/bin/$executable" \
          --prefix NIXPKGS_QT6_QML_IMPORT_PATH : "${qtlottie}/lib/qt-6/qml" \
          --prefix QT_PLUGIN_PATH : "${qtlottie}/lib/qt-6/plugins"
      done
    '';
  };
in {
  imports =
    [
      ../../components/wm/${settings.usr.display.wm}.nix
      ../../components/terminals/${settings.usr.terminal}.nix
    ]
    ++ settings.importFiles
    ++ scripts;

  nixpkgs.config.allowUnfree = true;
  nixpkgs.config.permittedInsecurePackages = ["electron-25.9.0"];

  home.username = settings.usr.username;
  home.homeDirectory = "/home/" + settings.usr.username;

  # You should not change this value, even if you update Home Manager
  home.stateVersion = "24.05";

  fonts.fontconfig.enable = true;

  home.packages =
    [
      # Development
      pkgs.rustup
      pkgs.go
      pkgs.gccgo13
      pkgs.gnumake
      pkgs.lua-language-server
      pkgs.alejandra
      pkgs.tree-sitter
      pkgs.sqlc
      pkgs.jq
      pkgs.moq

      # Font
      pkgs.nerd-fonts.roboto-mono
      pkgs.protomolecule
      pkgs.zed-editor

      # Extra
      pkgs.nemo
      pkgs.ripgrep
      pkgs.fd
      pkgs.fzf
      pkgs.unzip
      pkgs.obsidian
      pkgs.discord # Use betterdiscordctl to install BetterDiscord
      pkgs.gimp
      pkgs.spotify
      pkgs.shutter
      pkgs.keepassxc
      pkgs.pulsemixer
      pkgs.runelite
      pkgs.lutris

      # Theming
      pkgs.capitaine-cursors
      pkgs.la-capitaine-icon-theme
      pkgs.qogir-theme # GTK theme
      pkgs.qogir-icon-theme # Icons and cursors

      (pkgs.writeShellScriptBin "switch-system" ''
        echo "Rebuilding nixos config for: desktop"
        sudo nixos-rebuild switch --flake ~/.dotfiles#desktop
      '')
      (pkgs.writeShellScriptBin "switch-home" ''
        echo "Rebuilding home-manager config for: desktop"
        home-manager switch --flake ~/.dotfiles#desktop
      '')
    ]
    ## Unstable packages
    ++ [
      pkgs-unstable.neovim
      quickshellWithLottie
      pkgs-unstable.kdePackages.qtdeclarative
    ];

  home.file = {
    ".config/electron-flags.conf".text =
      if settings.usr.display.backend == "wayland"
      then ''
        --enable-features=UseOzonePlatform --ozone-platform=wayland
      ''
      else '''';
    ".wallpapers".source = ../../components/symlinks/wallpapers;
    ".local/share/applications".source = ../../components/symlinks/applications;
    ".config/BetterDiscord/themes/mocha.theme.css".text = ''
       /**
       * @name Catppuccin Mocha
       * @author winston#0001
       * @authorId 505490445468696576
       * @version 0.2.0
       * @description 🎮 Soothing pastel theme for Discord
       * @website https://github.com/catppuccin/discord
       * @invite r6Mdz5dpFc
       * **/

      @import url("https://catppuccin.github.io/discord/dist/catppuccin-mocha.theme.css");
    '';
  };

  # Configure X
  xsession = {
    enable = true;
  };
  xresources = {
    properties = {
      "Xft.dpi" = 109; # Calculate using https://dpi.lv/
    };
  };
  home.pointerCursor = {
    # Themes:
    # - capitaine-cursors
    # - Qogir
    # - Qogir-dark
    name = "Qogir";
    package = pkgs.qogir-icon-theme;
    size = 36;
    gtk.enable = true;
    x11.enable = true;
  };

  # Configure gtk
  gtk = {
    # Themes:
    # - capitaine-cursors
    # - Qogir
    # - Qogir-dark
    enable = true;
    cursorTheme = {
      name = "Qogir";
      package = pkgs.qogir-icon-theme;
      size = 36;
    };
    # Themes:
    # - la-capitaine-icon-theme
    # - Qogir
    # - Qogir-dark
    iconTheme = {
      name = "Qogir-dark";
      package = pkgs.qogir-icon-theme;
    };
    # Themes:
    # - Qogir
    # - Qogir-Dark
    theme = {
      name = "Qogir-Dark";
      package = pkgs.qogir-theme;
    };
    gtk4.theme = config.gtk.theme;
  };

  # Let home manager manage itself
  programs.home-manager.enable = true;
}
