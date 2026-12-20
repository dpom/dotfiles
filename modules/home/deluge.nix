{ pkgs, ... }:

let
  vpnInterface = "proton0"; # Înlocuiește cu numele găsit la pasul 1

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
      LAST_IP=""

      # Asteapta ca deluged sa deschida socket-ul local
      sleep 5

      # Dezactiveaza portul aleatoriu
      deluge-console -c "$HOME/.config/deluge" "config -s random_port False" || true

      while true; do
        # Extrage automat adresa IPv4 a interfetei VPN (fara masca /32)
        vpn_ip=$(ip -4 -o addr show dev "$VPN_IFACE" 2>/dev/null | awk '{print $4}' | cut -d/ -f1 | head -n1 || true)

        if [[ -n "''${vpn_ip:-}" ]]; then
          # Actualizeaza interfetele doar daca IP-ul VPN s-a schimbat
          if [[ "$vpn_ip" != "$LAST_IP" ]]; then
            echo "$(date '+%H:%M:%S') - IP VPN detectat: $vpn_ip. Actualizez listen/outgoing interface..."
            deluge-console -c "$HOME/.config/deluge" "config -s listen_interface $vpn_ip"
            deluge-console -c "$HOME/.config/deluge" "config -s outgoing_interface $vpn_ip"
            LAST_IP="$vpn_ip"
          fi

          # Cere reinnoirea portului UDP si TCP prin NAT-PMP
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
        Description = "Actualizare automata IP si port Proton VPN in Deluge";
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
