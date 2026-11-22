#!/bin/sh

interval=0
low_batt_value=20

# colors 
white=#abb2bf
red=#d47d85

delimiter() {
    printf "^c$white^ | ^d^"
}

sound() {
    mute="$(amixer get Master | tail -2 | grep -c "\[on\]" || "2")"

    case $mute in 
        "0") printf "^c$white^ 󰖁 ^d^" ;;
        "2") printf "^c$white^ 󰕾 ^d^" ;;
    esac
}

battery() {
    capacity=""
    status=""
	symbol=""
    batt_colour=$white
    icon=

    if [ -z "$(ls -A /sys/class/power_supply/)" ]; then
        icon=" "
        capacity=" "
        symbol=" "
    else
        capacity="$(cat /sys/class/power_supply/BAT*/capacity)"
        status="$(cat /sys/class/power_supply/BAT*/status)"

        case $status in
            "Not charging") symbol="-";;
            "Charging") symbol="+";;
            "Discharging") symbol="-";;
            "Full") symbol="";;
        esac

        if [ $((capacity)) -lt $low_batt_value ]; then 
            batt_colour=$red
            if [ $((interval % 2)) -eq 0 ]; then
                icon=" "
            fi
        fi
    fi

    printf "^c$batt_colour^ $icon ^d^ $capacity$symbol $(delimiter)"
}

network() {
    eth_icon="󰈀"
    wifi_up_icon="󰤨"
    wifi_down_icon="󰤭"
    vpn_icon="󰒘"
    active=""

    has_ipv4() {
        ip -4 -o addr show dev "$1" 2>/dev/null | grep -q "inet "
    }

    # Ethernet
    for iface in /sys/class/net/en* /sys/class/net/eth*; do
        [ -e "$iface" ] || continue
        read -r state < "$iface/operstate" 2>/dev/null || continue
        if [ "$state" = "up" ]; then
            name="${iface##*/}"
            entry="^c$white^ $eth_icon  ^d^^c$white^$name"
            active="${active:+$active }$entry"
        fi
    done

    # Wi-Fi
    for iface in /sys/class/net/wl*; do
        [ -e "$iface" ] || continue
        read -r state < "$iface/operstate" 2>/dev/null || continue
        if [ "$state" = "up" ]; then
            dev="${iface##*/}"
            ssid=""
            if command -v nmcli >/dev/null 2>&1; then
                ssid="$(nmcli -t -f name,device connection show --active 2>/dev/null |
                    awk -F: -v d="$dev" '$2 == d && $1 != "" { print $1; exit }')"
            fi
            [ -z "$ssid" ] && ssid="$dev"
            entry="^c$white^ $wifi_up_icon  ^d^^c$white^$ssid"
            active="${active:+$active }$entry"
        fi
    done

    # Nebula (e.g., nebula.network)
    for iface in /sys/class/net/nebula*; do
        [ -e "$iface" ] || continue
        name="${iface##*/}"
        if has_ipv4 "$name"; then
            label="${name%%.*}"
            entry="^c$white^ $vpn_icon  ^d^^c$white^$label"
            active="${active:+$active }$entry"
        fi
    done

    # Tailscale (e.g., tailscale0)
    for iface in /sys/class/net/tailscale*; do
        [ -e "$iface" ] || continue
        name="${iface##*/}"
        if has_ipv4 "$name"; then
            entry="^c$white^ $vpn_icon  ^d^^c$white^tailscale"
            active="${active:+$active }$entry"
        fi
    done

    if [ -n "$active" ]; then
        printf "%s " "$active"
    else
        printf "^c$white^ $wifi_down_icon  ^d^"
    fi
}

clock() {
	printf "^c$white^ $(date '+%d/%m')  "
	printf "^c$white^ $(date '+%H:%M')  "
}

while true; do
	interval=$((interval + 1))

    sleep 1 && xsetroot -name "$(battery) $(sound) $(delimiter) $(network) $(delimiter) $(clock)"
done
