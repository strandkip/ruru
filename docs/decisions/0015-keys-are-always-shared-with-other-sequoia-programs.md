# 0015. Keys are always shared with other Sequoia programs

- **Status:** Accepted
- **Recorded:** 28 November 2026, from the Decisions tab of the requirements, version 1.0
- **Requirements:** [US-9](../requirements/requirements.md#us-9-keys-shared-with-other-openpgp-software)

## Decision

Keys are always shared with other Sequoia programs.

## Reason

sq, and git signing through it, need the same keys, and a switch to stop sharing would mean a second set of storage locations to build and test.
