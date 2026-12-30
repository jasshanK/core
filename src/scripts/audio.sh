#!/bin/sh

outputs() {
    # Read only Audio > Sinks. The star marks the default output.
    LC_ALL=C wpctl status --nick 2>/dev/null | awk -v mode="$1" '
        /^Audio$/ { audio = 1; next }
        audio && /─ Sinks:$/ { sinks = 1; next }
        sinks && /─ [^:]+:$/ { exit }
        sinks && match($0, /^ │[ *]+[0-9]+\. +/) {
            prefix = substr($0, 1, RLENGTH)
            id = prefix
            gsub(/[^0-9]/, "", id)
            $0 = substr($0, RLENGTH + 1)
            muted = / \[vol: [^]]+ MUTED\][[:space:]]*$/
            sub(/[[:space:]]+\[vol: [^]]*\][[:space:]]*$/, "")
            gsub(/[[:space:]]+/, " ")
            sub(/^ /, "")
            sub(/ $/, "")
            if ($0 == "") $0 = "Audio output"
            ids[++n] = id
            names[id] = $0
            count[$0]++
            if (prefix ~ /\*/) {
                current = id
                icon = muted ? "󰖁" : "󰕾"
            }
        }
        END {
            if (mode == "status") {
                name = names[current]
                gsub(/\^/, "", name) # status2d uses carets as control codes
                print current ? icon " " name : "No audio output"
            } else {
                for (i = 1; i <= n; i++) {
                    id = ids[i]
                    name = names[id]
                    if (count[name] > 1) name = name " (" id ")"
                    if (id == current) name = name " [current]"
                    print id "\t" name
                }
            }
        }'
}

case ${1:-} in
    status) outputs status ;;
    pick)
        shift
        rows=$(outputs pick)
        [ -n "$rows" ] || exit 0
        choice=$(printf '%s\n' "$rows" | cut -f2 | dmenu -i -l 8 -p "Audio output:" "$@") || exit 0
        id=$(printf '%s\n' "$rows" | AUDIO_CHOICE="$choice" awk -F '\t' '
            $2 == ENVIRON["AUDIO_CHOICE"] { id = $1; matches++ }
            END { if (matches == 1) print id }')
        [ -n "$id" ] || exit 0
        exec wpctl set-default "$id"
        ;;
esac
