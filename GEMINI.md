# 🌹 Pascale Linux Android — Project Context

## Project Overview
**Pascale Linux Android** is the official companion app for the Pascale Linux project. It is built using **Jetpack Compose** and serves as an informational hub for the Lebanese artist Pascale Machaalani and the custom Debian-based distribution dedicated to her.

### Core Technologies
- **UI Framework:** Jetpack Compose (Material 3)
- **Language:** Kotlin
- **Navigation:** Jetpack Navigation Compose
- **Theme:** Custom Gold/Ink/Wine palette
- **Security:** Global screenshot prevention via `FLAG_SECURE`

## Features
- **About:** Overview of the Pascale Linux project.
- **FAQ:** Frequently asked questions about the distribution.
- **More:** Technical details on Debian 13 Trixie and Kernel 6.12.
- **Bilingual:** Full support for Arabic (RTL) and English.

## Development Standards
- **Style:** Clean, modern Compose components.
- **Naming:** Package name `com.pascalemachalani.linux`.
- **Security:** Do not remove `FLAG_SECURE` without explicit instruction.
- **Localization:** All UI strings must be stored in `strings.xml` and `values-ar/strings.xml`.

## Build Instructions
### 🛠️ Debug Build
```bash
./gradlew assembleDebug
```

### 📦 Signed Release Build
Requires the release keystore and environment variables/parameters for signing:
```bash
./gradlew assembleRelease -Pandroid.injected.signing.store.file=/path/to/keystore ...
```

---
*Context generated on 2026-04-28.*
