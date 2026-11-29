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
    let
      wakatimeRev = "548a9b45c451f72a06302700b72c69709679930a";
    in
    {
      packages.wakatime-cli = pkgs.wakatime-cli.overrideAttrs {
        version = "2.28.4-sprocket-${builtins.substring 0 7 wakatimeRev}";
        # Sprocket's AI activity parser is not released upstream yet.
        # https://github.com/wakatime/wakatime-cli/pull/1681
        src = pkgs.fetchFromGitHub {
          owner = "Amronos";
          repo = "wakatime-cli";
          rev = wakatimeRev;
          hash = "sha256-ktblj8ttpKXGaJt0HKg/NoDEVGSnvkv16dhWlrAeGh0=";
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
