# 0010. Secret keys default to the macOS keychain

- **Status:** Accepted
- **Recorded:** 28 November 2026, from the Decisions tab of the requirements, version 1.0
- **Requirements:** [US-8](../requirements/requirements.md#us-8-where-keys-live)

## Decision

Secret keys default to the macOS keychain.

## Reason

Only Ruru's signed code can read them, the keychain asks for authorisation itself, and it opens a path to the Secure Enclave, where a signing key can be used but never copied (a stretch goal).
