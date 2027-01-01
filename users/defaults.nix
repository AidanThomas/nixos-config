{
  usr = {
    username = "aidant";
    description = "Aidan Thomas";
    cursorSize = 24;
    kb = {
      layout = "us";
      keymap = "us";
    };
    display = {
      wm = "hyprland";
      defaultSession = "hyprland";
      pointerSensitivity = 0;
      statusbar = "eww";
      backend = "wayland";
    };
    terminal = "ghostty";
  };

  sys = {
    hostname = "nixos";
    editor = "neovim";
    autoLogin = false;
    allowedTCPPorts = [];
    importFiles = [];
  };

  home.importFiles = [
    ../components/programs/git.nix
    ../components/programs/bash.nix
    ../components/programs/codex.nix
    ../components/services/caffeine.nix
  ];
}
