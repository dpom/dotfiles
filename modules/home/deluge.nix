{ pkgs, ... }:

let
  vpnInterface = "proton0";

  protonDelugePort = pkgs.writeShellApplication {
    name = "proton-deluge-port";
    runtimeInputs = with pkgs; [
      libnatpmp
      deluge
      gawk
      coreutils
      iproute2
    ];
    text = ''
      GATEWAY="10.2.0.1"
      VPN_IFACE="${vpnInterface}"
      LAST_PORT=""

      # Asteapta ca deluged sa deschida socket-ul local
      sleep 5

      # Setari sigure de baza (fara blocaj pe outgoing_interface / listen_interface)
      deluge-console -c "$HOME/.config/deluge" "config -s random_port False" || true
      deluge-console -c "$HOME/.config/deluge" "config -s random_outgoing_ports True" || true
      deluge-console -c "$HOME/.config/deluge" "config -s listen_interface \"\"" || true
      deluge-console -c "$HOME/.config/deluge" "config -s outgoing_interface \"\"" || true
      deluge-console -c "$HOME/.config/deluge" "config -s enc_in_policy 1" || true
      deluge-console -c "$HOME/.config/deluge" "config -s enc_out_policy 1" || true
      deluge-console -c "$HOME/.config/deluge" "config -s enc_level 2" || true

      while true; do
        # Verifica daca interfata VPN este activa inainte de a cere portul
        if ip link show "$VPN_IFACE" >/dev/null 2>&1; then
          # Cere reinnoirea portului UDP si TCP prin NAT-PMP (lifetime 60s)
          natpmpc -a 1 0 udp 60 -g "$GATEWAY" >/dev/null 2>&1 || true
          tcp_out=$(natpmpc -a 1 0 tcp 60 -g "$GATEWAY" 2>/dev/null || true)

          port=$(echo "$tcp_out" | awk '/Mapped public port/ {print $4}')

          if [[ -n "''${port:-}" && "$port" != "$LAST_PORT" ]]; then
            echo "$(date '+%H:%M:%S') - Port nou detectat: $port. Actualizez Deluge..."
            deluge-console -c "$HOME/.config/deluge" "config -s listen_ports ($port, $port)"
            LAST_PORT="$port"
          fi
        fi

        sleep 45
      done
    '';
  };
in
{
  systemd.user.services = {
    deluged = {
      Unit = {
        Description = "Deluge BitTorrent Daemon";
        After = [ "network-online.target" ];
      };
      Service = {
        ExecStart = "${pkgs.deluge}/bin/deluged -d";
        Restart = "on-failure";
        RestartSec = 5;
      };
      Install = {
        WantedBy = [ "default.target" ];
      };
    };

    proton-deluge-port = {
      Unit = {
        Description = "Actualizare automata port Proton VPN in Deluge";
        After = [ "network-online.target" "deluged.service" ];
        Requires = [ "deluged.service" ];
      };
      Service = {
        ExecStart = "${protonDelugePort}/bin/proton-deluge-port";
        Restart = "always";
        RestartSec = 10;
      };
      Install = {
        WantedBy = [ "default.target" ];
      };
    };
  };
}
