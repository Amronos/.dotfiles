{
  inputs,
  ...
}:
{
  flake.nixosModules.editorsMinimal =
    {
      self,
      lib,
      pkgs,
      ...
    }:
    {
      imports = [
        self.nixosModules.agentInstructions
        self.nixosModules.agentSkills
      ];

      environment.sessionVariables.SPROCKET_WAKATIME_CLI =
        lib.getExe
          self.packages.${pkgs.stdenv.hostPlatform.system}.wakatime-cli;

      environment.systemPackages = with self.packages.${pkgs.stdenv.hostPlatform.system}; [
        myNeovim
        wakatime-cli
      ];
    };

  perSystem =
    { pkgs, ... }:
    {
      packages.wakatime-cli = pkgs.wakatime-cli.overrideAttrs {
        version = "2.28.4-sprocket-aaf6850";
        # Sprocket's AI activity parser is not released upstream yet.
        # https://github.com/wakatime/wakatime-cli/pull/1681
        src = pkgs.fetchFromGitHub {
          owner = "Amronos";
          repo = "wakatime-cli";
          rev = "aaf685089d548701b7b8a536cec3a324e75e80c4";
          hash = "sha256-mxKt39Lgi6tKO3htroFoBrtsbkzTiBCEywuuYJBnzAc=";
        };
        vendorHash = "sha256-ElSlITp0zD77nn2afNeAn/Dn17je+hyKD+mCLevBZGE=";
      };

      packages.myNeovim = inputs.wrapper-modules.wrappers.neovim.wrap {
        inherit pkgs;
        settings.config_directory = ../../../nvim;
        runtimePkgs = [
          pkgs.luajitPackages.tree-sitter-cli
        ];
      };
    };
}
