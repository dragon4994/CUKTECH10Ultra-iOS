# CUKTECH 10 Ultra for iOS

An independent iOS companion app for the CUKTECH 10 Ultra power bank.

## Project status

Early scaffold. Device connectivity, authentication, telemetry, and control are not implemented yet. Do not treat placeholder values as real device readings.

## Build

The project is configured for XcodeGen. GitHub Actions will generate an Xcode project and build it on a macOS runner.

## Security

Never commit Xiaomi credentials, account tokens, device secrets, provisioning profiles, or signing certificates.

## Protocol research

Verify the device's BLE services, authentication exchange, telemetry characteristics, and command semantics against captured device traffic or reliable protocol documentation before implementing them.
