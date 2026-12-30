notify() {
    notify-send --app-name=Screenshot "$@" || true
}

# Remember focus before dmenu grabs the keyboard.
window=$(xdotool getactivewindow 2>/dev/null) || window=
choice=$(printf '%s\n' Full Select Focused | dmenu -p "Screenshot:" "$@") || exit 0

case "$choice" in
    Full) capture=() ;;
    Select) capture=(-s) ;;
    Focused)
        if [[ -z "$window" ]]; then
            notify "Screenshot failed" "No focused window"
            exit 1
        fi
        capture=(-i "$window")
        ;;
    *) exit 0 ;;
esac

pictures=$(xdg-user-dir PICTURES) || pictures=
if [[ -z "$pictures" || "$pictures" == "$HOME" ]]; then
    pictures="$HOME/Pictures"
fi
directory="$pictures/Screenshots"
mkdir -p -- "$directory"
tmp=$(mktemp --suffix=.png "$directory/.screenshot-$(date '+%Y-%m-%d_%H-%M-%S')-XXXXXX")
trap 'rm -f -- "$tmp"' EXIT

if ! maim "${capture[@]}" > "$tmp" || [[ ! -s "$tmp" ]]; then
    [[ "$choice" == Select ]] && exit 0
    notify "Screenshot failed" "Could not capture $choice"
    exit 1
fi

name=${tmp##*/}
file="$directory/${name#.}"
mv -- "$tmp" "$file"

if xclip -selection clipboard -t image/png -i "$file" >/dev/null; then
    notify "Screenshot saved and copied" "$file"
else
    notify "Screenshot saved; clipboard copy failed" "$file"
fi
