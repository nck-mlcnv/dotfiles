#!/usr/bin/env bash
# Gibt alle 2 s die drei Prozesse mit der höchsten CPU-Last als JSON-Zeile aus.
# ps rechnet %CPU über die ganze Laufzeit eines Prozesses. Hier zählt die Last seit der
# letzten Messung, bezogen auf alle Kerne wie der CPU-Wert in der Leiste und in btop.

interval=2
page_size=$(getconf PAGESIZE)

declare -A previous_ticks current_ticks

read_total_ticks() {
    local user nice system idle iowait irq softirq steal
    read -r _ user nice system idle iowait irq softirq steal _ </proc/stat
    total_ticks=$((user + nice + system + idle + iowait + irq + softirq + steal))
}

# Füllt current_ticks und $rows (Ticks seit der letzten Messung, RSS in Bytes, Name).
sample_processes() {
    local file pid line name ticks previous
    rows=
    current_ticks=()
    for file in /proc/[0-9]*/stat; do
        line=
        read -r line 2>/dev/null <"$file" || continue

        pid=${file#/proc/}
        pid=${pid%/stat}
        [[ $pid == "$$" ]] && continue

        # Der Name steht in Klammern und darf selbst Leerzeichen und Klammern enthalten.
        name=${line#*\(}
        name=${name%\)*}
        # shellcheck disable=SC2086
        set -- ${line##*\) }

        # Kernel-Threads haben keinen Speicher und gehören nicht in die Liste.
        ((${22} > 0)) || continue

        ticks=$((${12} + ${13}))
        current_ticks[$pid]=$ticks

        previous=${previous_ticks[$pid]-}
        [[ -n $previous ]] || continue
        ((ticks >= previous)) || continue

        name=${name//[[:cntrl:]]/ }
        rows+="$((ticks - previous))"$'\t'"$((${22} * page_size))"$'\t'"$name"$'\n'
    done

    previous_ticks=()
    for pid in "${!current_ticks[@]}"; do
        previous_ticks[$pid]=${current_ticks[$pid]}
    done
}

read_total_ticks
previous_total=$total_ticks
sample_processes

# Kurzer erster Abstand, damit die Liste beim Öffnen schnell gefüllt ist.
sleep 0.5

while :; do
    read_total_ticks
    delta_total=$((total_ticks - previous_total))
    ((delta_total > 0)) || delta_total=1
    previous_total=$total_ticks
    sample_processes

    json=
    while IFS=$'\t' read -r delta rss name; do
        name=${name//\\/\\\\}
        name=${name//\"/\\\"}
        json+="${json:+,}{\"name\":\"$name\",\"cpu\":$(((200 * delta + delta_total) / (2 * delta_total))),\"rss\":$rss}"
    done < <(printf '%s' "$rows" | sort -t $'\t' -k1,1nr -k2,2nr | head -n 3)
    printf '[%s]\n' "$json"

    sleep "$interval"
done
