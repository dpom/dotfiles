{ config, lib, pkgs, ... }:
{
  options = {
    dpom-mission-center.enable = lib.mkEnableOption "Mission Center și permisiunile de sistem asociate";
  };

  config = lib.mkIf config.dpom-mission-center.enable {
    environment.systemPackages = with pkgs; [
      mission-center
      lm_sensors
    ];

    # Permisiuni pentru consumul CPU (AMD/Intel RAPL) fără root
    services.udev.extraRules = ''
      SUBSYSTEM=="powercap", ACTION=="add", RUN+="${pkgs.coreutils}/bin/chmod -R a+r /sys/class/powercap"
    '';

    # Module kernel pentru traficul de rețea per proces
    boot.kernelModules = [
      "inet_diag"
      "tcp_diag"
      "udp_diag"
    ];
  };
}
