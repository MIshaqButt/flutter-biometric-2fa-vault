# flutter-biometric-2fa-vault

[![CI](https://github.com/MIshaqButt/flutter-biometric-2fa-vault/actions/workflows/ci.yml/badge.svg)](https://github.com/MIshaqButt/flutter-biometric-2fa-vault/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-0EA5E9.svg)](LICENSE)
[![Flutter 3.19+](https://img.shields.io/badge/Flutter-3.19+-02569B.svg)](https://flutter.dev/)
[![Dependencies: Zero](https://img.shields.io/badge/Runtime_Deps-0-10B981.svg)](pubspec.yaml)

Offline **RFC 6238 TOTP 2FA authenticator engine & secret vault** for Flutter with **zero third-party runtime dependencies**, pure-Dart **Base32 + SHA-1 + HMAC-SHA1**, `otpauth://totp` URI parser, and native **Kotlin (`FLAG_SECURE`) & Swift (`isSecureTextEntry`)** screenshot-blocking `MethodChannel` bridges.

> **Day 13/14** of the [Multi-Language Open-Source Shipping Sprint](https://mishaqbutt-portfolio.vercel.app) by [@MIshaqButt](https://github.com/MIshaqButt).

---

## Architecture

```mermaid
flowchart LR
    QR["otpauth://totp URI"] --> V["VaultEntry Model"]
    V --> B32["Pure-Dart Base32 Decoder"]
    B32 --> TOTP["RFC 6238 TOTP Engine<br/>(Pure-Dart SHA-1 + HMAC-SHA1)"]
    TOTP --> UI["2FA Code + Countdown"]
    UI --> SG["NativeScreenGuard<br/>(MethodChannel)"]
    SG --> KT["Android Kotlin<br/>FLAG_SECURE"]
    SG --> SW["iOS Swift<br/>isSecureTextEntry Shield"]
```

---

## Quick Start

```dart
import 'package:flutter_biometric_2fa_vault/flutter_biometric_2fa_vault.dart';

final entry = VaultEntry.fromOtpAuthUri(
  'otpauth://totp/GitHub:MIshaqButt?secret=JBSWY3DPEHPK3PXP&issuer=GitHub',
  id: 'gh-1',
);

final nowSec = DateTime.now().millisecondsSinceEpoch ~/ 1000;
final code = generateTotp(base32Secret: entry.secretBase32, unixSeconds: nowSec);
final remaining = totpSecondsRemaining(nowSec);

// Block screenshots & app-switcher previews
await const NativeScreenGuard().setSecureScreen(true);
```

---

## Run Checks

```bash
flutter pub get
flutter analyze
flutter test
```

Verified against the official **RFC 6238 SHA-1 test vector** (`t=59`, 8 digits -> `94287082`).

## License

MIT © [Muhammad Ishaq Butt](https://mishaqbutt-portfolio.vercel.app)
