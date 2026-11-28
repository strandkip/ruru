# 0018. Only the extension is sandboxed

- **Status:** Accepted
- **Recorded:** 28 November 2026, from the Decisions tab of the requirements, version 1.0
- **Requirements:** [Architecture constraints](../requirements/requirements.md#architecture-constraints), [US-9](../requirements/requirements.md#us-9-keys-shared-with-other-openpgp-software)

## Decision

Only the extension is sandboxed.

## Reason

The other parts can then use Sequoia's standard locations and reach the same keys as a stock sq.
