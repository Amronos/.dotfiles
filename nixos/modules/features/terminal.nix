{ ... }:
{
  flake.nixosModules.terminal =
    { pkgs, ... }:
    {
      environment.variables = {
        TERMINAL = "ghostty";
      };

      environment.systemPackages = with pkgs; [
        ghostty
      ];

      programs.bash = {
        enable = true;
        shellAliases = {
          cb = "colcon build --symlink-install --cmake-args -DCMAKE_EXPORT_COMPILE_COMMANDS=ON --cmake-args --no-warn-unused-cli";
          cbs = "export MAKEFLAGS='-j 1' && colcon build --parallel-workers=1 --executor sequential --symlink-install --cmake-args -DCMAKE_EXPORT_COMPILE_COMMANDS=ON";
          os-rebuild = "sudo nixos-rebuild switch --flake ~/.dotfiles/nixos --print-build-logs";
          # Avoid RViz's scaled render-surface bug, ros2/rviz#1870.
          ros2 = "env QT_QPA_PLATFORM=xcb QT_ENABLE_HIGHDPI_SCALING=0 QT_SCALE_FACTOR=1 QT_SCREEN_SCALE_FACTORS=1 ros2";
          ros-nix-gen = "ros2nix $(find -name package.xml) --nix-ros-overlay github:lopsided98/nix-ros-overlay/master";
          vim = "nvim";
        };
      };
    };
}
