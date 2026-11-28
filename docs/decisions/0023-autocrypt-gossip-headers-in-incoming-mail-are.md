# 0023. Autocrypt-Gossip headers in incoming mail are ignored

- **Status:** Accepted
- **Recorded:** 28 November 2026, from the Decisions tab of the requirements, version 1.0
- **Requirements:** [US-7](../requirements/requirements.md#us-7-keys-exchanged-through-mail)

## Decision

Autocrypt-Gossip headers in incoming mail are ignored.

## Reason

A gossiped key is vouched for only by a third party, and the sender's own key covers the common case, so collecting gossip adds rules without adding much.
