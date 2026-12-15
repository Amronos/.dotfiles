# The card allows one AP next to the station only on the station's channel, and
# the kernel forbids starting an AP on 5 GHz, so the station moves to 2.4 GHz
# and the hotspot runs on a second interface on the station's channel.

station=wlp0s20f3
ap=ap0
profile=Hotspot

station_profile() {
  nmcli -g GENERAL.CONNECTION device show "$station"
}

start() {
  local upstream freq channel mac
  upstream=$(station_profile)
  if [[ -z $upstream ]]; then
    echo "$station is not connected to Wi-Fi" >&2
    exit 1
  fi
  if [[ $(nmcli -g 802-11-wireless.band connection show "$upstream") != bg ]]; then
    nmcli connection modify "$upstream" 802-11-wireless.band bg
    nmcli connection up "$upstream" ifname "$station"
  fi

  freq=$(iw dev "$station" link | awk '/freq:/ { print int($2) }')
  if [[ -z $freq ]] || ((freq > 2484)); then
    echo "$upstream has no 2.4 GHz access point in range" >&2
    exit 1
  fi
  channel=$(((freq - 2407) / 5))

  if ! iw dev "$ap" info &>/dev/null; then
    mac=$(<"/sys/class/net/$station/address")
    mac=$(printf '%02x' $((0x${mac:0:2} | 0x02)))${mac:2}
    sudo "$(command -v iw)" dev "$station" interface add "$ap" type __ap addr "$mac"
  fi
  for _ in {1..100}; do
    [[ $(nmcli -g GENERAL.STATE device show "$ap" 2>/dev/null) == *disconnected* ]] && break
    sleep 0.2
  done

  if nmcli -t -f NAME connection show | grep -qx "$profile"; then
    nmcli connection modify "$profile" connection.interface-name "$ap" \
      802-11-wireless.band bg 802-11-wireless.channel "$channel"
    nmcli connection up "$profile" ifname "$ap"
  else
    nmcli device wifi hotspot ifname "$ap" con-name "$profile" band bg channel "$channel"
  fi
  nmcli device wifi show-password ifname "$ap"
}

stop() {
  local upstream
  nmcli connection down "$profile" 2>/dev/null || true
  if iw dev "$ap" info &>/dev/null; then
    sudo "$(command -v iw)" dev "$ap" del
  fi
  upstream=$(station_profile)
  if [[ -n $upstream ]]; then
    nmcli connection modify "$upstream" 802-11-wireless.band ""
    nmcli connection up "$upstream" ifname "$station"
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
