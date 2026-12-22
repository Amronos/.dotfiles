{ ... }:
{
  flake.nixosModules.hotspot =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        (pkgs.writeShellApplication {
          name = "hotspot";
          runtimeInputs = with pkgs; [
            iw
            networkmanager
          ];
          text = builtins.readFile ./hotspot.sh;
        })
      ];

      # Without this, an exit node routes replies to hotspot clients into the tunnel.
      services.tailscale.extraSetFlags = [ "--exit-node-allow-lan-access" ];

      # DHCP and DNS from NetworkManager's shared mode for hotspot clients.
      networking.firewall.interfaces.ap0 = {
        allowedUDPPorts = [
          53
          67
        ];
        allowedTCPPorts = [ 53 ];
      };
    };
}
