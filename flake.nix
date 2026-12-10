{
  description = "My NixOS flake: can be used to create a NixOS flake or create a local environment with the same configuration.";
  inputs = {
    nixpkgs = {
      type = "github";
      owner = "nixos";
      repo = "nixpkgs";
      # ref = "release-26.11";
      rev = "29a5e1be5635775d4cfb42cae519bb45f9e0cdcd";
      # rev = "5c74423720793ceee7e61dde957d698483ff1e63"; # Temporarily patching over a broken Broadcom module
      # Use ref = "nixos-unstable" when it is fixed
    };
    flake-utils.url = "github:numtide/flake-utils";
    stylix = {
      url = "github:nix-community/stylix/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-wsl.url = "github:nix-community/NixOS-WSL/main";
  };

  outputs =
    {
      nixpkgs,
      flake-utils,
      rust-overlay,
      nixos-wsl,
      ...
    }@inputs:
    let
      nixosSystem = "x86_64-linux"; # I only run NixOS on x86 machines
      baseOsConfig = { ... }: {
        nixpkgs.config = {
          allowBroken = false;
          allowUnfree = true;
          allowSupportedSystem = true;
        };
        nixpkgs.overlays = [ (import rust-overlay) ];
      };

      allSystems = flake-utils.lib.eachDefaultSystem (
        system:
        let
          probeRsRules = builtins.readFile ./udev/69-probe-rs.rules;

          desktopConfig = nixpkgs.lib.nixosSystem {
            inherit system;
            specialArgs = {
              inherit
                inputs
                probeRsRules
                ;
            };
            modules = [
              baseOsConfig
              ./hosts/default/configuration.nix
              # inputs.stylix.nixosModules.stylix
              # inputs.home-manager.nixosModules.default
              ({ modulesPath, ... }: {
                imports = [ (modulesPath + "/installer/cd-dvd/installation-cd-minimal.nix") ];
              })
            ];
          };

          laptopConfig = nixpkgs.lib.nixosSystem {
            inherit system;
            specialArgs = {
              inherit
                inputs
                probeRsRules
                ;
            };
            modules = [
              baseOsConfig
              ./hosts/laptop/configuration.nix
              inputs.stylix.nixosModules.stylix
              inputs.home-manager.nixosModules.default
            ];
          };

          wslConfig = nixpkgs.lib.nixosSystem {
            inherit system;
            specialArgs = {
              inherit
                inputs
                probeRsRules
                nixos-wsl
                ;
            };
            modules = [
              baseOsConfig
              ./hosts/wsl/configuration.nix
              inputs.stylix.nixosModules.stylix
              inputs.home-manager.nixosModules.default
              ({ modulesPath, ... }: {
                imports = [ (modulesPath + "/installer/cd-dvd/installation-cd-minimal.nix") ];
              })
            ];
          };

          # Assume that the dev shell does not had CUDA support
          # devShellPackages = import ./packages.nix {
          #   inherit pkgs;
          #   hasCudaSupport = false;
          # };
        in
        {
          nixosConfigurations.default = desktopConfig;
          nixosConfigurations.laptop = laptopConfig;
          nixosConfigurations.wsl = wslConfig;
          # Shell-only environment
          # devShells.default =
          #   with pkgs;
          #   mkShell {
          #     buildInputs = devShellPackages.systemPackages ++ devShellPackages.userPackages ++ [ direnv ];
          #   };
        }
      );
    in
    # Spread the result all eachDefaultSystem to the end result
    allSystems
    // {
      nixosConfigurations.default = allSystems.nixosConfigurations."${nixosSystem}".default;
      nixosConfigurations.laptop = allSystems.nixosConfigurations."${nixosSystem}".laptop;
      nixosConfigurations.wsl = allSystems.nixosConfigurations."${nixosSystem}".wsl;
    };
}
