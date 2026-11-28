# 0036. No Autocrypt state is kept for correspondents

- **Status:** Accepted
- **Recorded:** 28 November 2026, from the Decisions tab of the requirements, version 1.0
- **Requirements:** [US-7](../requirements/requirements.md#us-7-keys-exchanged-through-mail)

## Decision

No Autocrypt state is kept for correspondents.

## Reason

Nothing used it: collected keys join the certificate store as unverified, and Choosing a key decides which key is used.
