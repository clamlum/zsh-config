{
  description = "Standalone Zsh wrapper and NixOS/nix-darwin module configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    nix-wrapper-modules = {
      url = "github:nix-community/nix-wrapper-modules";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } (
      { config, ... }:
      {
        imports = [
          inputs.flake-parts.flakeModules.flakeModules
          inputs.flake-parts.flakeModules.modules
          inputs.nix-wrapper-modules.flakeModules.wrappers
          ./zsh.nix
          ./fastfetch.nix
          ./btop.nix
        ];

        systems = [
          "x86_64-linux"
          "aarch64-linux"
          "aarch64-darwin"
          "x86_64-darwin"
        ];

        perSystem =
          { config, ... }:
          {
            packages.default = config.packages.zsh;
          };

        flake = {
          flakeModules = {
            zsh = ./zsh.nix;
            fastfetch = ./fastfetch.nix;
            btop = ./btop.nix;
            default = {
              imports = [
                ./zsh.nix
                ./fastfetch.nix
                ./btop.nix
              ];
            };
          };

          nixosModules = {
            zsh = config.flake.modules.generic.zsh;
            fastfetch = config.flake.modules.generic.fastfetch;
            btop = config.flake.modules.generic.btop;
            default = config.flake.modules.generic.zsh;
          };
        };
      }
    );
}
