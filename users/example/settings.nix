# Copy into users/<host>/settings.nix and keep only the overrides you need.
# Shared values and Home Manager imports come from users/defaults.nix.
# Add hardware-configuration.nix to the host directory and register it in flake.nix.
{
  sys.hostname = "example";
  # Set these once for a new installation and preserve them on updates.
  sys.stateVersion = "26.05";
  usr.stateVersion = "26.05";
  usr.username = "your-username";
  usr.description = "Your Name";

  # sys.editor = "vim";
  # sys.autoLogin = true;
  # sys.allowedTCPPorts = [3000];

  # Optional host-specific Home Manager modules are added to the shared list.
  # home.importFiles = [../../components/terminals/kitty.nix];
  # sys.importFiles = [./extra/nixos.nix];
}
