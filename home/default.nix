{
  self,
  inputs,
  lib,
}:

let
  inherit (lib.homeManager) mkHomeConfiguration loadUserConfig resolveHomeImports;
  inherit (lib.commons.system) systems;

  mkUserHomeConfiguration =
    {
      host,
      system ? "x86_64-linux",
      username ? "user",
      nixpkgsInput ? inputs.nixpkgs,
      homeManagerInput ? inputs.home-manager,
    }:

    let
      users = import ../hosts/${host}/users { inherit self; };
      userConfig = users.${username} // {
        inherit username;
        homeDirectory = "/home/${username}";
      };
    in

    mkHomeConfiguration {
      inherit system userConfig homeManagerInput;

      pkgs = import nixpkgsInput {
        inherit system;
        config.allowUnfreePredicate = lib.commons.unfree.predicate;
      };

      specialArgs = {
        inherit self inputs;
      };

      modules = [
        self.homeModules.users
        "${inputs.impermanence}/home-manager.nix"
        { home._nixosModuleImported = true; }
      ]
      ++ inputs.nixpkgs.lib.optional (userConfig ? homeModule) userConfig.homeModule
      ++ resolveHomeImports self (userConfig.imports or [ ]);
    };

  genericConfigurations = builtins.listToAttrs (
    map (system: {
      name = "generic-${system}";

      value = mkHomeConfiguration {
        inherit system;

        specialArgs = {
          inherit self;
        };

        modules = [
          ./generic.nix
        ];

        userConfig = loadUserConfig;
      };
    }) systems
  );
in
{
  victor-laptop = mkHomeConfiguration {
    system = "x86_64-linux";

    specialArgs = {
      inherit self;
    };

    modules = [
      ./user.nix
    ];
  };
  "user@k8" = mkUserHomeConfiguration {
    host = "k8";
  };

  # "user@g3" = mkUserHomeConfiguration {
  #   host = "g3";
  # };

  "user@g3" = mkUserHomeConfiguration {
    host = "g3";
    nixpkgsInput = inputs.nixpkgs-next;
    homeManagerInput = inputs.home-manager;
  };

}
// genericConfigurations
