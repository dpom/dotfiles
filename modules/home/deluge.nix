{ pkgs, ... }:

let
  protonDelugePort = pkgs.writeShellApplication {
    name = "proton-deluge-port";
    runtimeInputs = with pkgs; [
      libnatpmp
      deluge
      gawk
      coreutils
    ];
    text = ''
      GATEWAY="10.2.0.1"
      LAST_PORT=""

      while true; do
        # Cere portul UDP si TCP prin NAT-PMP (reînnoire la 60s)
        natpmpc -a 1 0 udp 60 -g "$GATEWAY" >/dev/null 2>&1 || true
        tcp_out=$(natpmpc -a 1 0 tcp 60 -g "$GATEWAY" 2>/dev/null || true)

        port=$(echo "$tcp_out" | awk '/Mapped public port/ {print $4}')

        if [[ -n "''${port:-}" && "$port" != "$LAST_PORT" ]]; then
          echo "$(date '+%H:%M:%S') - Port nou detectat: $port. Actualizez Deluge..."
          deluge-console "config -s listen_ports ($port, $port)"
          LAST_PORT="$port"
        fi

        sleep 45
      done
    '';
  };
in
{
  systemd.user.services.proton-deluge-port = {
    Unit = {
      Description = "Actualizare automata port Proton VPN in Deluge";
      After = [ "network-online.target" ];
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
}
