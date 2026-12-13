{
  description = "Getchoo's Flake for system configurations";

  nixConfig = {
    extra-substituters = [ "https://getchoo.cachix.org" ];
    extra-trusted-public-keys = [ "getchoo.cachix.org-1:ftdbAUJVNaFonM0obRGgR5+nUmdLMM+AOvDOSx0z5tE=" ];

    extra-experimental-features = [
      # lol
      "pipe-operator"
      "pipe-operators"
    ];
  };

  outputs =
    { self, nixpkgs, ... }@inputs:

    let
      inherit (nixpkgs) lib;

      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      forAllSystems = lib.genAttrs systems;
      applyToAttrs = fn: attrs: lib.const fn |> lib.flip lib.mapAttrs attrs;
      selectForSystem = system: applyToAttrs (v: v.${system} or v) |> applyToAttrs;

      inputsFor = forAllSystems (lib.flip selectForSystem inputs);
      nixpkgsFor = forAllSystems (system: inputsFor.${system}.nixpkgs.legacyPackages);

      systemInputsModule = { pkgs, ... }: {
        _module.args = {
          inputs' = inputsFor.${pkgs.stdenv.hostPlatform.system};
        };
      };

      nixosSystem =
        args:
        lib.nixosSystem (
          args
          // {
            modules = [ systemInputsModule ] ++ args.modules or [ ];
            specialArgs = {
              inherit inputs self;
            }
            // args.specialArgs or { };
          }
        );
    in

    {
      devShells = forAllSystems (
        system:

        let
          pkgs = nixpkgsFor.${system};
          inputs' = inputsFor.${system};
          self' = inputs'.self;
        in

        {
          default = pkgs.mkShellNoCC {
            packages = [
              # For CI
              pkgs.zizmor

              # Nix tools
              pkgs.nil
              pkgs.statix
              self'.formatter

              pkgs.just

              inputs'.agenix.packages.agenix
            ];
          };

        }
      );

      formatter = forAllSystems (system: nixpkgsFor.${system}.nixfmt);

      nixosConfigurations = applyToAttrs nixosSystem {
        glados = {
          modules = [ ./systems/glados ];
        };

        glados-wsl = {
          modules = [ ./systems/glados-wsl ];
        };

        atlas = {
          modules = [ ./systems/atlas ];
        };
      };

      nixosModules = {
        default = {
          imports = [
            ./modules/shared
            ./modules/nixos/custom
            ./modules/nixos/mixins
            ./modules/nixos/profiles
            ./modules/nixos/users
          ];
        };
      };
    };

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    catppuccin = {
      url = "github:catppuccin/nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
      };
    };

    comin = {
      url = "github:nlewo/comin";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        treefmt-nix.follows = "";
        flake-compat.follows = "";
      };
    };

    getchpkgs = {
      url = "github:getchoo/getchpkgs";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    getchvim = {
      url = "github:getchoo/getchvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    lanzaboote = {
      url = "github:nix-community/lanzaboote";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        pre-commit.follows = "";
      };
    };

    lix = {
      url = "https://git.lix.systems/lix-project/lix/archive/main.tar.gz";
      inputs = {
        nixpkgs.follows = "nixpkgs";

        nixpkgs-regression.follows = "";
        nix_2_18.follows = "";
        pre-commit-hooks.follows = "";
        nix2container.follows = "";
        flake-compat.follows = "";
        flakey-profile.follows = "";
      };
    };

    moyai-bot = {
      url = "github:getchoo/moyai-bot";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-compat.follows = "";
      };
    };

    nixpkgs-tracker-bot = {
      url = "github:getchoo/nixpkgs-tracker-bot";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        treefmt-nix.follows = "";
      };
    };
  };
}
