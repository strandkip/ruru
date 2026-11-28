# 0009. Every part uses Sequoia's standard configuration file, never environment variables

- **Status:** Accepted
- **Recorded:** 28 November 2026, from the Decisions tab of the requirements, version 1.0
- **Requirements:** [US-8](../requirements/requirements.md#us-8-where-keys-live)

## Decision

Every part uses Sequoia's standard configuration file, never environment variables.

## Reason

Launch agents don't see the user's environment variables.
