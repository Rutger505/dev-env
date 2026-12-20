#!/bin/bash
set -e

# The headless agent VM has no Omarchy
[[ -d /usr/share/omarchy ]] || exit 0

# Home DNS goes through AdGuard Home on the LAN, everywhere else the network's own DNS stays.
# Applied per activation (device modify), so leaving home falls back to the profile's DHCP DNS.
sudo tee /etc/NetworkManager/dispatcher.d/50-home-dns >/dev/null <<'EOF'
#!/bin/bash
interface=$1
action=$2
adguard=(192.168.178.205 192.168.178.206)

[[ $action == up || $action == dhcp4-change ]] || exit 0
[[ $(nmcli -g IP4.DNS device show "$interface") == "${adguard[0]} | ${adguard[1]}" ]] && exit 0

at_home() {
  local server
  for server in "${adguard[@]}"; do
    # Tailscale routes the home LAN as well, so AdGuard being reachable isn't enough away from home
    [[ $(ip -o route get "$server") == *" dev $interface "* ]] || continue
    # Only AdGuard's rewrite answers with this LAN address, not some host at the same IP on another 192.168.178.0/24
    [[ $(dig +short +time=1 +tries=1 "@$server" homelab.rutgerpronk.com A) == 192.168.178.207 ]] && return 0
  done
  return 1
}

if at_home; then
  nmcli device modify "$interface" ipv4.dns "${adguard[*]}" ipv4.ignore-auto-dns yes ipv6.ignore-auto-dns yes
fi
EOF
sudo chmod 755 /etc/NetworkManager/dispatcher.d/50-home-dns
