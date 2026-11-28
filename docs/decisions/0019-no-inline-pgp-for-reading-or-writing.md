# 0019. No inline PGP, for reading or writing

- **Status:** Accepted
- **Recorded:** 28 November 2026, from the Decisions tab of the requirements, version 1.0
- **Requirements:** [Goals and non-goals](../requirements/requirements.md#goals-and-non-goals), [Message structure](../requirements/requirements.md#message-structure)

## Decision

No inline PGP, for reading or writing.

## Reason

RFC 9787 rules out validating inline signatures, and decrypting inline text would put cleartext into Mail where replies could quote it.
