# Decision records

Each record gives the reason behind a requirement. The requirements themselves are in [../requirements/requirements.md](../requirements/requirements.md), which governs if a record disagrees with it.

Records 0001 to 0040 come from the Decisions tab of version 1.0 of the requirements. New records take the next number. Numbers are never reused or renumbered: a decision that is reversed keeps its record, with its status changed to Superseded and a link to the record that replaces it.

| Record | Decision | Requirements |
| --- | --- | --- |
| [0001](0001-a-failed-signature-shows-exactly-like-no-signature.md) | A failed signature shows exactly like no signature | [US-1](../requirements/requirements.md#us-1-reading-signed-mail) |
| [0002](0002-keys-are-marked-as-verified-only-in-the-key.md) | Keys are marked as verified only in the key manager, never in Mail | [US-1](../requirements/requirements.md#us-1-reading-signed-mail) |
| [0003](0003-show-signature-problems-exists-off-by-default.md) | Show Signature Problems exists, off by default | [US-1](../requirements/requirements.md#us-1-reading-signed-mail) |
| [0004](0004-encrypted-mail-cant-have-bcc-recipients.md) | Encrypted mail can't have Bcc recipients | [US-4](../requirements/requirements.md#us-4-signing-and-encrypting-outgoing-mail) |
| [0005](0005-replies-to-encrypted-mail-must-be-encrypted-with.md) | Replies to encrypted mail must be encrypted, with no override | [US-5](../requirements/requirements.md#us-5-warnings-before-sending-in-plain-text) |
| [0006](0006-signed-list-mail-with-a-footer-counts-as-signed.md) | Signed list mail with a footer counts as signed only when a setting is on | [Message structure](../requirements/requirements.md#message-structure) |
| [0007](0007-ruru-has-its-own-key-manager.md) | Ruru has its own key manager | [US-10](../requirements/requirements.md#us-10-managing-my-keys) |
| [0008](0008-keychain-items-are-generic-password-items-holding.md) | Keychain items are generic password items holding standard OpenPGP data | [US-8](../requirements/requirements.md#us-8-where-keys-live) |
| [0009](0009-every-part-uses-sequoias-standard-configuration.md) | Every part uses Sequoia's standard configuration file, never environment variables | [US-8](../requirements/requirements.md#us-8-where-keys-live) |
| [0010](0010-secret-keys-default-to-the-macos-keychain.md) | Secret keys default to the macOS keychain | [US-8](../requirements/requirements.md#us-8-where-keys-live) |
| [0011](0011-rfc-9980s-hybrid-algorithms.md) | RFC 9980's hybrid algorithms | [US-12](../requirements/requirements.md#us-12-post-quantum-cryptography) |
| [0012](0012-the-design-relies-on-these-mailkit-hooks.md) | The design relies on these MailKit hooks | [US-2](../requirements/requirements.md#us-2-reading-encrypted-mail), [US-3](../requirements/requirements.md#us-3-encrypted-subject-lines), [US-6](../requirements/requirements.md#us-6-finding-keys-automatically), [US-7](../requirements/requirements.md#us-7-keys-exchanged-through-mail), [Security and privacy requirements](../requirements/requirements.md#security-and-privacy-requirements) |
| [0013](0013-address-checked-keys-are-trusted-by-default.md) | Address-checked keys are trusted by default | [Usable keys](../requirements/requirements.md#usable-keys) |
| [0014](0014-icloud-keychain-sync-is-offered-ticked-when-icloud.md) | iCloud Keychain sync is offered ticked when iCloud Keychain is on | [US-8](../requirements/requirements.md#us-8-where-keys-live) |
| [0015](0015-keys-are-always-shared-with-other-sequoia-programs.md) | Keys are always shared with other Sequoia programs | [US-9](../requirements/requirements.md#us-9-keys-shared-with-other-openpgp-software) |
| [0016](0016-keychain-items-carry-no-openpgp-passphrase.md) | Keychain items carry no OpenPGP passphrase | [US-8](../requirements/requirements.md#us-8-where-keys-live) |
| [0017](0017-the-service-is-a-launch-agent-not-an-xpc-service.md) | The service is a launch agent, not an XPC service inside the extension | [Architecture constraints](../requirements/requirements.md#architecture-constraints) |
| [0018](0018-only-the-extension-is-sandboxed.md) | Only the extension is sandboxed | [Architecture constraints](../requirements/requirements.md#architecture-constraints), [US-9](../requirements/requirements.md#us-9-keys-shared-with-other-openpgp-software) |
| [0019](0019-no-inline-pgp-for-reading-or-writing.md) | No inline PGP, for reading or writing | [Goals and non-goals](../requirements/requirements.md#goals-and-non-goals), [Message structure](../requirements/requirements.md#message-structure) |
| [0020](0020-nothing-is-looked-up-automatically-while-reading.md) | Nothing is looked up automatically while reading | [US-6](../requirements/requirements.md#us-6-finding-keys-automatically) |
| [0021](0021-lookup-sources-are-one-ordered-list-with-wkd-as.md) | Lookup sources are one ordered list, with WKD as one entry | [US-6](../requirements/requirements.md#us-6-finding-keys-automatically) |
| [0022](0022-keys-are-collected-from-all-mail-junk-included.md) | Keys are collected from all mail, junk included | [US-7](../requirements/requirements.md#us-7-keys-exchanged-through-mail) |
| [0023](0023-autocrypt-gossip-headers-in-incoming-mail-are.md) | Autocrypt-Gossip headers in incoming mail are ignored | [US-7](../requirements/requirements.md#us-7-keys-exchanged-through-mail) |
| [0024](0024-one-autocrypt-switch-not-one-for-each-address.md) | One Autocrypt switch, not one for each address | [US-7](../requirements/requirements.md#us-7-keys-exchanged-through-mail) |
| [0025](0025-no-preferred-key.md) | No preferred key | [Usable keys](../requirements/requirements.md#usable-keys) |
| [0026](0026-my-own-keys-are-recognised-automatically-never.md) | My own keys are recognised automatically, never marked by hand | [Usable keys](../requirements/requirements.md#usable-keys) |
| [0027](0027-one-trust-policy-choice-and-keys-that-fail-it-need.md) | One trust-policy choice, and keys that fail it need acknowledging at Send rather than being refused outright | [Usable keys](../requirements/requirements.md#usable-keys) |
| [0028](0028-the-web-of-trust-comes-in-the-second-release.md) | The web of trust comes in the second release | [Usable keys](../requirements/requirements.md#usable-keys) |
| [0029](0029-each-key-is-either-synced-or-kept-to-this-mac.md) | Each key is either synced or kept to this Mac | [US-8](../requirements/requirements.md#us-8-where-keys-live) |
| [0030](0030-one-backup-always-holds-everything-encrypted.md) | One backup always holds everything, encrypted | [US-11](../requirements/requirements.md#us-11-backing-up-and-restoring-my-keys) |
| [0031](0031-post-quantum-encryption-comes-before-post-quantum.md) | Post-quantum encryption comes before post-quantum signing | [US-12](../requirements/requirements.md#us-12-post-quantum-cryptography) |
| [0032](0032-cards-work-on-a-best-effort-basis-and-the-story.md) | Cards work on a best-effort basis, and the story about keeping all my key material on a hardware token is withdrawn | [US-8](../requirements/requirements.md#us-8-where-keys-live) |
| [0033](0033-the-authorisation-window-covers-keys-in-the.md) | The authorisation window covers keys in the keychain only | [Usable keys](../requirements/requirements.md#usable-keys) |
| [0034](0034-my-own-addresses-have-no-expected-set.md) | My own addresses have no expected set | [Usable keys](../requirements/requirements.md#usable-keys) |
| [0035](0035-a-rollover-keeps-the-older-key-in-the-expected-set.md) | A rollover keeps the older key in the expected set | [Usable keys](../requirements/requirements.md#usable-keys) |
| [0036](0036-no-autocrypt-state-is-kept-for-correspondents.md) | No Autocrypt state is kept for correspondents | [US-7](../requirements/requirements.md#us-7-keys-exchanged-through-mail) |
| [0037](0037-setup-has-no-defaults-for-later-keys.md) | Setup has no defaults for later keys | [Setup](../requirements/requirements.md#setup) |
| [0038](0038-the-note-about-an-unencrypted-subject-cant-be.md) | The note about an unencrypted subject can't be dismissed | [User interface](../requirements/requirements.md#user-interface) |
| [0039](0039-the-web-page-and-update-feed-are-at.md) | The web page and update feed are at ruru.strandkip.nl | [Quality, testing and release](../requirements/requirements.md#quality-testing-and-release) |
| [0040](0040-the-apple-developer-account-is-an-individual.md) | The Apple Developer account is an individual enrolment | [Governance](../requirements/project.md#governance) |
