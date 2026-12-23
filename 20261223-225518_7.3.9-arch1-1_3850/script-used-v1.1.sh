#!/usr/bin/env bash
# NVIDIA 340xx DRM / Xorg / FOP_UNSIGNED_OFFSET diagnostic harness
# Version: 1.1
# Run as the normal desktop user, NOT as root.
# Uses the established xorg-diag-hybrid upload endpoint.
# Does not change Xorg configuration, packages, modules, boot settings, or services.

set -Eeuo pipefail
umask 077

readonly SCRIPT_VERSION="1.1"
readonly UPLOAD_BASE_URL="http://gshoots.lan:8765/xorg-diag-hybrid"
readonly BASE_DIR="${HOME}/NVIDIA-Xorg-test-results"
readonly STAMP="$(date '+%Y%m%d-%H%M%S')"
readonly KERNEL="$(uname -r 2>/dev/null || echo unknown)"
readonly RUN_DIR="${BASE_DIR}/${STAMP}_${KERNEL//[^a-zA-Z0-9._-]/_}_$$"

PRIV=""
TEST_LABEL=""

as_root() {
    if [[ -n "$PRIV" ]]; then
        "$PRIV" "$@"
    else
        "$@"
    fi
}

collect_identity() {
    {
        echo "NVIDIA 340xx DRM / Xorg diagnostic report"
        echo "Script version: ${SCRIPT_VERSION}"
        echo "Collected: $(date --iso-8601=seconds 2>/dev/null || date)"
        echo "Test label: ${TEST_LABEL:-not supplied}"
        echo "Kernel: ${KERNEL}"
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
}

collect_pci() {
    {
        echo "=== PCI display controllers ==="
        if command -v lspci >/dev/null 2>&1; then
            lspci -nnk 2>&1 | \grep -Ei -A5 'VGA compatible controller|3D controller|Display controller' || true
            echo
            echo "=== Full PCI detail for display controllers ==="
            while read -r bdf; do
                [[ -n "$bdf" ]] || continue
                echo "--- PCI device ${bdf} ---"
                lspci -nnk -s "$bdf" 2>&1 || true
                lspci -vv -s "$bdf" 2>&1 || true
            done < <(lspci -Dn 2>/dev/null | awk '$2 ~ /^03[0-8]/ {print $1}')
        else
            echo "lspci unavailable"
        fi
        echo
        echo "=== PCI sysfs display controllers ==="
        for dev in /sys/bus/pci/devices/*; do
            [[ -r "$dev/class" && -r "$dev/vendor" ]] || continue
            class="$(<"$dev/class")"
            case "$class" in
                0x03*)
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
        echo "=== udev properties for PCI display controllers ==="
        for dev in /sys/bus/pci/devices/*; do
            [[ -r "$dev/class" ]] || continue
            class="$(<"$dev/class")"
            [[ "$class" == 0x03* ]] || continue
            echo
            echo "--- ${dev##*/} ---"
            as_root udevadm info --query=all --path="$dev" 2>&1 || true
        done
    } > "$RUN_DIR/pci/udev-display-devices.txt" 2>&1
}

collect_drm_sysfs() {
    {
        echo "=== DRM card mapping ==="
        for card in /sys/class/drm/card[0-9]*; do
            [[ -e "$card" ]] || continue
            echo
            echo "--- ${card##*/} ---"
            printf 'sysfs card: '
            readlink -f "$card" 2>/dev/null || true
            printf 'device: '
            readlink -f "$card/device" 2>/dev/null || true
            printf 'device driver: '
            readlink -f "$card/device/driver" 2>/dev/null || true
            for attr in dev uevent; do
                if [[ -r "$card/$attr" ]]; then
                    echo "[$attr]"
                    cat "$card/$attr" 2>&1 || true
                fi
            done
            node="/dev/dri/${card##*/}"
            if [[ -e "$node" ]]; then
                echo "[$node]"
                ls -l "$node" 2>&1 || true
                stat -Lc 'type=%F major:minor=%t:%T mode=%a uid=%u gid=%g' "$node" 2>&1 || true
                if command -v getfacl >/dev/null 2>&1; then
                    getfacl -cp "$node" 2>&1 || true
                fi
            else
                echo "Device node missing: $node"
            fi
        done

        echo
        echo "=== DRM connectors ==="
        for connector in /sys/class/drm/card*-*; do
            [[ -d "$connector" ]] || continue
            echo "--- ${connector##*/} ---"
            printf 'device: '
            readlink -f "$connector/device" 2>/dev/null || true
            for attr in status enabled dpms modes; do
                [[ -r "$connector/$attr" ]] || continue
                echo "[$attr]"
                cat "$connector/$attr" 2>&1 || true
            done
        done
    } > "$RUN_DIR/drm/drm-sysfs-and-nodes.txt" 2>&1

    {
        echo "=== /dev/dri and NVIDIA device nodes ==="
        for path in /dev/dri /dev/dri/card* /dev/dri/renderD* \
                    /dev/nvidia* /dev/nvidia-caps/*; do
            [[ -e "$path" ]] || continue
            echo
            echo "--- $path ---"
            ls -ld "$path" 2>&1 || true
            stat -Lc 'type=%F major:minor=%t:%T mode=%a uid=%u gid=%g' "$path" 2>&1 || true
            if [[ -c "$path" ]] && command -v getfacl >/dev/null 2>&1; then
                getfacl -cp "$path" 2>&1 || true
            fi
        done
        echo
        echo "=== DRM debugfs entries (only if already mounted) ==="
        if [[ -d /sys/kernel/debug/dri ]]; then
            find /sys/kernel/debug/dri -maxdepth 3 -type f -print 2>&1 || true
            for f in /sys/kernel/debug/dri/*/name /sys/kernel/debug/dri/*/clients; do
                [[ -r "$f" ]] || continue
                echo "--- $f ---"
                as_root cat "$f" 2>&1 || true
            done
        else
            echo "debugfs DRM directory unavailable or not mounted"
        fi
    } > "$RUN_DIR/drm/device-nodes-and-debugfs.txt" 2>&1
}

probe_device_opens() {
    local -a nodes=()
    local path
    for path in /dev/dri/card[0-9]* /dev/dri/renderD* \
                /dev/nvidia[0-9]* /dev/nvidiactl /dev/nvidia-modeset \
                /dev/nvidia-uvm /dev/nvidia-uvm-tools; do
        [[ -c "$path" ]] || continue
        nodes+=("$path")
    done

    {
        echo "Read-only open/close probe as the desktop user. No ioctl is issued."
        if ((${#nodes[@]} == 0)); then
            echo "No DRM/NVIDIA character device nodes found."
        else
            python3 - "${nodes[@]}" <<'PY'
import errno
import os
import sys
for path in sys.argv[1:]:
    try:
        fd = os.open(path, os.O_RDONLY | os.O_CLOEXEC)
    except OSError as exc:
        print(f"{path}: OPEN FAILED errno={exc.errno} ({errno.errorcode.get(exc.errno, 'UNKNOWN')}): {exc.strerror}")
    else:
        print(f"{path}: OPEN OK fd={fd}")
        os.close(fd)
PY
        fi
    } > "$RUN_DIR/drm/device-open-probe-user.txt" 2>&1

    {
        echo "Same read-only open/close probe as administrator. No ioctl is issued."
        if ((${#nodes[@]} == 0)); then
            echo "No DRM/NVIDIA character device nodes found."
        else
            as_root python3 - "${nodes[@]}" <<'PY'
import errno
import os
import sys
for path in sys.argv[1:]:
    try:
        fd = os.open(path, os.O_RDONLY | os.O_CLOEXEC)
    except OSError as exc:
        print(f"{path}: OPEN FAILED errno={exc.errno} ({errno.errorcode.get(exc.errno, 'UNKNOWN')}): {exc.strerror}")
    else:
        print(f"{path}: OPEN OK fd={fd}")
        os.close(fd)
PY
        fi
    } > "$RUN_DIR/drm/device-open-probe-root.txt" 2>&1
}

collect_display_state() {
    {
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
            echo
            glxinfo 2>&1 | \grep -E 'direct rendering|OpenGL vendor string|OpenGL renderer string|OpenGL version string' || true
        else
            echo "glxinfo unavailable"
        fi
        echo
        echo "=== DRM / EGL diagnostic utilities ==="
        for tool in drm_info modetest eglinfo; do
            if command -v "$tool" >/dev/null 2>&1; then
                printf '%s: %s\n' "$tool" "$(command -v "$tool")"
                "$tool" --version 2>&1 || true
            else
                echo "$tool: unavailable"
            fi
        done
    } > "$RUN_DIR/display/display-and-renderer.txt" 2>&1

    {
        echo "=== Display manager ==="
        systemctl status display-manager --no-pager 2>&1 || true
        echo
        echo "=== Failed units ==="
        systemctl --failed --no-pager 2>&1 || true
        echo
        echo "=== Active Xorg processes ==="
        ps -efww 2>&1 | \grep -E '[X]org|[X]Libre|[l]ightdm|[s]ddm|[g]dm' || true
        echo
        echo "=== Processes holding DRM/NVIDIA device nodes (if fuser exists) ==="
        if command -v fuser >/dev/null 2>&1; then
            as_root fuser -v /dev/dri/card* /dev/nvidia* 2>&1 || true
        else
            echo "fuser unavailable"
        fi
    } > "$RUN_DIR/display/session-status.txt" 2>&1
}

collect_modules_and_nvidia_state() {
    {
        echo "=== Relevant loaded modules ==="
        lsmod 2>&1 | \grep -Ei '^(nvidia|nouveau|i915|xe|simpledrm|drm|video)' || true
        echo
        echo "=== DKMS status ==="
        as_root dkms status 2>&1 || true
        echo
        echo "=== NVIDIA module metadata ==="
        for module in nvidia nvidia_uvm nvidia_drm nvidia_modeset nvidia_340xx_wq; do
            echo "--- modinfo $module ---"
            modinfo "$module" 2>&1 || true
            echo
            for field in filename version srcversion vermagic; do
                printf '%s: ' "$field"
                modinfo -F "$field" "$module" 2>/dev/null || true
            done
        done
        echo
        echo "=== NVIDIA procfs ==="
        for f in /proc/driver/nvidia/version /proc/driver/nvidia/registry /proc/driver/nvidia/gpus/*/information; do
            [[ -r "$f" ]] || continue
            echo "--- $f ---"
            cat "$f" 2>&1 || true
        done
        echo
        echo "=== NVIDIA module parameters ==="
        if [[ -d /sys/module/nvidia/parameters ]]; then
            for f in /sys/module/nvidia/parameters/*; do
                [[ -r "$f" ]] || continue
                printf '%s=' "${f##*/}"
                cat "$f" 2>&1 || true
            done
        else
            echo "/sys/module/nvidia/parameters unavailable"
        fi
        echo
        echo "=== Module files for current kernel ==="
        find "/usr/lib/modules/$KERNEL" -type f \
            \( -iname '*nvidia*.ko*' -o -iname '*i915*.ko*' -o -iname '*simpledrm*.ko*' \) \
            -print 2>/dev/null || true
    } > "$RUN_DIR/modules/modules-and-nvidia-state.txt" 2>&1
}

collect_dkms_conftest() {
    local file
    local -a roots=(/var/lib/dkms /usr/src)
    {
        echo "=== DKMS build paths and logs ==="
        as_root find /var/lib/dkms -maxdepth 7 -type f \
            \( -name make.log -o -name conftest.h -o -path '*/conftest/*.h' \) \
            -print 2>&1 || true
        echo
        echo "=== FOP_UNSIGNED_OFFSET generated macro and build-log references ==="
        while IFS= read -r -d '' file; do
            case "$file" in
                */nvidia*/*|*/nvidia*|*/dkms/*nvidia*) ;;
                *) continue ;;
            esac
            case "$file" in
                */make.log|*/conftest.h|*/conftest/*.h|*/conftest.sh|*/nv-drm.c)
                    if as_root /usr/bin/grep -q -E 'FOP_UNSIGNED_OFFSET|fop_flags' "$file" 2>/dev/null; then
                        echo
                        echo "--- $file ---"
                        as_root /usr/bin/grep -n -B5 -A8 -E 'FOP_UNSIGNED_OFFSET|fop_flags' "$file" 2>&1 || true
                    fi
                    ;;
            esac
        done < <(as_root find "${roots[@]}" -type f \
            \( -name make.log -o -name conftest.h -o -path '*/conftest/*.h' \
               -o -name conftest.sh -o -name nv-drm.c \) -print0 2>/dev/null || true)
        echo
        echo "=== Installed 340 DKMS source tree: relevant code ==="
        for f in /usr/src/nvidia-340.108/kernel/conftest.sh \
                 /usr/src/nvidia-340.108/kernel/nv-drm.c \
                 /usr/src/nvidia-340xx-utils/kernel/conftest.sh \
                 /usr/src/nvidia-340xx-utils/kernel/nv-drm.c; do
            [[ -r "$f" ]] || continue
            echo "--- $f ---"
            /usr/bin/grep -n -B8 -A12 -E 'FOP_UNSIGNED_OFFSET|fop_flags' "$f" 2>&1 || true
        done
    } > "$RUN_DIR/dkms/fop-conftest-and-build-logs.txt" 2>&1
}

collect_nvidia_modprobe_and_udev() {
    {
        echo "=== nvidia-modprobe executable ==="
        if command -v nvidia-modprobe >/dev/null 2>&1; then
            command -v nvidia-modprobe
            ls -l "$(command -v nvidia-modprobe)" 2>&1 || true
            if command -v pacman >/dev/null 2>&1; then
                pacman -Qo "$(command -v nvidia-modprobe)" 2>&1 || true
            fi
            echo
            echo "--- nvidia-modprobe --version (non-mutating) ---"
            nvidia-modprobe --version 2>&1 || true
            echo
            echo "--- nvidia-modprobe --help (non-mutating) ---"
            nvidia-modprobe --help 2>&1 || true
        else
            echo "nvidia-modprobe not found"
        fi
        echo
        echo "NOTE: nvidia-modprobe -c0 -u is intentionally NOT executed. It can create device nodes."
        echo
        echo "=== NVIDIA-related udev rules ==="
        for f in /etc/udev/rules.d/*nvidia* /usr/lib/udev/rules.d/*nvidia*; do
            [[ -f "$f" ]] || continue
            echo "--- $f ---"
            cat "$f" 2>&1 || true
        done
        echo
        echo "=== NVIDIA-related udev properties for PCI GPU ==="
        for dev in /sys/bus/pci/devices/*; do
            [[ -r "$dev/vendor" && -r "$dev/class" ]] || continue
            vendor="$(<"$dev/vendor")"
            [[ "$vendor" == 0x10de ]] || continue
            echo "--- ${dev##*/} ---"
            as_root udevadm info --query=all --path="$dev" 2>&1 || true
        done
    } > "$RUN_DIR/udev/nvidia-modprobe-and-rules.txt" 2>&1
}

collect_packages_and_configuration() {
    {
        echo "=== NVIDIA/Xorg-related installed packages ==="
        if command -v pacman >/dev/null 2>&1; then
            pacman -Q 2>&1 | \grep -Ei 'nvidia|xorg|xlibre|mesa|libglvnd|vulkan|mhwd|dkms' || true
            echo
            echo "=== Ownership of NVIDIA/Xorg files ==="
            for f in /usr/bin/nvidia-modprobe \
                     /usr/lib/xorg/modules/drivers/nvidia_drv.so \
                     /usr/lib/nvidia/xorg/libglx.so \
                     /usr/lib/nvidia/xorg/libglxserver_nvidia.so \
                     /usr/src/nvidia-340.108; do
                [[ -e "$f" ]] || continue
                echo "--- $f ---"
                pacman -Qo "$f" 2>&1 || true
                ls -ld "$f" 2>&1 || true
            done
        else
            echo "pacman unavailable"
        fi
    } > "$RUN_DIR/packages/packages-and-files.txt" 2>&1

    {
        echo "=== Xorg configuration files (read-only) ==="
        for f in /etc/X11/xorg.conf /etc/X11/xorg.conf.d/*.conf /usr/share/X11/xorg.conf.d/*.conf; do
            [[ -f "$f" ]] || continue
            echo
            echo "--- $f ---"
            as_root sed -n '1,260p' "$f" 2>&1 || true
        done
    } > "$RUN_DIR/xorg/configuration.txt" 2>&1
}

collect_xorg_logs() {
    local f base dest index=0
    shopt -s nullglob
    local -a logs=(/var/log/Xorg.*.log /var/log/Xorg.*.log.old \
                   "$HOME"/.local/share/xorg/Xorg.*.log \
                   "$HOME"/.local/share/xorg/Xorg.*.log.old)
    shopt -u nullglob

    {
        echo "=== Full Xorg log collection ==="
        for f in "${logs[@]}"; do
            [[ -f "$f" ]] || continue
            index=$((index + 1))
            base="${f//\//_}"
            dest="$RUN_DIR/xorg/${index}-${base}"
            echo "--- $f -> $dest ---"
            if [[ -r "$f" ]]; then
                cat -- "$f" > "$dest" 2>&1 || true
            else
                as_root cat -- "$f" > "$dest" 2>&1 || true
            fi
            if [[ -s "$dest" ]]; then
                echo "Saved: $dest"
                echo "Relevant lines:"
                \grep -Ein 'NVIDIA|nvidia_drv|OutputClass|ABI|LoadModule|UnloadModule|Loading|failed|error|EE\)|WW\)|glx|screen|GPU|DRM|modeset|simpledrm|intel|i915|no screens|server terminated' "$dest" || true
            else
                echo "Could not read log: $f"
            fi
        done
        echo
        echo "=== Xorg log files present ==="
        as_root find /var/log "$HOME/.local/share/xorg" -maxdepth 1 -type f \
            \( -iname 'Xorg*.log*' -o -iname '*xorg*.log*' \) -print 2>&1 || true
    } > "$RUN_DIR/xorg/xorg-log-summary.txt" 2>&1
}

collect_journals() {
    {
        echo "=== Current boot kernel journal: full ==="
        as_root journalctl -b -k --no-pager 2>&1 || true
    } > "$RUN_DIR/system/kernel-journal-full.txt" 2>&1

    {
        echo "=== Current boot kernel journal: graphics / NVIDIA / DRM / thunk ==="
        as_root journalctl -b -k --no-pager 2>&1 | \
            \grep -Ei -C5 'nvidia|nouveau|i915|xe |simpledrm|simple-framebuffer|drm|firmware|GPU|Xid|NVRM|modeset|fbcon|return thunk|FOP_UNSIGNED|fop_flags|WARNING:' || true
        echo
        echo "=== Current boot NVIDIA module / udev / Xorg journal lines ==="
        as_root journalctl -b --no-pager 2>&1 | \
            \grep -Ei -C4 'nvidia-modprobe|nvidia|Xorg|XLibre|lightdm|sddm|gdm|glx|DRM device|Failed to open DRM|Compatible NVIDIA|udev-worker' || true
        echo
        echo "=== Current boot display-manager journal ==="
        as_root journalctl -b -u display-manager --no-pager 2>&1 || true
        echo
        echo "=== nvidia-modprobe journal records ==="
        as_root journalctl -b --no-pager 2>&1 | \
            \grep -Ei -C6 'nvidia-modprobe|Process .*nvidia.*failed|nvidia.*device' || true
    } > "$RUN_DIR/system/graphics-journal-and-udev.txt" 2>&1

    as_root journalctl -b --no-pager > "$RUN_DIR/system/journal-current-boot.txt" 2>&1 || true
    as_root dmesg > "$RUN_DIR/system/dmesg-full.txt" 2>&1 || true
}

collect_diagnostics() {
    mkdir -p "$RUN_DIR"/{system,pci,display,xorg,modules,packages,drm,dkms,udev}
    chmod 700 "$RUN_DIR"
    cp -- "$0" "$RUN_DIR/script-used-v${SCRIPT_VERSION}.sh" 2>/dev/null || true

    echo "[1/10] System identity"
    collect_identity
    echo "[2/10] PCI devices"
    collect_pci
    echo "[3/10] DRM sysfs and device nodes"
    collect_drm_sysfs
    echo "[4/10] Read-only device open probes"
    probe_device_opens
    echo "[5/10] Display / GLX state"
    collect_display_state
    echo "[6/10] Kernel modules and NVIDIA state"
    collect_modules_and_nvidia_state
    echo "[7/10] DKMS conftest and build logs"
    collect_dkms_conftest
    echo "[8/10] nvidia-modprobe and udev rules"
    collect_nvidia_modprobe_and_udev
    echo "[9/10] Packages and Xorg configuration"
    collect_packages_and_configuration
    echo "[10/10] Full Xorg logs and journals"
    collect_xorg_logs
    collect_journals

    cat > "$RUN_DIR/README.txt" <<README_END_340_FOP
NVIDIA 340xx DRM / Xorg / FOP_UNSIGNED_OFFSET diagnostic report
Script version: ${SCRIPT_VERSION}
Test label: ${TEST_LABEL:-not supplied}
Kernel: ${KERNEL}
Collected: $(date --iso-8601=seconds 2>/dev/null || date)

This script does not install/remove packages, edit Xorg configuration,
reload modules, restart the display manager, or change boot settings.

Read-only device probe:
- Existing /dev/dri and /dev/nvidia character devices are opened O_RDONLY
  and immediately closed, once as the desktop user and once as administrator.
- No ioctl is issued and no device node is created by this probe.

The script intentionally does NOT run 'nvidia-modprobe -c0 -u', because that
command may create device nodes. Previous udev failures are collected from
journal records instead.

Collected information includes PCI and DRM mapping, device-node permissions,
read-only open() errno results, XRandR/GLX, full Xorg logs, module metadata,
DKMS build artifacts, FOP_UNSIGNED_OFFSET conftest references, nvidia-modprobe
help/version, udev rules, and current-boot journals.

Archive contains this diagnostic run only. Review for private information
before sharing.
README_END_340_FOP

    echo
    echo "Diagnostics collected in: $RUN_DIR"
}

create_and_upload_archive() {
    local archive upload_name upload_url answer
    archive="${HOME}/NVIDIA-Xorg-340-diag-${STAMP}-$(uname -n 2>/dev/null | tr -cd 'A-Za-z0-9._-').tar.gz"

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
            if curl --fail --location --connect-timeout 10 --retry 3 \
                --upload-file "$archive" "$upload_url"; then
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

    echo "NVIDIA 340xx DRM / Xorg diagnostic harness v${SCRIPT_VERSION}"
    echo "Read-only collection; no configuration or service changes."
    echo "Existing device nodes will be probed using O_RDONLY open/close only."
    echo
    read -r -p "Test label (e.g. 340xx-after-fop-backport): " TEST_LABEL
    TEST_LABEL="${TEST_LABEL:-340xx-after-fop-backport}"
    echo
    echo "Administrator authentication may be requested for protected logs and the root device-open probe."
    "$PRIV" -v

    collect_diagnostics
    create_and_upload_archive
    echo
    echo "Finished."
}

main "$@"
