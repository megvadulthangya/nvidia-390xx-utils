# Harvest Index — 2026-12-23 15:31:13 

## TL;DR

- **State:** ❗0 failed · 🔍0 suspicious · ⚠0 warnings · ✅10 clean · 🚫0 not-built
- **Action needed:** none — no actionable cross-build warnings
- **Since last run (`2026-12-23T14-56-02`):** ✅0 resolved · 🆕0 new · 🔀10 status changes

## 📊 Changes since 2026-12-23T14-56-02

### ✅ Resolved signatures (0)

_None._

### 🆕 New signatures (0)

_None._

### 🔀 Status changes (10)

- `390xx/normal/linux-next-nvidia-390xx`: 🚫 not-built → ✅ clean
- `390xx/normal/linux61-nvidia-390xx`: 🚫 not-built → ✅ clean
- `390xx/normal/linux612-nvidia-390xx`: 🚫 not-built → ✅ clean
- `390xx/normal/linux618-nvidia-390xx`: 🚫 not-built → ✅ clean
- `390xx/normal/linux66-nvidia-390xx`: 🚫 not-built → ✅ clean
- `390xx/normal/linux73-nvidia-390xx`: 🚫 not-built → ✅ clean
- `390xx/normal/linux74-nvidia-390xx`: 🚫 not-built → ✅ clean
- `390xx/rt/linux61-rt-nvidia-390xx`: 🚫 not-built → ✅ clean
- `390xx/rt/linux612-rt-nvidia-390xx`: 🚫 not-built → ✅ clean
- `390xx/rt/linux66-rt-nvidia-390xx`: 🚫 not-built → ✅ clean


## Overview

- **Diag root:** `/build/sources`
- **Harvest:**   `/build/harvest`
- **Branches:**  390xx
- **Builds:** 10 — ❗0 failed, 🔍0 suspicious, ⚠0 warn, ✅10 clean, 🚫0 not-built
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
| 1 | 390xx | normal | 6.1.195-1-MANJARO | 390.157 | ✅ clean | 0 | 0 / 0 | 0 | 164942 |  |
| 2 | 390xx | normal | 6.12.122-1-MANJARO | 390.157 | ✅ clean | 0 | 0 / 0 | 0 | 94474 |  |
| 3 | 390xx | normal | 6.18.68-1-MANJARO | 390.157 | ✅ clean | 0 | 0 / 0 | 0 | 94474 |  |
| 4 | 390xx | normal | 6.6.165-1-MANJARO | 390.157 | ✅ clean | 0 | 0 / 0 | 0 | 94474 |  |
| 5 | 390xx | normal | 7.3.9-1-MANJARO | 390.157 | ✅ clean | 0 | 0 / 0 | 0 | 94474 |  |
| 6 | 390xx | normal | 7.4.0-rc7-1-MANJARO | 390.157 | ✅ clean | 0 | 0 / 0 | 0 | 94474 |  |
| 7 | 390xx | normal | 7.4.0-rc7-next-20261218-1-MANJARO | 390.157 | ✅ clean | 0 | 0 / 0 | 0 | 94474 |  |
| 8 | 390xx | rt | 6.1.194-1-rt74-MANJARO | 390.157 | ✅ clean | 0 | 0 / 0 | 0 | 164942 |  |
| 9 | 390xx | rt | 6.12.121-1-rt26-MANJARO | 390.157 | ✅ clean | 0 | 0 / 0 | 0 | 94474 |  |
| 10 | 390xx | rt | 6.6.164-1-rt86-MANJARO | 390.157 | ✅ clean | 0 | 0 / 0 | 0 | 94474 |  |

## 🔁 Cross-build warning signatures

Warnings appearing in **more than one build**. Fixing the top signature fixes the most builds at once.

### 🎯 Actionable (driver source)

_None._

### ⚙️ Informational (build system / Makefile)

_None._

## 🧩 Unique to one build

Warnings in exactly **one** build. Usually kernel- or config-specific.

_No unique-to-one-build warnings._

---
_End of index. Per-build detail files live in the harvest tree._

## ⚠ EOL / Out-of-sync packages

| Package | Repo version | Manjaro version | Status |
|---------|--------------|-----------------|--------|
| `nvidia-390xx-utils-debian-based` | 390.157-15 | — | not-in-manjaro |
| `nvidia-390xx-dkms-debian-based` | — | — | not-in-manjaro |

