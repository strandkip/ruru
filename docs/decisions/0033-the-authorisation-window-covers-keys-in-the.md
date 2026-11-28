# 0033. The authorisation window covers keys in the keychain only

- **Status:** Accepted
- **Recorded:** 28 November 2026, from the Decisions tab of the requirements, version 1.0
- **Requirements:** [Usable keys](../requirements/requirements.md#usable-keys)

## Decision

The authorisation window covers keys in the keychain only.

## Reason

Ruru writes only the keychain backend. Soft keys and cards keep the behaviour of Sequoia's own backends, rather than Ruru changing backends it doesn't own.
