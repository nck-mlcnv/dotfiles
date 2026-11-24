#!/usr/bin/env bash
# Meldet als JSON-Zeilen, wenn unter /run/media etwas ein- oder ausgehängt wird. Dort hängt
# udisks ein, also auch udiskie.

exec 3< <(stdbuf -oL findmnt --poll=mount,umount -r -n -b -o ACTION,TARGET,SOURCE,SIZE)
poller=$!

# findmnt schreibt nur bei Änderungen und würde ein beendetes Skript sonst lange überleben.
trap 'kill "$poller" 2>/dev/null' EXIT
trap 'exit 0' TERM INT

while read -r action target source size <&3; do
    printf -v target '%b' "$target"
    [[ $target == /run/media/* ]] || continue

    # Wurde der Stick einfach abgezogen, räumt udisks nur noch auf. Das Gerät ist dann weg.
    [[ $action == umount && ! -b $source ]] && continue

    name=${target##*/}
    name=${name//\\/\\\\}
    name=${name//\"/\\\"}
    printf '{"action":"%s","name":"%s","size":%s}\n' "$action" "$name" "${size:-null}"
done
