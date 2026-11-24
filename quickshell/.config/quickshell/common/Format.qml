pragma Singleton

import QtQuick
import Quickshell

// Zahlen für die Anzeige: Basis 1024, deutsches Komma, passend zu `free -h` und `df -h`.
Singleton {
    function unitFor(reference: real): var {
        return reference >= 1024 ** 4 ? { divisor: 1024 ** 4, name: "TB" } : { divisor: 1024 ** 3, name: "GB" };
    }

    function amount(bytes: real, unit: var): string {
        const value = bytes / unit.divisor;
        const rounded = value >= 100 ? Math.round(value) : Math.round(value * 10) / 10;
        return String(rounded).replace(".", ",");
    }

    function size(bytes: var): string {
        if (bytes === null)
            return "n/a";

        const unit = unitFor(bytes);
        return `${amount(bytes, unit)} ${unit.name}`;
    }

    // Für einzelne Prozesse, die oft unter einem GB liegen.
    function compactSize(bytes: real): string {
        return bytes >= 1024 ** 3 ? size(bytes) : `${Math.round(bytes / 1024 ** 2)} MB`;
    }

    function usage(used: var, total: var): string {
        if (used === null || total === null)
            return "n/a";

        const unit = unitFor(total);
        return `${amount(used, unit)} / ${amount(total, unit)} ${unit.name}`;
    }

    // Wie usage, aber kürzer: die Gesamtmenge als ganze Zahl ("9,3 / 16 GB").
    function shortUsage(used: var, total: var): string {
        if (used === null || total === null)
            return "n/a";

        const unit = unitFor(total);
        return `${amount(used, unit)} / ${Math.round(total / unit.divisor)} ${unit.name}`;
    }

    function celsius(value: var): string {
        return value === null ? "n/a" : `${value} °C`;
    }

    function gigahertz(mhz: var): string {
        return mhz === null ? "n/a" : `${(mhz / 1000).toFixed(1).replace(".", ",")} GHz`;
    }
}
