{
  sys = {
    stateVersion = "23.11";
    autoLogin = true;
    allowedTCPPorts = [3000];
    importFiles = [
      ./extra/nixos.nix
      ../profiles/vm-test.nix
    ];
  };
  usr.stateVersion = "23.11";
  home.importFiles = [../../components/terminals/kitty.nix];
}
