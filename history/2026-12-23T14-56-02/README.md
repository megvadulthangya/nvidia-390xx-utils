# Harvest Index — 2026-12-23 14:56:02 

## TL;DR

- **State:** ❗0 failed · 🔍0 suspicious · ⚠0 warnings · ✅0 clean · 🚫10 not-built
- **Action needed:** none — no actionable cross-build warnings
- **Since last run (`2026-12-23T14-10-47`):** ✅0 resolved · 🆕0 new · 🔀10 status changes

## 📊 Changes since 2026-12-23T14-10-47

### ✅ Resolved signatures (0)

_None._

### 🆕 New signatures (0)

_None._

### 🔀 Status changes (10)

- `390xx/normal/linux-next-nvidia-390xx`: ✅ clean → 🚫 not-built
- `390xx/normal/linux61-nvidia-390xx`: ✅ clean → 🚫 not-built
- `390xx/normal/linux612-nvidia-390xx`: ✅ clean → 🚫 not-built
- `390xx/normal/linux618-nvidia-390xx`: ✅ clean → 🚫 not-built
- `390xx/normal/linux66-nvidia-390xx`: ✅ clean → 🚫 not-built
- `390xx/normal/linux73-nvidia-390xx`: ✅ clean → 🚫 not-built
- `390xx/normal/linux74-nvidia-390xx`: ✅ clean → 🚫 not-built
- `390xx/rt/linux61-rt-nvidia-390xx`: ✅ clean → 🚫 not-built
- `390xx/rt/linux612-rt-nvidia-390xx`: ✅ clean → 🚫 not-built
- `390xx/rt/linux66-rt-nvidia-390xx`: ✅ clean → 🚫 not-built


## Overview

- **Diag root:** `/build/sources`
- **Harvest:**   `/build/harvest`
- **Branches:**  390xx
- **Builds:** 10 — ❗0 failed, 🔍0 suspicious, ⚠0 warn, ✅0 clean, 🚫10 not-built
- **Warning signatures:** 0 total — 0 actionable across multiple builds, 0 informational, 0 unique to one build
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
| 1 | 390xx | normal | linux-next-nvidia-390xx | — | 🚫 not-built | 0 | 0 / 0 | 0 | 0 |  |
| 2 | 390xx | normal | linux61-nvidia-390xx | — | 🚫 not-built | 0 | 0 / 0 | 0 | 0 |  |
| 3 | 390xx | normal | linux612-nvidia-390xx | — | 🚫 not-built | 0 | 0 / 0 | 0 | 0 |  |
| 4 | 390xx | normal | linux618-nvidia-390xx | — | 🚫 not-built | 0 | 0 / 0 | 0 | 0 |  |
| 5 | 390xx | normal | linux66-nvidia-390xx | — | 🚫 not-built | 0 | 0 / 0 | 0 | 0 |  |
| 6 | 390xx | normal | linux73-nvidia-390xx | — | 🚫 not-built | 0 | 0 / 0 | 0 | 0 |  |
| 7 | 390xx | normal | linux74-nvidia-390xx | — | 🚫 not-built | 0 | 0 / 0 | 0 | 0 |  |
| 8 | 390xx | rt | linux61-rt-nvidia-390xx | — | 🚫 not-built | 0 | 0 / 0 | 0 | 0 |  |
| 9 | 390xx | rt | linux612-rt-nvidia-390xx | — | 🚫 not-built | 0 | 0 / 0 | 0 | 0 |  |
| 10 | 390xx | rt | linux66-rt-nvidia-390xx | — | 🚫 not-built | 0 | 0 / 0 | 0 | 0 |  |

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
- `390xx / normal / linux61-nvidia-390xx`
- `390xx / normal / linux612-nvidia-390xx`
- `390xx / normal / linux618-nvidia-390xx`
- `390xx / normal / linux66-nvidia-390xx`
- `390xx / normal / linux73-nvidia-390xx`
- `390xx / normal / linux74-nvidia-390xx`
- `390xx / rt / linux61-rt-nvidia-390xx`
- `390xx / rt / linux612-rt-nvidia-390xx`
- `390xx / rt / linux66-rt-nvidia-390xx`

---
_End of index. Per-build detail files live in the harvest tree._
