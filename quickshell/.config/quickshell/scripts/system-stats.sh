#!/usr/bin/env bash
# Gibt alle 2 s eine JSON-Zeile mit den Systemwerten aus.
# Was auf diesem Rechner nicht verfügbar ist, steht als null drin.

interval=2

# hwmonN und cardN können sich zwischen Neustarts ändern, deshalb über den Inhalt suchen.
find_hwmon() {
    local dir name
    for dir in /sys/class/hwmon/hwmon*; do
        name=
        read -r name 2>/dev/null <"$dir/name"
        if [[ $name == "$1" ]]; then
            echo "$dir"
            return
        fi
    done
}

# $1 ist der Sensorname, $2 die bevorzugte Beschriftung.
find_temp_file() {
    local hwmon label name
    hwmon=$(find_hwmon "$1")
    [[ -n $hwmon ]] || return

    for label in "$hwmon"/temp*_label; do
        name=
        read -r name 2>/dev/null <"$label"
        if [[ $name == "$2" ]]; then
            echo "${label%_label}_input"
            return
        fi
    done

    [[ -r $hwmon/temp1_input ]] && echo "$hwmon/temp1_input"
}

find_gpu_dir() {
    local file
    for file in /sys/class/drm/card*/device/gpu_busy_percent; do
        if [[ -r $file ]]; then
            echo "${file%/*}"
            return
        fi
    done
}

# Liest die erste Zeile einer Datei nach $value, bei Fehlern null.
read_value() {
    value=null
    if [[ -n $1 ]]; then
        read -r value 2>/dev/null <"$1" || value=null
    fi
}

# Wie read_value, rechnet aber Milligrad in Grad um.
read_temp() {
    read_value "$1"
    if [[ $value != null ]]; then
        value=$(((value + 500) / 1000))
    fi
}

read_cpu_times() {
    local user nice system idle iowait irq softirq steal
    read -r _ user nice system idle iowait irq softirq steal _ </proc/stat
    cpu_idle=$((idle + iowait))
    cpu_total=$((user + nice + system + idle + iowait + irq + softirq + steal))
}

# Mittelwert über alle Kerne.
read_cpu_mhz() {
    local file khz sum=0 count=0
    for file in "${cpu_freq_files[@]}"; do
        khz=
        read -r khz 2>/dev/null <"$file"
        [[ $khz =~ ^[0-9]+$ ]] || continue
        sum=$((sum + khz))
        count=$((count + 1))
    done

    cpu_mhz=null
    if ((count > 0)); then
        cpu_mhz=$((sum / count / 1000))
    fi
}

read_memory() {
    local key kb total available swap_size swap_free
    while read -r key kb _; do
        case $key in
            MemTotal:) total=$kb ;;
            MemAvailable:) available=$kb ;;
            SwapTotal:) swap_size=$kb ;;
            SwapFree:) swap_free=$kb; break ;;
        esac
    done </proc/meminfo

    ram=$(((100 * (total - available) + total / 2) / total))
    mem_used=$(((total - available) * 1024))
    mem_total=$((total * 1024))
    swap_used=$(((swap_size - swap_free) * 1024))
    swap_total=$((swap_size * 1024))
}

read_disk() {
    local size used free capacity
    { read -r _; read -r _ size used free capacity _; } < <(df -P -B1 / 2>/dev/null)
    disk=${capacity%\%}
    disk=${disk:-null}
    disk_used=${used:-null}
    disk_free=${free:-null}
    disk_total=${size:-null}
}

read_uptime() {
    local seconds
    read -r seconds _ </proc/uptime
    uptime=${seconds%.*}
}

cpu_temp_file=$(find_temp_file k10temp Tctl)
gpu_temp_file=$(find_temp_file amdgpu edge)
nvme_temp_file=$(find_temp_file nvme Composite)
gpu_dir=$(find_gpu_dir)
cpu_freq_files=(/sys/devices/system/cpu/cpu[0-9]*/cpufreq/scaling_cur_freq)

# Kurzer erster Abstand, damit der erste Wert nicht erst nach einem vollen Intervall kommt.
read_cpu_times
previous_idle=$cpu_idle
previous_total=$cpu_total
sleep 0.25

while :; do
    read_cpu_times
    delta_total=$((cpu_total - previous_total))
    delta_idle=$((cpu_idle - previous_idle))
    previous_idle=$cpu_idle
    previous_total=$cpu_total

    cpu=null
    if ((delta_total > 0)); then
        cpu=$(((100 * (delta_total - delta_idle) + delta_total / 2) / delta_total))
    fi

    read_cpu_mhz
    read_memory
    read_disk
    read_uptime

    read_value "$gpu_dir/gpu_busy_percent"
    gpu=$value
    read_value "$gpu_dir/mem_info_vram_used"
    vram_used=$value
    read_value "$gpu_dir/mem_info_vram_total"
    vram_total=$value

    read_temp "$cpu_temp_file"
    temp=$value
    read_temp "$gpu_temp_file"
    gpu_temp=$value
    read_temp "$nvme_temp_file"
    nvme_temp=$value

    printf '{"cpu":%s,"gpu":%s,"ram":%s,"disk":%s,"temp":%s,' "$cpu" "$gpu" "$ram" "$disk" "$temp"
    printf '"cpuMhz":%s,"gpuTemp":%s,"nvmeTemp":%s,' "$cpu_mhz" "$gpu_temp" "$nvme_temp"
    printf '"vramUsed":%s,"vramTotal":%s,' "$vram_used" "$vram_total"
    printf '"memUsed":%s,"memTotal":%s,"swapUsed":%s,"swapTotal":%s,' "$mem_used" "$mem_total" "$swap_used" "$swap_total"
    printf '"diskUsed":%s,"diskFree":%s,"diskTotal":%s,"uptime":%s}\n' "$disk_used" "$disk_free" "$disk_total" "$uptime"

    sleep "$interval"
done
