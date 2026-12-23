NVIDIA 340xx / 390xx / 470xx Xorg and hybrid-GPU diagnostics
Script version: 1.0
Test label: 340xx-hybrid-xfce-glx-missing
Kernel: 7.3.9-arch1-1
Collected: 2026-12-23T18:40:12+01:00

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
