#!/usr/bin/env bash
# NVIDIA 340xx / 390xx / 470xx Xorg and hybrid-GPU diagnostic harness
# Version: 1.0
# Run as the normal desktop user, NOT as root.
# Read-only diagnostics; does not install, remove, configure, or restart anything.

set -Eeuo pipefail
umask 077

readonly SCRIPT_VERSION="1.0"
readonly UPLOAD_BASE_URL="http://gshoots.lan:8765/xorg-diag-hybrid"
readonly BASE_DIR="${HOME}/NVIDIA-Xorg-test-results"
readonly STAMP="$(date '+%Y%m%d-%H%M%S')"
readonly KERNEL="$(uname -r 2>/dev/null || echo unknown)"
readonly RUN_DIR="${BASE_DIR}/${STAMP}_${KERNEL//[^a-zA-Z0-9._-]/_}_$$"

PRIV=""
TEST_LABEL=""

line() { printf '%s\n' '================================================================'; }
pause() { printf '\nPress ENTER to continue...'; read -r _ || true; }

as_root() {
    if [[ -n "$PRIV" ]]; then
        "$PRIV" "$@"
    else
        "$@"
    fi
}

collect_file() {
    local output="$1"
    shift
    {
        printf 'Command:'
        printf ' %q' "$@"
        printf '\n\n'
        "$@" 2>&1 || true
    } > "$output"
}

collect_diagnostics() {
    mkdir -p "$RUN_DIR"/{system,pci,display,xorg,modules,packages}
    chmod 700 "$RUN_DIR"

    cp -- "$0" "$RUN_DIR/script-used-v${SCRIPT_VERSION}.sh" 2>/dev/null || true

    {
        echo "NVIDIA Xorg / hybrid-GPU diagnostic report"
        echo "Script version: $SCRIPT_VERSION"
        echo "Collected: $(date --iso-8601=seconds 2>/dev/null || date)"
        echo "Test label: ${TEST_LABEL:-not supplied}"
        echo "Kernel: $KERNEL"
        echo "Hostname: $(hostname 2>/dev/null || echo unknown)"
        echo "User: $(id)"
        echo
        echo "=== OS ==="
        cat /etc/os-release 2>/dev/null || true
        echo
        echo "=== Boot ==="
        uptime 2>&1 || true
        printf 'Boot ID: '
        cat /proc/sys/kernel/random/boot_id 2>/dev/null || true
        echo
        echo "=== Session ==="
        printf 'XDG_SESSION_TYPE=%s\n' "${XDG_SESSION_TYPE:-unset}"
        printf 'DISPLAY=%s\n' "${DISPLAY:-unset}"
        printf 'WAYLAND_DISPLAY=%s\n' "${WAYLAND_DISPLAY:-unset}"
        printf 'XDG_CURRENT_DESKTOP=%s\n' "${XDG_CURRENT_DESKTOP:-unset}"
    } > "$RUN_DIR/system/identity.txt" 2>&1

    {
        echo "=== PCI display controllers ==="
        if command -v lspci >/dev/null 2>&1; then
            lspci -nnk 2>&1 | grep -Ei -A4 'VGA compatible controller|3D controller|Display controller' || true
            echo
            echo "=== Full VGA/3D PCI detail ==="
            while read -r bdf; do
                [[ -n "$bdf" ]] || continue
                lspci -nnk -s "$bdf" 2>&1 || true
                lspci -vv -s "$bdf" 2>&1 || true
            done < <(lspci -Dn | awk '$2 ~ /^03[0-8]/ {print $1}')
        else
            echo "lspci unavailable"
        fi
        echo
        echo "=== PCI sysfs display controllers ==="
        for dev in /sys/bus/pci/devices/*; do
            [[ -r "$dev/class" && -r "$dev/vendor" ]] || continue
            class="$(<"$dev/class")"
            case "$class" in
                0x030000|0x030200|0x038000)
                    echo "--- ${dev##*/} ---"
                    for attr in class vendor device subsystem_vendor subsystem_device boot_vga; do
                        [[ -r "$dev/$attr" ]] && printf '%s: %s\n' "$attr" "$(<"$dev/$attr")"
                    done
                    printf 'driver: '
                    readlink -f "$dev/driver" 2>/dev/null || echo unbound
                    ;;
            esac
        done
    } > "$RUN_DIR/pci/display-devices.txt" 2>&1

    {
        echo "=== DRM cards ==="
        for card in /sys/class/drm/card[0-9]*; do
            [[ -e "$card" ]] || continue
            echo "--- ${card##*/} ---"
            readlink -f "$card/device" 2>/dev/null || true
            readlink -f "$card/device/driver" 2>/dev/null || true
        done
        echo
        echo "=== DRM connectors and link status ==="
        for connector in /sys/class/drm/card*-*; do
            [[ -d "$connector" ]] || continue
            echo "--- ${connector##*/} ---"
            for attr in status enabled dpms; do
                [[ -r "$connector/$attr" ]] && printf '%s: %s\n' "$attr" "$(<"$connector/$attr")"
            done
            [[ -r "$connector/modes" ]] && { echo "modes:"; cat "$connector/modes"; }
        done
        echo
        echo "=== XRandR ==="
        if command -v xrandr >/dev/null 2>&1; then
            xrandr --query 2>&1 || true
            echo
            xrandr --listproviders 2>&1 || true
        else
            echo "xrandr unavailable"
        fi
        echo
        echo "=== GLX renderer ==="
        if command -v glxinfo >/dev/null 2>&1; then
            glxinfo -B 2>&1 || true
        else
            echo "glxinfo unavailable"
        fi
        echo
        echo "=== OpenGL vendor / renderer / version via glxinfo ==="
        if command -v glxinfo >/dev/null 2>&1; then
            glxinfo 2>/dev/null | grep -E 'OpenGL vendor string|OpenGL renderer string|OpenGL version string|direct rendering' || true
        fi
    } > "$RUN_DIR/display/display-and-renderer.txt" 2>&1

    {
        echo "=== NVIDIA and Intel-related loaded modules ==="
        lsmod 2>&1 | grep -Ei '^(nvidia|nouveau|i915|xe|drm|video)' || true
        echo
        echo "=== NVIDIA module metadata ==="
        for module in nvidia nvidia_uvm nvidia_drm nvidia_modeset; do
            echo "--- modinfo $module ---"
            modinfo "$module" 2>&1 || true
        done
        echo
        echo "=== Module files ==="
        find /usr/lib/modules/"$KERNEL" -type f \( -iname '*nvidia*.ko*' -o -iname '*i915*.ko*' -o -iname '*xe*.ko*' \) -print 2>/dev/null || true
    } > "$RUN_DIR/modules/modules.txt" 2>&1

    {
        echo "=== NVIDIA/Xorg-related installed packages ==="
        if command -v pacman >/dev/null 2>&1; then
            pacman -Q 2>&1 | grep -Ei 'nvidia|xorg|xlibre|mesa|libglvnd|vulkan|mhwd' || true
            echo
            echo "=== Package ownership of NVIDIA Xorg files ==="
            for f in /etc/X11/xorg.conf.d/90-nvidia-340xx.conf \
                     /etc/X11/xorg.conf.d/90-nvidia-390xx.conf \
                     /etc/X11/xorg.conf.d/90-nvidia-470xx.conf \
                     /etc/X11/xorg.conf.d/nvidia-drm-outputclass.conf \
                     /usr/lib/xorg/modules/drivers/nvidia_drv.so \
                     /usr/lib/nvidia/xorg/libglx.so \
                     /usr/lib/nvidia/xorg/libglxserver_nvidia.so; do
                [[ -e "$f" ]] || continue
                echo "--- $f ---"
                pacman -Qo "$f" 2>&1 || true
                ls -l "$f" 2>&1 || true
            done
        else
            echo "pacman unavailable"
        fi
    } > "$RUN_DIR/packages/packages-and-files.txt" 2>&1

    {
        echo "=== Xorg configuration files ==="
        for f in /etc/X11/xorg.conf /etc/X11/xorg.conf.d/*.conf; do
            [[ -f "$f" ]] || continue
            echo
            echo "--- $f ---"
            sed -n '1,240p' "$f" 2>&1 || true
        done
        echo
        echo "=== NVIDIA package state files ==="
        for f in /var/lib/nvidia-340xx-utils/90-nvidia-340xx.conf.sha256 \
                 /var/lib/nvidia-390xx-utils/90-nvidia-390xx.conf.sha256 \
                 /var/lib/nvidia-470xx-utils/90-nvidia-470xx.conf.sha256; do
            [[ -f "$f" ]] || continue
            echo "--- $f ---"
            cat "$f" 2>&1 || true
        done
    } > "$RUN_DIR/xorg/configuration.txt" 2>&1

    {
        echo "=== Xorg logs ==="
        for f in /var/log/Xorg.*.log "$HOME"/.local/share/xorg/Xorg.*.log; do
            [[ -f "$f" ]] || continue
            echo
            echo "--- $f ---"
            cp -- "$f" "$RUN_DIR/xorg/$(basename "$(dirname "$f")")-$(basename "$f")" 2>/dev/null || true
            grep -Ein 'NVIDIA|nvidia_drv|OutputClass|ABI|LoadModule|Loading|failed|error|EE\)|WW\)|glx|screen|GPU|modeset|intel|i915|no screens|server terminated' "$f" 2>&1 || true
        done
        echo
        echo "=== Xorg log files present ==="
        find /var/log "$HOME/.local/share/xorg" -maxdepth 1 -type f -iname 'Xorg*.log*' -print 2>/dev/null || true
    } > "$RUN_DIR/xorg/xorg-log-summary.txt" 2>&1

    {
        echo "=== Current boot kernel journal: graphics-related ==="
        as_root journalctl -b -k --no-pager 2>&1 | grep -Ei 'nvidia|nouveau|i915|xe |drm|firmware|GPU|Xid|NVRM|modeset|fbcon' || true
        echo
        echo "=== Current boot system journal: display-manager / Xorg / graphics ==="
        as_root journalctl -b --no-pager 2>&1 | grep -Ei 'Xorg|XLibre|lightdm|sddm|gdm|nvidia|nouveau|i915|xe |glx|ABI|no screens|segmentation fault' || true
        echo
        echo "=== dmesg graphics-related ==="
        as_root dmesg 2>&1 | grep -Ei 'nvidia|nouveau|i915|xe |drm|firmware|GPU|Xid|NVRM|modeset' || true
    } > "$RUN_DIR/system/graphics-journal.txt" 2>&1

    # Save the complete current-boot journal separately for diagnosing failed X startup.
    as_root journalctl -b --no-pager > "$RUN_DIR/system/journal-current-boot.txt" 2>&1 || true

    {
        echo "=== Connector to GPU mapping ==="
        for connector in /sys/class/drm/card*-*; do
            [[ -e "$connector" ]] || continue
            echo "${connector##*/}:"
            readlink -f "$connector/device" 2>/dev/null || true
            readlink -f "$connector/device/driver" 2>/dev/null || true
            [[ -r "$connector/status" ]] && cat "$connector/status"
        done
        echo
        echo "=== Display-manager status ==="
        systemctl status display-manager --no-pager 2>&1 || true
        echo
        echo "=== Failed units ==="
        systemctl --failed --no-pager 2>&1 || true
    } > "$RUN_DIR/display/session-status.txt" 2>&1

    cat > "$RUN_DIR/README.txt" <<EOF
NVIDIA 340xx / 390xx / 470xx Xorg and hybrid-GPU diagnostics
Script version: ${SCRIPT_VERSION}
Test label: ${TEST_LABEL:-not supplied}
Kernel: ${KERNEL}
Collected: $(date --iso-8601=seconds 2>/dev/null || date)

This script is read-only. It does not install/remove drivers, edit Xorg
configuration, restart the display manager, or change boot settings.

Important:
- PCI display-controller count is recorded independently of connected outputs.
- DRM connector status and connector-to-PCI-device mapping are recorded where
  the active kernel driver exposes them.
- glxinfo reports the renderer used by the current X display/session.
- An absent nvidia_drm module is not automatically an error for NVIDIA 340xx:
  that driver embeds its DRM implementation in nvidia.ko.
- A missing Xorg log or unavailable DISPLAY is recorded, not treated as a
  script failure.

Archive contains this run only. Review for private information before sharing.
EOF

    echo
    echo "Diagnostics collected in: $RUN_DIR"
}

create_and_upload_archive() {
    local archive upload_name upload_url
    archive="${HOME}/NVIDIA-Xorg-test-${STAMP}-$(uname -n 2>/dev/null | tr -cd 'A-Za-z0-9._-').tar.gz"

    tar -czf "$archive" -C "$BASE_DIR" "$(basename "$RUN_DIR")"
    chmod 600 "$archive"
    echo
    echo "Archive: $archive"
    sha256sum "$archive" 2>/dev/null || true
    echo
    echo "Upload destination: ${UPLOAD_BASE_URL}/"
    read -r -p "Upload this diagnostic archive to the usual server? [y/N] " answer
    case "$answer" in
        y|Y|yes|YES)
            if ! command -v curl >/dev/null 2>&1; then
                echo "curl is unavailable; archive remains local."
                return 1
            fi
            upload_name="$(basename "$archive")"
            upload_url="${UPLOAD_BASE_URL%/}/${upload_name}"
            if curl -f -L --connect-timeout 10 --retry 3 --upload-file "$archive" "$upload_url"; then
                echo "Upload successful: $upload_url"
            else
                echo "Upload failed. Local archive remains: $archive"
                return 1
            fi
            ;;
        *)
            echo "Upload skipped. Local archive remains: $archive"
            ;;
    esac
}

main() {
    if (( EUID == 0 )); then
        echo "Run this script as your normal desktop user, not as root."
        exit 1
    fi
    if [[ ! -t 0 ]]; then
        echo "This script requires an interactive terminal."
        exit 1
    fi

    if command -v sudo >/dev/null 2>&1; then
        PRIV="sudo"
    elif command -v doas >/dev/null 2>&1; then
        PRIV="doas"
    else
        echo "sudo or doas is required for protected logs and journal access."
        exit 1
    fi

    echo "NVIDIA Xorg / hybrid-GPU diagnostic harness v${SCRIPT_VERSION}"
    echo "This script does not change the system."
    echo
    read -r -p "Test label (e.g. 340xx-intel-enabled-dvi-on-nvidia): " TEST_LABEL
    TEST_LABEL="${TEST_LABEL:-unlabelled}"
    echo
    echo "Administrator authentication may be requested to read system logs."
    "$PRIV" -v

    collect_diagnostics
    create_and_upload_archive
    echo
    echo "Finished."
}

main "$@"
