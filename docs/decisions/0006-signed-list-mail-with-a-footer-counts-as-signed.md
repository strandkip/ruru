# 0006. Signed list mail with a footer counts as signed only when a setting is on

- **Status:** Accepted
- **Recorded:** 28 November 2026, from the Decisions tab of the requirements, version 1.0
- **Requirements:** [Message structure](../requirements/requirements.md#message-structure)

## Decision

Signed list mail with a footer counts as signed only when a setting is on.

## Reason

The sender controls the List-ID header, so text appended to a signed message would otherwise show as signed.
