# Harvest Index — 2026-12-11 12:57:54 

## TL;DR

- **State:** ❗1 failed · 🔍0 suspicious · ⚠0 warnings · ✅8 clean · 🚫1 not-built
- **⚠ Integrity issues:** 1 build(s) affected — see `## 🧱 Integrity issues` below
- **Action needed:** none — no actionable cross-build warnings
- **Since last run (`2026-11-28T16-06-36`):** ✅0 resolved · 🆕0 new · 🔀2 status changes

## 📊 Changes since 2026-11-28T16-06-36

### ✅ Resolved signatures (0)

_None._

### 🆕 New signatures (0)

_None._

### 🔀 Status changes (2)

- `390xx/normal/linux-next-nvidia-390xx`: ✅ clean → 🚫 not-built
- `390xx/normal/linux74-nvidia-390xx`: ✅ clean → ❗ failed


## Overview

- **Diag root:** `/build/sources`
- **Harvest:**   `/build/harvest`
- **Branches:**  390xx
- **Builds:** 10 — ❗1 failed, 🔍0 suspicious, ⚠0 warn, ✅8 clean, 🚫1 not-built
- **Warning signatures:** 0 total — 0 actionable across multiple builds, 0 informational, 0 unique to one build
- **Suspicious signatures:** 0  ·  **integrity issues:** 1 builds  ·  **integrity notes:** 0 builds

## Legend

| Symbol | Status | Meaning |
|:------:|--------|---------|
| ❗ | failed     | make.log contains real errors — **blocker** |
| 🔍 | suspicious | no errors, but suspicious lines or integrity issues |
| ⚠  | warnings   | built, no errors, non-noise warnings to review |
| ✅ | clean      | built, no errors, only known noise |
| 🚫 | not-built  | no make.log at all |
| 🧪 | utils      | userspace utils failure, mpatch debug archived |

Per-build detail lives in the harvest tree, one directory per kernel: `00-header.txt`, `01-errors.txt`, `02-warnings.txt`, `03-noise.txt`, `04-suspicious.txt`, `summary.txt`.

The raw `make.log` is also archived in every build directory as `make.log.zst` (or `.gz` / plain).

## Status table

| # | Branch | Variant | Kernel | Driver | Status | Err | Clean (uniq/total) | Susp | Noise | Integ |
|---|--------|---------|--------|--------|:------:|----:|-------------------:|-----:|------:|:-----:|
| 1 | 390xx | normal | 6.1.194-1-MANJARO | 390.157 | ✅ clean | 0 | 0 / 0 | 0 | 164942 |  |
| 2 | 390xx | normal | 6.12.121-1-MANJARO | 390.157 | ✅ clean | 0 | 0 / 0 | 0 | 94474 |  |
| 3 | 390xx | normal | 6.18.67-1-MANJARO | 390.157 | ✅ clean | 0 | 0 / 0 | 0 | 94474 |  |
| 4 | 390xx | normal | 6.6.164-1-MANJARO | 390.157 | ✅ clean | 0 | 0 / 0 | 0 | 94474 |  |
| 5 | 390xx | normal | 7.3.8-1-MANJARO | 390.157 | ✅ clean | 0 | 0 / 0 | 0 | 94474 |  |
| 6 | 390xx | normal | linux-next-nvidia-390xx | — | 🚫 not-built | 0 | 0 / 0 | 0 | 0 |  |
| 7 | 390xx | normal | linux74-nvidia-390xx | — | ❗ failed | 9 | 0 / 0 | 0 | 0 | ! |
| 8 | 390xx | rt | 6.1.193-1-rt73-MANJARO | 390.157 | ✅ clean | 0 | 0 / 0 | 0 | 164942 |  |
| 9 | 390xx | rt | 6.12.119-1-rt25-MANJARO | 390.157 | ✅ clean | 0 | 0 / 0 | 0 | 94474 |  |
| 10 | 390xx | rt | 6.6.163-1-rt85-MANJARO | 390.157 | ✅ clean | 0 | 0 / 0 | 0 | 94474 |  |

## 🧱 Integrity issues

Structural problems detected between the **log** and the **build tree** — these likely indicate a silent failure.

### 390xx / normal / linux74-nvidia-390xx

Path: `390xx/normal/linux74-nvidia-390xx`  ·  modules on disk: 0 [—]  ·  log LD [M]: ['nvidia-wq']

- log claims to link modules ['nvidia-wq'] but no matching .ko/.ko.zst found on disk

## ❗ Failures — fix these first

Full error list in each build's `01-errors.txt`. Excerpt below.

### 390xx / normal / linux74-nvidia-390xx — ?  (9 errors)

Path: `390xx/normal/linux74-nvidia-390xx`

```
667: nvidia-drm/nvidia-drm-crtc.c:181:6: error: ‘const struct drm_plane_funcs’ has no member named ‘reset’
670: nvidia-drm/nvidia-drm-crtc.c:181:31: error: ‘drm_atomic_helper_plane_reset’ undeclared here (not in a function); did you mean ‘drm_atomic_helper_page_flip’?
674: nvidia-drm/nvidia-drm-crtc.c:294:6: error: ‘struct drm_crtc_funcs’ has no member named ‘reset’
678: nvidia-drm/nvidia-drm-crtc.c:294:31: error: ‘drm_atomic_helper_crtc_reset’ undeclared here (not in a function); did you mean ‘drm_atomic_helper_check_modeset’?
683: make[4]: *** [/usr/lib/modules/7.4.0-rc6-1-MANJARO/build/scripts/Makefile.build:290: nvidia-drm/nvidia-drm-crtc.o] Error 1
685: make[3]: *** [/usr/lib/modules/7.4.0-rc6-1-MANJARO/build/Makefile:2244: .] Error 2
686: make[2]: *** [/usr/lib/modules/7.4.0-rc6-1-MANJARO/build/Makefile:248: __sub-make] Error 2
688: make[1]: *** [Makefile:248: __sub-make] Error 2
690: make: *** [Makefile:93: modules] Error 2
```

## 🔁 Cross-build warning signatures

Warnings appearing in **more than one build**. Fixing the top signature fixes the most builds at once.

### 🎯 Actionable (driver source)

_None._

### ⚙️ Informational (build system / Makefile)

_None._

## 🧩 Unique to one build

Warnings in exactly **one** build. Usually kernel- or config-specific.

_No unique-to-one-build warnings._

## 🚫 Not built (no make.log)

- `390xx / normal / linux-next-nvidia-390xx`

---
_End of index. Per-build detail files live in the harvest tree._
