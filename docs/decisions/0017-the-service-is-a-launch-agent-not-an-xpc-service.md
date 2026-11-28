# 0017. The service is a launch agent, not an XPC service inside the extension

- **Status:** Accepted
- **Recorded:** 28 November 2026, from the Decisions tab of the requirements, version 1.0
- **Requirements:** [Architecture constraints](../requirements/requirements.md#architecture-constraints)

## Decision

The service is a launch agent, not an XPC service inside the extension.

## Reason

Refreshes, own-key warnings and the key manager need it when Mail isn't running.
