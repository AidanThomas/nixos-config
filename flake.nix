{
  description = "NixOS System Configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    quickshell-config = {
      url = "github:AidanThomas/quickshell";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    codex.url = "github:sadjow/codex-cli-nix/v0.180.0";
    hyprland-config = {
      url = "github:AidanThomas/hyprland-config";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    nixpkgs,
    nixpkgs-unstable,
    home-manager,
    ...
  } @ inputs: let
    lib = nixpkgs.lib;
    system = "x86_64-linux";
    pkgs = import nixpkgs {
      inherit system;
      overlays = import ./overlays;
    };
    pkgs-unstable = import nixpkgs-unstable {
      inherit system;
      overlays = import ./overlays;
    };
    configurations = ["desktop" "laptop"];

    defaultSettings = import ./users/defaults.nix;
    settingsFor = name: let
      host = import ./users/${name}/settings.nix;
    in
      lib.recursiveUpdate (lib.recursiveUpdate defaultSettings host) {
        inherit name;
        home.importFiles = defaultSettings.home.importFiles ++ (host.home.importFiles or []);
      };

    nixosConfig = name: let
      settings = settingsFor name;
    in
      lib.nixosSystem {
        inherit system;
        modules =
          [
            inputs.hyprland-config.nixosModules.default
            ./configuration.nix
            ./users/${name}/hardware-configuration.nix
          ]
          ++ settings.sys.importFiles;
        specialArgs = {
          inherit settings system inputs;
        };
      };

    homeConfig = name:
      home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [
          ./home.nix
        ];
        extraSpecialArgs = {
          settings = settingsFor name;
          inherit inputs;
          inherit pkgs-unstable;
        };
      };
  in {
    nixosConfigurations = lib.listToAttrs (map
      (configName: {
        name = configName;
        value = nixosConfig configName;
      })
      configurations);
    homeConfigurations = lib.listToAttrs (map
      (configName: {
        name = configName;
        value = homeConfig configName;
      })
      configurations);

    devShells.${system} = {
      development = import ./components/shells/development.nix {inherit pkgs;};
    };
  };
}
