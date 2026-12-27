{
  name = "laptop";
  usr = {
    username = "aidant";
    kb = {
      layout = "us";
      keymap = "us";
    };
    display = {
      wm = "hyprland";
      pointerSensitivity = 0;
      statusbar = "eww";
      backend = "wayland";
    };
    terminal = "ghostty";
  };
  sys = {
    hostname = "nixos";
  };
  importFiles = [
    # Programs
    ../../components/programs/git.nix
    ../../components/programs/bash.nix
    ../../components/programs/codex.nix
    ../../components/terminals/kitty.nix

    # Services
    ../../components/services/caffeine.nix
  ];
}
