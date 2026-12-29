{
  description = "NixOS system configuration flake";

  inputs = {
    nixos-hardware.url = github:NixOS/nixos-hardware;

    nixgl = {
      url = github:nix-community/nixGL;
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # unstable srcs
    nixpkgs.url = github:nixos/nixpkgs/nixos-unstable;
    home-manager= {
      url = github:nix-community/home-manager;
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix = {
      url = github:nix-community/stylix;
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # agentic coding tools (orca ADE, etc.) - don't follow nixpkgs so numtide's binary cache hits
    llm-agents.url = github:numtide/llm-agents.nix;

  };

  outputs = { self, nixpkgs, home-manager, llm-agents, ... } @ inputs:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;

        config = {
          allowUnfree = true; # spotify, claude code :/
          nvidia.acceptLicense = true;
        };
        overlays = [
          (final: prev: {
            # nixpkgs' `orca` is the GNOME screen reader, so expose this as orca-ide
            orca-ide = llm-agents.packages.${system}.orca;
            inherit (llm-agents.packages.${system}) claude-code codex;
          })
          # nixpkgs recently enabled pythonMetadataCheckHook for python apps; these fail it
          # because their pname differs from the PyPI name (cmakelang, ranger-fm) and are
          # broken on Hydra too. Remove once the fixes reach nixos-unstable.
          (final: prev:
            let skipMetadataCheck = pkg: pkg.overrideAttrs { dontCheckPythonMetadata = true; };
            in {
              cmake-format = skipMetadataCheck prev.cmake-format;
              ranger = skipMetadataCheck prev.ranger;
            })
        ];
      };
    in {
      nixosConfigurations = {
        trnstr = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit system inputs;
            username = "cakemix";
            machine_name = "trnstr";
          };
          modules = [
            inputs.stylix.nixosModules.stylix
            ./machines/trnstr.nix
          ];
        };
        charcoal = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit system inputs;
            username = "miner";
            machine_name = "charcoal";
          };
          modules = [
            inputs.stylix.nixosModules.stylix
            ./machines/charcoal.nix
          ];
        };
        peptide = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit system inputs;
            username = "cakemix";
            machine_name = "peptide";
          };
          modules = [
            inputs.stylix.nixosModules.stylix
            ./machines/peptide.nix
          ];
        };
      };

      homeConfigurations."cakemix"= home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = {
          username = "cakemix";
        };
        modules = [
          inputs.stylix.homeModules.stylix
          ./home-manager/desktop_envs/sway
          ./home-manager/users/cakemix/syncthing.nix
          ./home-manager/users/cakemix/gui_common.nix
          ./home-manager/users/cakemix/cli_common.nix
          ./home-manager/users/cakemix/gui_nonwork.nix
          ./home-manager/users/cakemix/wayland_apps.nix
          ./style
        ];
      };
      homeConfigurations."miner"= home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = {
          username = "miner";
        };
        modules = [
          inputs.stylix.homeModules.stylix
          ./home-manager/desktop_envs/sway
          ./home-manager/users/cakemix/cli_common.nix
          ./home-manager/users/cakemix/gui_common.nix
          ./home-manager/users/cakemix/gui_nonwork.nix
          ./home-manager/users/cakemix/wayland_apps.nix
          ./style
        ];
      };

    };
}
