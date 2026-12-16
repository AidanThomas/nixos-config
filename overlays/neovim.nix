_: super: {
  neovim-unwrapped = super.neovim-unwrapped.overrideAttrs (oldAttrs: let
    version = "0.12.5";
  in
    super.lib.optionalAttrs (super.lib.versionOlder oldAttrs.version version) {
      version = "v${version}";
      src = super.fetchurl {
        url = "https://github.com/neovim/neovim/archive/v${version}.tar.gz";
        hash = "sha256-qBDJUzIxe9ABfhygfjdqhHLHkHXL7QD6NzfRkKigpFo=";
      };
    });
}
