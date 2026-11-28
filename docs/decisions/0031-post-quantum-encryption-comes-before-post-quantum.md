# 0031. Post-quantum encryption comes before post-quantum signing

- **Status:** Accepted
- **Recorded:** 28 November 2026, from the Decisions tab of the requirements, version 1.0
- **Requirements:** [US-12](../requirements/requirements.md#us-12-post-quantum-cryptography)

## Decision

Post-quantum encryption comes before post-quantum signing.

## Reason

Encrypted mail can be recorded now and decrypted later, while a signature can only be forged once a quantum computer exists. Signing also needs v6+v4 pairs, so GnuPG users can still verify.
