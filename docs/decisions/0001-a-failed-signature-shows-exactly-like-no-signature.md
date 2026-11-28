# 0001. A failed signature shows exactly like no signature

- **Status:** Accepted
- **Recorded:** 28 November 2026, from the Decisions tab of the requirements, version 1.0
- **Requirements:** [US-1](../requirements/requirements.md#us-1-reading-signed-mail)

## Decision

A failed signature shows exactly like no signature.

## Reason

Anyone tampering with a message could simply strip the signature, so a louder warning would protect no one (RFC 9787 sections 3.1 and 6.4).
