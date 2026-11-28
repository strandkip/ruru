# 0012. The design relies on these MailKit hooks

- **Status:** Accepted
- **Recorded:** 28 November 2026, from the Decisions tab of the requirements, version 1.0
- **Requirements:** [US-2](../requirements/requirements.md#us-2-reading-encrypted-mail), [US-3](../requirements/requirements.md#us-3-encrypted-subject-lines), [US-6](../requirements/requirements.md#us-6-finding-keys-automatically), [US-7](../requirements/requirements.md#us-7-keys-exchanged-through-mail), [Security and privacy requirements](../requirements/requirements.md#security-and-privacy-requirements)

## Decision

The design relies on these MailKit hooks.

## Reason

MailKit lets an extension add headers to outgoing mail, add one banner to a message it decodes, ask Mail to reload visible messages, and block remote content through its security information.
