# 0008. Keychain items are generic password items holding standard OpenPGP data

- **Status:** Accepted
- **Recorded:** 28 November 2026, from the Decisions tab of the requirements, version 1.0
- **Requirements:** [US-8](../requirements/requirements.md#us-8-where-keys-live)

## Decision

Keychain items are generic password items holding standard OpenPGP data.

## Reason

Ed25519, Curve25519 and post-quantum keys have no native keychain key type, and that's how [Apple's own guidance](https://developer.apple.com/documentation/cryptokit/storing-cryptokit-keys-in-the-keychain) stores such keys. Packing keys into X.509 certificates wouldn't help, and Mail would treat the certificates as S/MIME certificates.
