{ ... }:
{
  flake.nixosModules.asusConfiguration =
    {
      self,
      lib,
      pkgs,
      ...
    }:
    {
      imports = [
        self.nixosModules.asusHardware
        self.nixosModules.nixThings
        self.nixosModules.editorsMinimal
        self.nixosModules.fonts
        self.nixosModules.gitMinimal
        self.nixosModules.languages
        self.nixosModules.tailscale
        self.nixosModules.utilities
        self.nixosModules.virtualisation
      ];

      networking.hostName = "asus";
      networking.networkmanager.enable = true;
      time.timeZone = "Asia/Kolkata";

      # Tailscale SSH replaces sshd; the laptop keyboard is the fallback if Tailscale breaks.
      services.openssh.enable = lib.mkForce false;
      networking.firewall.trustedInterfaces = [ "tailscale0" ];

      hardware.graphics.enable = true;
      services.jellyfin = {
        enable = true;
        hardwareAcceleration = {
          enable = true;
          type = "vaapi";
          device = "/dev/dri/renderD128";
        };
        forceEncodingConfig = true;
        transcoding = {
          enableHardwareEncoding = true;
          hardwareDecodingCodecs = {
            h264 = true;
            hevc = true;
            hevc10bit = true;
          };
        };
      };
      users.users.jellyfin.extraGroups = [ "render" ];

      virtualisation.oci-containers = {
        backend = "docker";
        containers.feishin = {
          image = "ghcr.io/jeffvli/feishin:1.17.0";
          # Keep port 9180 behind the host firewall instead of publishing it through Docker.
          extraOptions = [ "--network=host" ];
          environment = {
            SERVER_NAME = "asus";
            SERVER_TYPE = "jellyfin";
            SERVER_URL = "http://asus:8096";
            SERVER_LOCK = "true";
            ANALYTICS_DISABLED = "true";
          };
        };
      };

      systemd.tmpfiles.rules = map (path: "d /srv/media${path} 2750 amronos jellyfin -") [
        ""
        "/movies"
        "/shows"
        "/music"
        "/personal-videos"
        "/audiobooks"
        "/podcasts"
      ];

      services.tailscale = {
        useRoutingFeatures = "server";
        extraSetFlags = [ "--advertise-exit-node" ];
      };

      services.logind.settings.Login = {
        HandleLidSwitch = "ignore";
        HandleLidSwitchExternalPower = "ignore";
        HandleLidSwitchDocked = "ignore";
      };

      users.users.amronos = {
        isNormalUser = true;
        extraGroups = [
          "docker"
          "networkmanager"
          "wheel"
        ];
      };
      security.sudo.wheelNeedsPassword = false;
      nix.settings.trusted-users = [
        "root"
        "amronos"
      ];

      environment.systemPackages = with pkgs; [
        ghostty.terminfo
        (writeShellApplication {
          name = "yt";
          runtimeInputs = [ yt-dlp ];
          text = builtins.readFile ./yt.sh;
        })
      ];

      programs.bash = {
        enable = true;
        shellAliases = {
          os-rebuild = "sudo nixos-rebuild switch --flake ~/.dotfiles/nixos#asus --print-build-logs";
          vim = "nvim";
        };
      };

      # See https://wiki.nixos.org/wiki/FAQ/When_do_I_update_stateVersion before changing this value.
      system.stateVersion = "25.05"; # Did you read the comment?
    };
}
