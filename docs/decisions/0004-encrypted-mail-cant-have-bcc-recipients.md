# 0004. Encrypted mail can't have Bcc recipients

- **Status:** Accepted
- **Recorded:** 28 November 2026, from the Decisions tab of the requirements, version 1.0
- **Requirements:** [US-4](../requirements/requirements.md#us-4-signing-and-encrypting-outgoing-mail)

## Decision

Encrypted mail can't have Bcc recipients.

## Reason

RFC 9787 section 9.4.1 wants each Bcc recipient sent a separate copy, and a Mail extension can't send mail itself, so the user sends those copies.
