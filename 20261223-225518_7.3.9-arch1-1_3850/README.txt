NVIDIA 340xx DRM / Xorg / FOP_UNSIGNED_OFFSET diagnostic report
Script version: 1.1
Test label: 340xx-after-fop-backport
Kernel: 7.3.9-arch1-1
Collected: 2026-12-23T22:55:51+01:00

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
