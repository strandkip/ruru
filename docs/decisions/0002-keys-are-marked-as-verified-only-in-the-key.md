# 0002. Keys are marked as verified only in the key manager, never in Mail

- **Status:** Accepted
- **Recorded:** 28 November 2026, from the Decisions tab of the requirements, version 1.0
- **Requirements:** [US-1](../requirements/requirements.md#us-1-reading-signed-mail)

## Decision

Keys are marked as verified only in the key manager, never in Mail.

## Reason

A message could otherwise vouch for its own sender.
