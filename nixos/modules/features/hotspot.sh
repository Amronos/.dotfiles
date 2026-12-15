# The card allows one AP next to the station only on the station's channel,
# so the hotspot runs on a second interface that follows the current channel.

station=wlp0s20f3
ap=ap0
profile=Hotspot

start() {
  local freq band channel mac
  freq=$(iw dev "$station" link | awk '/freq:/ { print int($2) }')
  if [[ -z $freq ]]; then
    echo "$station is not connected to Wi-Fi" >&2
    exit 1
  fi
  if ((freq < 3000)); then
    band="bg"
    channel=$(((freq - 2407) / 5))
  else
    band=a
    channel=$(((freq - 5000) / 5))
  fi

  if ! iw dev "$ap" info &>/dev/null; then
    mac=$(<"/sys/class/net/$station/address")
    mac=$(printf '%02x' $((0x${mac:0:2} | 0x02)))${mac:2}
    sudo "$(command -v iw)" dev "$station" interface add "$ap" type __ap addr "$mac"
  fi
  for _ in {1..50}; do
    nmcli -t -f DEVICE device | grep -qx "$ap" && break
    sleep 0.1
  done

  if nmcli -t -f NAME connection show | grep -qx "$profile"; then
    nmcli connection modify "$profile" connection.interface-name "$ap" \
      802-11-wireless.band "$band" 802-11-wireless.channel "$channel"
    nmcli connection up "$profile" ifname "$ap"
  else
    nmcli device wifi hotspot ifname "$ap" con-name "$profile" band "$band" channel "$channel"
  fi
  nmcli device wifi show-password ifname "$ap"
}

stop() {
  nmcli connection down "$profile" 2>/dev/null || true
  if iw dev "$ap" info &>/dev/null; then
    sudo "$(command -v iw)" dev "$ap" del
  fi
}

case "${1:-}" in
on) start ;;
off) stop ;;
*)
  echo "usage: hotspot on|off" >&2
  exit 2
  ;;
esac
