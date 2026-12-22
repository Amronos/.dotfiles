{ ... }:
{
  flake.nixosModules.hotspot =
    { pkgs, ... }:
    let
      station = "wlp0s20f3";
      ap = "ap0";
      iw = "${pkgs.iw}/bin/iw";
    in
    {
      environment.systemPackages = [
        (pkgs.writeShellApplication {
          name = "hotspot";
          runtimeInputs = with pkgs; [
            iw
            networkmanager
          ];
          text = ''
            station=${station}
            ap=${ap}
          ''
          + builtins.readFile ./hotspot.sh;
        })
      ];

      # Without this, an exit node routes replies to hotspot clients into the tunnel.
      services.tailscale.extraSetFlags = [ "--exit-node-allow-lan-access" ];

      # DHCP and DNS from NetworkManager's shared mode for hotspot clients.
      networking.firewall.interfaces.${ap} = {
        allowedUDPPorts = [
          53
          67
        ];
        allowedTCPPorts = [ 53 ];
      };

      security.sudo.extraRules = [
        {
          users = [ "amronos" ];
          commands =
            map
              (command: {
                inherit command;
                options = [ "NOPASSWD" ];
              })
              [
                "${iw} ^dev ${station} interface add ${ap} type __ap addr ([0-9a-f]{2}:){5}[0-9a-f]{2}$"
                "${iw} dev ${ap} del"
              ];
        }
      ];
    };
}
