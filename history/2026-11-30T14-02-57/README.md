# Harvest Index — 2026-11-30 14:02:57 

## TL;DR

- **State:** ❗2 failed · 🔍0 suspicious · ⚠6 warnings · ✅2 clean · 🚫0 not-built
- **Action needed (2):**
    - 7 builds · 34 hits · `warning: Please avoid flushing system-wide workqueues. [-Wattribute-warning]`
    - 3 builds · 3 hits · `warning: ignoring return value of 'refcount_sub_and_test' declared with attribute 'warn_unused_result' [-Wunused-result]`

## Overview

- **Diag root:** `/build/sources`
- **Harvest:**   `/build/harvest`
- **Branches:**  390xx
- **Builds:** 10 — ❗2 failed, 🔍0 suspicious, ⚠6 warn, ✅2 clean, 🚫0 not-built
- **Warning signatures:** 2 total — 2 actionable across multiple builds, 0 informational, 0 unique to one build
- **Suspicious signatures:** 0  ·  **integrity issues:** 0 builds  ·  **integrity notes:** 0 builds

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
| 1 | 390xx | normal | 6.1.193-1-MANJARO | 390.157 | ✅ clean | 0 | 0 / 0 | 0 | 164942 |  |
| 2 | 390xx | normal | 6.12.119-1-MANJARO | 390.157 | ⚠ warnings | 0 | 1 / 5 | 0 | 94474 |  |
| 3 | 390xx | normal | 6.18.65-1-MANJARO | 390.157 | ⚠ warnings | 0 | 2 / 6 | 0 | 94474 |  |
| 4 | 390xx | normal | 6.6.163-1-MANJARO | 390.157 | ⚠ warnings | 0 | 1 / 5 | 0 | 94474 |  |
| 5 | 390xx | normal | 7.3.6-1-MANJARO | 390.157 | ⚠ warnings | 0 | 2 / 6 | 0 | 94474 |  |
| 6 | 390xx | normal | linux-next-nvidia-390xx | — | ❗ failed | 6 | 0 / 0 | 0 | 0 |  |
| 7 | 390xx | normal | linux74-nvidia-390xx | — | ❗ failed | 9 | 2 / 5 | 0 | 0 |  |
| 8 | 390xx | rt | 6.1.192-1-rt72-MANJARO | 390.157 | ✅ clean | 0 | 0 / 0 | 0 | 164942 |  |
| 9 | 390xx | rt | 6.12.118-1-rt24-MANJARO | 390.157 | ⚠ warnings | 0 | 1 / 5 | 0 | 94474 |  |
| 10 | 390xx | rt | 6.6.162-1-rt84-MANJARO | 390.157 | ⚠ warnings | 0 | 1 / 5 | 0 | 94474 |  |

## ❗ Failures — fix these first

Full error list in each build's `01-errors.txt`. Excerpt below.

### 390xx / normal / linux-next-nvidia-390xx — ?  (6 errors)

Path: `390xx/normal/linux-next-nvidia-390xx`

```
533: nvidia/nv.c:1054:9: error: implicit declaration of function ‘rdmsr’; did you mean ‘rdmsrq’? [-Wimplicit-function-declaration]
537: make[4]: *** [/usr/lib/modules/7.4.0-rc4-next-20261124-1-MANJARO/build/scripts/Makefile.build:321: nvidia/nv.o] Error 1
540: make[3]: *** [/usr/lib/modules/7.4.0-rc4-next-20261124-1-MANJARO/build/Makefile:2252: .] Error 2
541: make[2]: *** [/usr/lib/modules/7.4.0-rc4-next-20261124-1-MANJARO/build/Makefile:248: __sub-make] Error 2
543: make[1]: *** [Makefile:248: __sub-make] Error 2
545: make: *** [Makefile:93: modules] Error 2
```

### 390xx / normal / linux74-nvidia-390xx — ?  (9 errors)

Path: `390xx/normal/linux74-nvidia-390xx`

```
734: nvidia-drm/nvidia-drm-crtc.c:181:6: error: ‘const struct drm_plane_funcs’ has no member named ‘reset’
738: nvidia-drm/nvidia-drm-crtc.c:181:31: error: ‘drm_atomic_helper_plane_reset’ undeclared here (not in a function); did you mean ‘drm_atomic_helper_page_flip’?
742: nvidia-drm/nvidia-drm-crtc.c:294:6: error: ‘struct drm_crtc_funcs’ has no member named ‘reset’
746: nvidia-drm/nvidia-drm-crtc.c:294:31: error: ‘drm_atomic_helper_crtc_reset’ undeclared here (not in a function); did you mean ‘drm_atomic_helper_check_modeset’?
750: make[4]: *** [/usr/lib/modules/7.4.0-rc4-1-MANJARO/build/scripts/Makefile.build:290: nvidia-drm/nvidia-drm-crtc.o] Error 1
752: make[3]: *** [/usr/lib/modules/7.4.0-rc4-1-MANJARO/build/Makefile:2244: .] Error 2
753: make[2]: *** [/usr/lib/modules/7.4.0-rc4-1-MANJARO/build/Makefile:248: __sub-make] Error 2
755: make[1]: *** [Makefile:248: __sub-make] Error 2
757: make: *** [Makefile:93: modules] Error 2
```

## 🔁 Cross-build warning signatures

Warnings appearing in **more than one build**. Fixing the top signature fixes the most builds at once.

### 🎯 Actionable (driver source)

| # | Builds | Hits | Signature | Branches |
|---|-------:|-----:|-----------|----------|
| 1 | 7 | 34 | `warning: Please avoid flushing system-wide workqueues. [-Wattribute-warning]` | 390xx/normal, 390xx/rt |
| 2 | 3 | 3 | `warning: ignoring return value of 'refcount_sub_and_test' declared with attribute 'warn_unused_result' [-Wunused-result]` | 390xx/normal |

### ⚙️ Informational (build system / Makefile)

_None._

## 🧩 Unique to one build

Warnings in exactly **one** build. Usually kernel- or config-specific.

_No unique-to-one-build warnings._

---
_End of index. Per-build detail files live in the harvest tree._
