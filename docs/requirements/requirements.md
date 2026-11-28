# Ruru — product requirements

Version 1.0, 28 November 2026. Maintainer: Joseph Abley.

> This document began as a Claude Doc with four tabs. Here the Requirements tab is this file, the Project tab is [project.md](project.md), the Cross-checks tab is [cross-checks.md](cross-checks.md), and the Decisions tab is the set of records in [../decisions/](../decisions/README.md). Where the text says "this tab", it means this file. The requirement IDs in bold were added for v1.0, as How to read this document describes.

## Summary

We will build Ruru, which lets macOS Mail sign, verify, encrypt and decrypt OpenPGP mail through a Mail extension. Every part that touches keys or does cryptography will be open source. It will replace GPG Mail on the maintainer's Macs. A team of AI coding agents writes and maintains it under the direction of one human maintainer, who owns releases, the signing identity and security decisions.

Four choices shape everything else:

- **Published interfaces only.** The extension uses Apple's documented MailKit hooks and nothing else: no private frameworks, and no code injected into Mail. We give up what MailKit can't do (see Accepted platform limitations, on the Cross-checks tab) in return for surviving macOS upgrades.
- **Keys live wherever the user chooses.** Ruru reaches keys only through Sequoia, so where they live is the user's Sequoia configuration. Secret keys default to the macOS keychain, through an open-source backend the Ruru team writes; an OpenPGP card such as a YubiKey works too, on a best-effort basis (US-8).
- **Sequoia, not GnuPG.** Sequoia does the cryptography, and its keystore and certificate store are the only way any part of Ruru reaches keys. Other software built on Sequoia can reach the same keys the same way.
- **RFC 9787 throughout.** The IETF's guidance for mail programs decides how messages are composed and how their protection is shown (see Message structure, and the conformance table on the Cross-checks tab).

The first release is everything needed to replace GPG Mail day to day and to meet RFC 9787, except where the conformance table on the Cross-checks tab names a later release. The command-line tool and WKD export come in the second (see Releases, under How to read this document).

## How to read this document

Everything on this tab is a requirement unless this section says otherwise. The other tabs are for reference. Project holds Background, which explains why Ruru exists, and Governance, Project organisation, and Licensing and costs, which bind how the work is run, not what the software does. Cross-checks restates requirements from this tab against RFC 9787 and against what Mail allows; if it disagrees with this tab, this tab governs, and the disagreement is flagged for the maintainer. Decisions gives the reasons behind requirements, which stay beside a requirement only where they change how it reads; if a reason there disagrees with this tab, this tab governs, as for Cross-checks.

- **Binding:** Goals and non-goals, Platform targets, Architecture constraints, the user stories and the criteria under them, Usable keys, Settings, Failure behaviour, Setup, Accessibility and languages, User interface, Message structure, Security and privacy requirements, and Quality, testing and release. A number marked "proposed" is a target that the functional specification may change, giving its reason.
- **Stretch goals** aren't designed or built yet. The functional specification makes sure nothing in it rules them out.
- **Requirement IDs:** when this document moves to Git as v1.0, each criterion gets an ID from its story and position, such as US-4.3, and the other binding sections get prefixes: GN (Goals and non-goals), PT (Platform targets), AC (Architecture constraints), UK (Usable keys), SET (Settings), FB (Failure behaviour), SU (Setup), AL (Accessibility and languages), UI (User interface), MS (Message structure), SEC (Security and privacy requirements), QA (Quality, testing and release) and ET (Early tests). The functional specification cites these IDs. From v1.0 they are never renumbered, and a withdrawn requirement leaves a gap. Until then, stories may be merged and renumbered.
- **Terms** are defined in the Glossary.
- **Conflicts:** Security and privacy requirements win over Architecture constraints, which win over the user stories. The functional specification flags every conflict it finds, rather than resolving it quietly.
- **Open questions** don't block the functional specification. Where one matters, the specification leaves a named placeholder. Where this document is silent, the specification decides, gives its reason, and lists the decision for the maintainer's review.
- **Wording:** "must" adds no weight. Every criterion states what the software does, and all of them are required.

**Releases.** Each requirement belongs to one release:

| Release | Contents | Why |
| --- | --- | --- |
| First | US-1 to US-11 and US-15 to US-17, apart from items marked as second release; and every binding section that isn't a story | Reading, writing, trust, lookups, keys in mail, the keychain (cards on a best-effort basis), sharing with sq, Autocrypt, header protection, sync, backups, uninstalling and diagnostics |
| Second | US-13 (WKD export), US-14 (command-line tool), the items in US-10 marked as second release, and the web of trust (Usable keys) | Useful, but not needed to use Mail safely. Until then, sq shares the keys for command-line use (US-9) |
| When Sequoia is ready | US-12's first step: post-quantum encryption, and reading post-quantum mail. Its second step, post-quantum signing, follows in a later release | It waits for a Sequoia release that includes RFC 9980 |
| Stretch | The stretch goals under Goals and non-goals | Not built yet; nothing may rule them out |

## Goals and non-goals

**GN-1** Ruru succeeds when the maintainer can read and write signed and encrypted PGP/MIME mail in Mail every day, without crashes, across macOS upgrades.

**Goals**

1. **GN-2** Verify, decrypt, sign and encrypt PGP/MIME messages in Mail on the target macOS releases.
2. **GN-3** Comply with the standards: PGP/MIME as defined in [RFC 3156](https://www.rfc-editor.org/rfc/rfc3156), and OpenPGP as defined in RFC 9580, while staying interoperable with RFC 4880 keys and messages. Output formats follow what each recipient's key says it supports, so GnuPG users can still read the mail. LibrePGP's v5 keys and messages, which newer GnuPG versions can create, are not RFC 9580 and are not supported. Align fully with RFC 9787's guidance for mail programs (see the conformance table on the Cross-checks tab).
3. **GN-4** Support post-quantum OpenPGP as defined in RFC 9980 (US-12).
4. **GN-5** Survive macOS upgrades by using only Apple's published interfaces.
5. **GN-6** Reach keys only through Sequoia, so that the user decides where they live, with the macOS keychain as the default for secret keys (US-8).
6. **GN-7** Never crash Mail, and never leak message content to logs or third parties.
7. **GN-8** Be maintainable by AI agents working to one human maintainer, as Governance, on the Project tab, describes.
8. **GN-9** Publish every component that touches keys or does cryptography as open source (see Licensing and costs, on the Project tab).

**Stretch goal**

- **GN-10** Support macOS 15 Sequoia from 15.5, which is as far as manta, the maintainer's 2018 Mac mini, can go (see Platform targets).
- **GN-11** A documented path for leaving GnuPG using Sequoia's own tools, including trust settings if Sequoia provides a way.
- **GN-12** Keep a signing key in the Secure Enclave, where it can be used but never copied.
- **GN-13** Warn when keys I use often are about to expire or have been revoked. Warnings about my own keys are a requirement (US-10).
- **GN-14** Polish for hardware tokens such as a YubiKey, in a later release: asking for a card that's out, setting a card up in Setup, and managing cards from the key manager, for example moving keys onto them or changing PINs. Until then, cards work on a best-effort basis (US-8).
- **GN-15** Find keys in the DNS through OPENPGPKEY records (RFC 7929) when DNSSEC validates them.

**Non-goals**

- **GN-16** S/MIME. Mail already supports it, and the extension leaves S/MIME messages alone. For an address with a usable PGP key of mine, Mail's sign and encrypt buttons drive PGP; for other addresses, Mail's S/MIME works as before, and the Send checks apply only to PGP mail (early test 24).
- **GN-17** Mail on iOS or iPadOS. MailKit is macOS-only.
- **GN-18** Reading or writing any key format other than standard OpenPGP data, such as GnuPG's keyrings or trust database. Keys move out of GnuPG through GnuPG's own export (Setup).
- **GN-19** Encrypted drafts, and setting the sign and encrypt buttons automatically. MailKit doesn't allow either (see Accepted platform limitations, on the Cross-checks tab).
- **GN-20** Generating, revoking or certifying keys inside Mail. That belongs in the key manager.
- **GN-21** Inline PGP, for reading or writing (see Message structure).

## Platform targets

**PT-1** The latest releases are macOS 27 Golden Gate on Apple silicon and macOS 26 Tahoe on Intel. Neither runs on manta, the maintainer's 2018 Mac mini, which stops at macOS 15 Sequoia.

| ID | Hardware | Latest macOS it runs | Role |
| --- | --- | --- | --- |
| **PT-2** | Apple silicon Macs | macOS 27 Golden Gate ([Apple silicon only](https://www.macrumors.com/2026/09/14/apple-releases-macos-golden-gate/)) | Primary target |
| **PT-3** | Intel Macs from 2019–2020: MacBook Pro 16-inch 2019, MacBook Pro 13-inch 2020 with four ports, iMac 2020, Mac Pro 2019 | macOS 26 Tahoe, the last Intel release ([compatible Macs](https://www.macrumors.com/2025/06/09/macos-tahoe-compatible-macs/)) | Target, best effort (see below) |
| **PT-4** | manta, Mac mini 2018 (Intel, T2) | macOS 15 Sequoia ([Tahoe drops it](https://heise.de/-10438678)) | Stretch goal, from macOS 15.5 |

**PT-5** One universal binary (arm64 and x86\_64) serves all of them. Supported now: macOS 26 and 27 on Apple silicon, and macOS 26 on Intel, best effort. Ruru supports the current macOS release and the one before it. When a new release ships, the oldest is dropped at Ruru's next release, announced in advance. macOS 26 is the last Intel release, so Intel support ends when it is dropped. The universal binary's minimum is the oldest supported release.

**PT-6** **Stretch goal:** also support macOS 15 Sequoia from 15.5, so that manta stays usable without buying a new Mac. It's the one exception to the support rule above, and it goes ahead only if Mail's extension support on 15.5 has the hooks Ruru needs and is stable enough there. The functional specification lists any gaps it finds. The universal binary's minimum would then be 15.5. GPGTools report that Mail extensions are much less stable before 15.5 ([known issues](https://gpgtools.org/sonoma)).

**PT-7** Intel on macOS 26 is best effort, because there's no Intel Mac running it to test on: Apple silicon can't run Intel macOS in a virtual machine, and manta tests Intel only on macOS 15. The universal build still includes Intel, bugs reported on Intel with macOS 26 are fixed when they can be reproduced, and the release notes say that combination is untested.

## Architecture constraints

**AC-1** Ruru ships as five parts, all in one app bundle: a sandboxed Mail extension, Ruru for Mail; a separate service that does all parsing and cryptography; a signed build of Sequoia's keystore server carrying the keychain backend; a key manager app, Ruru Keys; and, from the second release, a command-line tool, ruru. All of them reach keys only through Sequoia's keystore and certificate store, which keep keys wherever the user chooses. By default, secret keys are in the macOS keychain.

**AC-2** The diagram shows the components and what calls what.

```mermaid
---
title: Every part of Ruru reaches keys through Sequoia
---
flowchart LR
  mail["<b>Mail (Apple)</b><br/>Hands every message to the extension<br/>Asks it to encode outgoing mail"]
  ext["<b>Ruru for Mail</b><br/>Sandboxed MailKit extension<br/>Returns non-PGP mail at once<br/>Marks recipients; checks every message at Send"]
  svc["<b>Service</b><br/>Launch agent, over XPC<br/>Parses MIME and OpenPGP<br/>Signs, verifies, encrypts, decrypts; fetches keys<br/>If it crashes, Mail doesn't"]
  src["<b>Key sources</b><br/>Web Key Directory<br/>Keyservers<br/>Autocrypt headers in mail"]
  other["<b>Other programs</b><br/>ruru, the command-line tool<br/>sq and other tools built on Sequoia"]
  km["<b>Ruru Keys</b><br/>The key manager, same team<br/>Makes and imports keys<br/>Sets trust, revokes keys"]
  ks["<b>Sequoia keystore and certificate store</b><br/>With the keychain backend Ruru writes<br/>The only way to keys"]
  where["<b>Where keys live</b><br/>The user's choice of backend<br/>Secret: keychain by default, or soft keys<br/>Public: cert-d"]
  mail -- MailKit --> ext
  ext -- XPC --> svc
  svc -- HTTPS lookups --> src
  svc -- keys, trust --> ks
  km -- manages --> ks
  other -- keystore IPC --> ks
  ks -- reads, writes --> where
```

**AC-3** Mail calls only the extension. The extension hands anything PGP to the service, so a parser crash ends the service, not Mail.

| ID | Part | Written in | How it runs | Sandboxed | Talks to |
| --- | --- | --- | --- | --- | --- |
| **AC-4** | Mail extension | Swift | Started by Mail | Yes, as MailKit requires: the app group only, no network, no files | Only the service, over XPC |
| **AC-5** | Service | A Swift host around the Rust core | A launch agent in the bundle, started by launchd on demand and on a schedule for refreshes and own-key checks (US-6, US-10) | No | The keystore server, the certificate store and the network. It accepts XPC connections only from code signed with Ruru's team ID |
| **AC-6** | Keystore server | Rust: Sequoia's server with Ruru's keychain backend | A login item, always running (US-9) | No | The keychain, cards and any Sequoia client |
| **AC-7** | Key manager | Swift, on the Rust core | An ordinary app | No | The keystore server, the certificate store, the service, and the update server for Sparkle's update checks |
| **AC-8** | Command-line tool | Rust, on the Rust core | Run by the user | No | The keystore server, the certificate store and the app group's settings (early test 15) |

**AC-9** The service is a launch agent, which the sandboxed extension reaches through a name that starts with the app group's identifier (early test 16). Only the extension is sandboxed. Every part uses the hardened runtime and is signed and notarised. The service and the keystore server are separate processes, so a parser bug in the service can never reach long-term key material.

**AC-10** The Rust core is one crate of Ruru's own, under the ISC licence. It wraps Sequoia, its certificate store, its keystore client and its web-of-trust code, and also does MIME parsing, so all untrusted input is handled in Rust. Swift reaches it through a small C interface, whose operations the functional specification defines.

**AC-11** **State.** Everything Ruru keeps lives in one of these places, and nowhere else:

| ID | What | Where | Why |
| --- | --- | --- | --- |
| **AC-12** | Keys, trust and verified marks | Sequoia's keystore and certificate store, wherever the user has configured them | As US-8 and US-9 describe |
| **AC-13** | Where each key came from: source, message and date | The certificate store, recorded the way sq records a key's source: a certification by a local key standing for that source | Other Sequoia tools see it, and it maps onto the trust levels: address-checked means certified by a WKD or address-checking keyserver source |
| **AC-14** | Per-correspondent memory: the key last used, the expected set, the history of key changes, which version of my key each was sent, whether I've written to them, and my own From addresses | A small correspondence store in the app group container, written only by the service | Addresses and fingerprints only, never message content or subjects |
| **AC-15** | Settings with no addresses in them | The app group's preferences | Everything about correspondents is kept in the correspondence store, so preferences hold no addresses |
| **AC-16** | Recent error codes for diagnostics | A small rolling file for each process in the app group container, the last 1,000 (proposed) | Codes and times only, so diagnostics survive a crash |
| **AC-17** | Revocation certificates for my keys | A directory of their own beside the certificate store, readable only by the user | Never merged into the certificate store, which would revoke the key |
| **AC-18** | Setup progress and the backup reminder | The key manager's own preferences | Nothing about correspondents |

- **AC-19** Correspondents' entries unused for two years are dropped (proposed). Dropping entries, and the key manager's Clear, never touch my own addresses and settings.
- **AC-20** The key manager shows how many entries the correspondence store holds, and can clear it.
- **AC-21** The correspondence store is exported only in a backup (US-11). Copy Diagnostics reports only counts from it.
- **AC-22** macOS 15's protection of app group containers keeps other apps out of it.

* **AC-23** **Public APIs only**. Only documented, public APIs from Apple's current SDK, such as MailKit, Security, LocalAuthentication, ServiceManagement (for the background items), UserNotifications, UniformTypeIdentifiers (for key files), AppKit, SwiftUI, Foundation (including XPC) and Network. No private frameworks or symbols, no method swizzling or code injection, and no reading Mail's own files or preferences. A CI check fails the build if the binaries link anything outside the public SDK. Apple can still break MailKit itself; GPGTools report that it happened in Tahoe.
* **AC-24** **Swift** for the Mail extension and every user interface; Rust for everything that touches OpenPGP data, MIME or Sequoia, through the Rust core. Rust code reaches Apple frameworks only through maintained public bindings, and only where a Rust process needs them: for example, the keystore server's use of Security and LocalAuthentication, and its PIN and passphrase prompts. Only the keystore server touches the keychain.
* **AC-25** **No cryptography of our own.** This is a hard requirement. No code the Ruru team writes implements a cryptographic algorithm, random number generation, key generation, or OpenPGP itself: packets, signatures, encryption and key handling all come from Sequoia and the libraries it uses. Two outside exceptions don't come through Sequoia: Apple's Security framework, for the keychain, and Sparkle's own check of the signatures on updates. Neither is Ruru's own code. The functional specification chooses Sequoia's cryptographic backend in a decision record: one Sequoia supports on macOS on Intel and Apple silicon, covering RFC 9980 when US-12 needs it, under a licence that Licensing and costs allows. Ruru's own code covers MIME structure, header protection, storage glue and the user interface. If a library lacks something Ruru needs, the Ruru team waits for it or asks for it upstream, and never writes its own. Review rejects any change that adds such code.
* **AC-26** **A fast path.** The extension searches the whole raw message, ignoring case, for a fixed list of strings: application/pgp-encrypted, application/pgp-signature, application/pgp-keys, and an Autocrypt: header line. Any hit sends the message to the service; no hit returns it untouched. A message that merely mentions one of the strings costs one trip to the service, which returns it unchanged. Inline PGP markers aren't searched for, since inline PGP isn't supported.
* **AC-27** **Crash containment.** If the service crashes or times out, the extension returns the original message unchanged, with the banner Failure behaviour describes, and launchd starts the service again on the next request. Nothing is ever thrown across the XPC boundary.
* **AC-28** **Load.** The service works on up to 8 messages at once, with up to 64 more waiting (both proposed). A slow message never holds up the others. Encodes at Send go to the front of the line, ahead of waiting decodes. A decode that arrives when the line is full fails open, as when the service isn't answering (Failure behaviour, Reading 1): the message shows as it would without the extension, with a banner offering Retry. An encode never fails open: if it can't be done within the Send deadline, Mail refuses to send and says why (Failure behaviour).
* **AC-29** **One team.** All Ruru's signed parts share an app group whose identifier starts with Ruru's team ID, as macOS 15 requires for access without a prompt; only the keystore needs the keychain access group.
* **AC-30** **No GnuPG.** No gpg-agent and no pinentry: authorisation works as Usable keys describes.

## User stories and requirements

Each story is the maintainer's, lightly edited. Where stories were merged, each original story line is kept. The criteria under them are requirements (see How to read this document).

### Usable keys

**UK-1** A "usable" key passes the fixed rules below. A key that fails the trust policy is still usable, once I acknowledge it at Send (US-4). Ruru ships a default policy, built on Sequoia's own policy and web-of-trust machinery, and the user can change it.

**Fixed rules, for every key:**

- **UK-2** Not expired or revoked when used, or, when checking a signature, when the signature was made. My own expired or revoked keys still decrypt old mail (US-2).
- **UK-3** Revocations apply as RFC 9580 describes: a key revoked as compromised invalidates all its signatures, and one revoked as superseded or retired invalidates only signatures made after the revocation.
- **UK-4** A key or subkey capable of the operation: signing or encryption.
- **UK-5** Algorithms and signatures that Sequoia's standard policy accepts. It applies RFC 9580's rules, including the date cut-offs for SHA-1, and allows the legacy Ed25519 and X25519 forms in v4 keys. The user's stricter floor applies on top. RFC 9980's algorithms count once they are supported (US-12).
- **UK-6** A user ID matching the address: the From address for my own keys and for signatures I check, the recipient's address for keys I encrypt to. Addresses are compared without display names, ignoring case, with internationalised domain names in one normal form. A message with more than one From address never shows as signed.
- **UK-7** For signing and decrypting, and for the sign and encrypt buttons, secret key material the keystore can reach right now.

**UK-8** **Trust levels, for other people's keys.** Each level belongs to a key together with one of its addresses, the way sq's links work.

- **UK-9** **Verified.** I've marked the key as verified, or certified it with my own key. From the second release, with the web of trust on, a path from introducers I've named counts too.
- **UK-10** **Address-checked.** The key came from the address's own domain through WKD, or from a keyserver that checks addresses, such as keys.openpgp.org. Someone who controls that mailbox published it, which says nothing about who they are.
- **UK-11** **Unverified.** The key came from anywhere else, such as Autocrypt headers, keys attached to mail or other keyservers.
- **UK-12** Verifying a key verifies the addresses it carries at that moment, and the key manager lists them as I confirm. An address that appears on the key later starts unverified, even on a verified key, and gets its own level. Merging an update into a held key never widens its trust: new user IDs start unverified. A held key that is later found through WKD, or on a keyserver that checks addresses, becomes address-checked for that address.
- **UK-13** **My own keys** count as verified for their own addresses, so my signatures show as signed and copies in Sent read back properly. A key is mine when the keystore can reach its secret key material.

**The trust policy, set by me:**

- **UK-14** The trust policy is one choice: address-checked or better (the default), or verified only. From the second release, the web of trust adds a third: keys reached through introducers I name, with the number of certifications or trust depth I set, starting from Sequoia's defaults.
- **UK-15** A key that fails the policy is allowed, but Send refuses until I acknowledge it for that message (US-4).
- **UK-16** A stricter algorithm floor than the standards set, for example refusing RSA keys under 3072 bits, or preferring post-quantum keys where they exist.
- **UK-17** The same policy decides whether a signature counts. Only a signature from a trusted key with a user ID matching the From address shows as signed (RFC 9787 section 6.4).
- **UK-18** Verifying a key, accepting a change, naming introducers, and changing any setting that decides what shows as signed or trusted, or that turns off a Send check, happen only in the key manager, and each needs the login password or Touch ID. Those settings are the trust policy, the stricter algorithm floor, signed list mail with a footer, the lookup sources (a source that checks addresses makes keys address-checked), Warn at Send when encryption is possible but off, and any lengthening of the authorisation window. Restoring settings from a backup needs it too.

**UK-19** **Key changes.** The correspondence store keeps an expected set of keys for each other person's address I correspond with. My own addresses have none, since my own keys are recognised by their secret keys (Trust levels). The set starts the first time I encrypt to that address, or verify or accept a key for it. After that, a key joins the set only when I verify or accept it, through a rollover, or when it signs a message alongside a key already in the set, as the two keys of a v6+v4 pair do (US-12). A key change is a key outside the set becoming the chosen key for an address, or signing mail from it, whatever its trust level. Before an address has an expected set, nothing counts as a change, and Choosing a key decides which key is used.

- **UK-20** **When reading,** a signature from a key outside the set never shows as signed while the address has a set. A message with several signatures shows as signed if one valid signature comes from a trusted key in the set. Otherwise, a valid signature from a key outside the set brings a banner saying the sender's key has changed, whose action opens the key manager at the old and new keys. A signature from an untrusted key in the set brings the untrusted-key banner instead (US-1).
- **UK-21** **When composing,** the recipient is marked, and the key counts as untrusted at Send (US-4). An acknowledgement in the compose panel covers that one message only.
- **UK-22** **A change ends** when I verify the new key, by marking or certifying it or through the web of trust, or accept the change in the key manager, which shows the old and new fingerprints side by side. Accepting adds the new key to the set at its own trust level, without verifying it, and the old key stays in the set. It ends the key-change warning, but if the key is otherwise untrusted, the untrusted-key refusal at Send still applies until I acknowledge it. Picking a key in the compose panel covers that one message only; accepting happens in the key manager.
- **UK-23** **A rollover isn't a key change.** A newer key certified by a key in the set joins the set with that key's trust level, for the addresses both carry, and the older key stays in the set. A key revoked as compromised passes nothing on.
- **UK-24** **Old mail arriving late.** A signature made before an address's set started raises no key-change warning and no change record, whichever key made it. Its key doesn't join the set, so the signature shows as signed only if that key is already in the set. Keys collected from mail are dated by the signature's creation time, or by the Date header for unsigned mail.

**UK-25** **Choosing a key.** When several usable keys suit one recipient's address, rollovers apply first, so a successor stands in for its predecessor at the predecessor's trust level. Then:

1. **UK-26** The key with the highest trust level: verified, then address-checked, then unverified.
2. **UK-27** Within a level, a key in the expected set for that address, the newest first.
3. **UK-28** Within a level that has no key in the expected set, the newest key.

- **UK-29** Each recipient gets one key. The message is encrypted to that key's valid post-quantum encryption subkeys if it has any, and otherwise to all its valid encryption subkeys.
- **UK-30** My own signing key is chosen without trust levels: my post-quantum pair (US-12) if I have one, or else the newest usable key.
- **UK-31** In compose, each recipient's marking shows the trust level of the chosen key. The compose panel lists the candidate keys if several share the top level and none has been used before, or whenever I ask. Picking one there covers that message only. If I don't pick, the rules above choose, so listing candidates never blocks Send.

**UK-32** **Authorisation.** Using a secret key needs whatever its storage requires: the login password or Touch ID for the keychain, its passphrase for the soft-key store, or a card's PIN.

- **UK-33** How long one authorisation lasts is one setting for every key in the keychain: every use, 10 minutes (the default), 60 minutes, or until I step away. The key manager passes it to the keystore server through the keychain interface (US-8). Keys in the soft-key store ask for their passphrase, and stay unlocked, as Sequoia's soft-key backend decides, and cards as US-8 says; the user guide describes both.
- **UK-34** Screen lock, the screen saver starting, sleep and switching users end every window. "Until I step away" means until one of these happens.
- **UK-35** One authorisation covers one key over one connection to the keystore server (early test 17). The service keeps one long-lived connection, so all of Mail's use shares one window. The key manager, each run of the command-line tool and any other program each have their own window, and prompt separately.
- **UK-36** The keystore server holds an unlocked key in protected memory for the window and wipes it afterwards.

### US-1 Reading signed mail

*As a user, I want to be able to identify when messages I receive have been signed with PGP.*

*As a user, I want to be able to tell when a PGP signature on an inbound message has failed to validate.*

- **US-1.1** A message whose top-level structure is a valid PGP/MIME `multipart/signed` part, signed by a trusted key with a user ID matching the From address, shows in Mail as signed, with the signer's address. A signed message inside a PGP/MIME encrypted message shows as both encrypted and signed. Every other structure is handled as Message structure describes. When a message protects its headers (US-3), signatures are checked against the protected From. If it differs from the outer From, the message isn't shown as signed, and a banner says the addresses differ.
- **US-1.2** The signature details show the key fingerprint, the matching user ID, the key's trust level, where the key came from and when the signature was made.
- **US-1.3** A message whose signature fails shows exactly like an unsigned message, never as more dangerous (RFC 9787 sections 3.1 and 6.4). A signed and encrypted message whose signature fails shows as encrypted but not signed.
- **US-1.4** With Show Signature Problems turned on (off by default), a banner gives the reason: bad signature, key expired or revoked, an obsolete algorithm such as SHA-1 or MD5, or a key that doesn't match the From address. It does the same for a failed signature on a part inside an unsigned message.
- **US-1.5** A valid signature from a key that isn't trusted shows as unsigned (section 6.4), with a banner saying so. Its Verify button opens the key manager at that key, with the fingerprint laid out for comparison with one obtained another way, such as in person or by phone. Keys are marked as verified only in the key manager, never in Mail. A signature from a changed key gets the key-change banner instead (Usable keys).
- **US-1.6** Checking signatures never prompts, since it needs only public keys.

### US-2 Reading encrypted mail

*As a user, I want to read encrypted mail sent to me.*

*As a user, I want to be told whether a message I received was encrypted, and told so only if all of it was.*

- **US-2.1** A message whose whole body is a PGP/MIME `multipart/encrypted` part, encrypted to one of my keys, is decrypted and shown with Mail's encrypted status. An encrypted part inside an unencrypted message is handled as Message structure describes: the message shows as not encrypted, and the part is attached as a separate message.
- **US-2.2** Handles the RFC 9580 encryption formats, with and without AEAD, and RFC 9980's ML-KEM-768+X25519 (US-12).
- **US-2.3** Decoding never waits for a prompt, because Mail decodes messages while it syncs, not only when one is opened. Before trying a secret key, the service asks the keystore whether that key is already unlocked, and never makes a call that could prompt (early test 20).
- **US-2.4** If no key that can decrypt the message is unlocked, the message comes back as a placeholder, a short body saying the message is encrypted and pointing to the banner above: to its Decrypt button when it has one, and otherwise to its reason. Decrypt brings up the macOS prompt. Mail then redisplays the visible messages, and everything that key can decrypt opens without asking again while the authorisation lasts. If Mail still shows the placeholder for a message decoded earlier, choosing Decrypt again redisplays it, without a prompt while the authorisation lasts (early test 21).
- **US-2.5** Decrypted session keys are kept in the service's memory only, as long as the authorisation lasts. With every use, a decrypted message's session key lasts until an event that ends every window (Usable keys), so Mail can redisplay that one message. Those events clear every session key.
- **US-2.6** A message encrypted to an anonymous recipient is tried against each of my secret keys. My expired or revoked keys still decrypt old mail (RFC 9787 section 9.2).
- **US-2.7** If none of my keys can decrypt it, the banner says so and lists the key fingerprints it was encrypted to. An encrypted message the extension can't read, such as one in LibrePGP's formats, shows the placeholder with the reason. Archived LibrePGP mail stays unreadable here, and the user guide says to read it with GnuPG.
- **US-2.8** When the subject travelled unencrypted, a banner says so (User interface).
- **US-2.9** The signature inside is checked as US-1 describes.
- **US-2.10** Ruru's own components never write decrypted content to disk.

### US-3 Encrypted subject lines

*As a user, I want to read encrypted subject lines (protected headers).*

- **US-3.1** Reads messages that protect their headers as [RFC 9788](https://www.rfc-editor.org/rfc/rfc9788.html) describes. RFC 9788 covers PGP/MIME as well as S/MIME, though it concentrates on S/MIME; Ruru reads it for PGP/MIME only.
- **US-3.2** When a message's encrypted part carries the real subject, the message view shows that rather than the placeholder outside, which is usually `[...]`. Mail's message list may still show the placeholder, because the list comes from the outer headers (early test 6).
- **US-3.3** Headers count as confidential only when the sender marked them as encrypted (`hp="cipher"`), since encryption can be added in transit.
- **US-3.4** Every outgoing signed or encrypted message protects its headers too, and encrypted ones show `[...]` as the outer subject (RFC 9787 section 5.1, early test 5). Encrypted mail follows RFC 9788's default policy: only the subject is replaced outside, and every protected header is copied inside. A reply to such a message uses the protected subject wherever Mail allows it (early test 6).

### US-4 Signing and encrypting outgoing mail

*As a user, I want the option of signing an outgoing message with PGP.*

*As a user, I want the option of encrypting an outgoing message with PGP.*

*As a user, I want the option of encrypting to a public key that I don't trust, but I also want to be warned that I don't trust a key before a message is sent.*

- **US-4.1** Mail's sign button is available whenever Sequoia's keystore holds a usable secret key for the From address. The encrypt button also needs a usable key for every recipient in To and Cc, and addresses without one are marked as they're typed. Otherwise each button is unavailable, with the reason. Keys are chosen as Usable keys describes, and the extension asks the service afresh for every recipient marking and at Send.
- **US-4.2** Signed messages are PGP/MIME `multipart/signed`, and encrypted ones `multipart/encrypted`, with the signature inside the encryption (RFC 9787 section 5.2). Encrypting always signs, so there are only three choices: unprotected, signed, or signed and encrypted (section 5.3). If encryption is on and Mail's sign button is off, the compose panel says the message will still be signed.
- **US-4.3** Every encrypted message is also encrypted to every usable key of mine that matches the From address, so the copy in Sent stays readable.
- **US-4.4** Encrypted messages can't have Bcc recipients: Mail refuses to send, and suggests sending each Bcc recipient a message of their own (section 9.4.1).
- **US-4.5** Expired or revoked keys are never used, and keys are checked again at Send (Failure behaviour).
- **US-4.6** Encrypting to an untrusted key is allowed. Recipients with untrusted or changed keys are marked as they're typed. At Send, Mail refuses to send and names them, unless I've acknowledged those keys for this message in the compose panel. There's no dialog at Send: after a refusal, I acknowledge the keys in the compose panel and press Send again.
- **US-4.7** To stop the untrusted-key warning for good, I mark the key as verified in the key manager. Accepting a key change there ends only the key-change warning (Usable keys).

### US-5 Warnings before sending in plain text

*As a user, I want to be warned before I send in plain text to someone whose key I hold, or reply in plain text to an encrypted message.*

- **US-5.1** At Send, if encryption is off but would succeed (every To and Cc recipient has a trusted key, there are no Bcc recipients, and my signing key is in reach), Mail refuses to send and says encryption is possible. Send Unencrypted in the compose panel overrides this for one message, and a setting turns the check off.
- **US-5.2** A reply to, or forward of, a message that was encrypted with OpenPGP, in whole or in part, must itself be encrypted, with no override (RFC 9787 sections 5.4 and 6.2.2.1). To write to someone without a key, I start a new message. This depends on MailKit saying that the original was encrypted (early test 3).
- **US-5.3** If encryption is on but some recipients have no key, Mail refuses to send and names them. I then remove them or turn encryption off (section 9.6).

### US-6 Finding keys automatically

*As a user, I want public keys to be retrieved automatically when possible, for use in validating signatures or encrypting mail that I send.*

- **US-6.1** When sending, a recipient with no trusted key in the certificate store is looked up as soon as the address is complete in To or Cc, through my ordered list of lookup sources (Settings). By default that's the recipient domain's Web Key Directory ([WKD draft](https://datatracker.ietf.org/doc/draft-koch-openpgp-webkey-service/)), then keys.openpgp.org. Sources are tried in order or all at once, and an in-order lookup stops at the first source that returns a usable key with a matching user ID. The setting says that this reveals each typed address to its domain and to those keyservers.
- **US-6.2** When reading, nothing is looked up automatically, because a lookup in the sender's WKD would tell the sender the message was opened. A signed message whose key isn't held shows a banner whose Look up button uses the same sources. Keys carried in the message itself are used without a lookup.
- **US-6.3** When checking a signature, the lookup uses the signature's issuer fingerprint as well as the From address.
- **US-6.4** A lookup never holds up the display of a message. When a key arrives, changes or is verified, a setting changes, or the Mac is unlocked, the messages concerned are checked again, and Mail is asked to reload the visible ones ([MEExtensionManager](https://developer.apple.com/documentation/mailkit/meextensionmanager)).
- **US-6.5** Fetched keys go into the certificate store with their source and fetch time, and are never marked as verified automatically. Every public key except my own is refreshed by fingerprint, from the keyservers in my lookup sources, and from WKD where that was its source, to pick up revocations and expiry. Each key has its own random schedule (proposed: about weekly), so no single refresh reveals the whole list of correspondents.
- **US-6.6** Settings turn lookups when sending and refreshing on or off. Both are on by default.
- **US-6.7** Lookups use HTTPS only, through the network backend of Sequoia's certificate store, which already speaks WKD and HKPS. They follow the system's proxy settings and never fall back to HTTP. Each source has a timeout (proposed: 10 seconds). A source that fails is backed off (proposed: from 1 hour, doubling up to a day), and a failed lookup for an address is cached (proposed: 1 hour).

### US-7 Keys exchanged through mail

*As a user, I want my outgoing mail to carry an Autocrypt header, so that other people's mail programs can find my key.*

*As a user, I want a key that a correspondent sends me in mail to be picked up automatically and treated as unverified.*

**Sending**

- **US-7.1** Mail sent from an address with a usable key of mine carries an Autocrypt header, as [Autocrypt Level 1](https://autocrypt.org/level1.html) specifies, with a minimal key: the primary key of my signing key for that address (Choosing a key), the user ID for that address and the current classical encryption subkey, which Autocrypt Level 1 peers can use. A setting turns the header off. In signed or encrypted mail, the header is also protected inside the message, as RFC 9788 describes (RFC 9787 section 8.2.3.2).
- **US-7.2** Every signed or encrypted message carries my public key as a part inside the protection, unless every To and Cc recipient has already been sent its current version, with the same subkeys and self-signatures, whatever the Autocrypt setting (section 8.2.3). The correspondence store records the version each address was sent.
- **US-7.3** Encrypted messages to several people carry the other recipients' keys as Autocrypt-Gossip headers inside the encryption, not as key parts.
- **US-7.4** Autocrypt v2 is revisited when it's published.

**Receiving**

- **US-7.5** Updates to a key already held merge automatically: new subkeys, later expiry dates and revocations, since the primary key already held signs them.
- **US-7.6** A new key with a user ID matching the From address is collected as unverified, whether it came as an attached `application/pgp-keys` part, in an Autocrypt header or inside the encryption. Its source, message and date are recorded. It never joins an address's expected set on its own. Before the address has one, Choosing a key decides which key is used (Usable keys).
- **US-7.7** Autocrypt-Gossip headers in incoming mail are ignored: keys are collected only for the sender.
- **US-7.8** A key that doesn't match the sender, such as a forwarded key for someone else, isn't collected, and a banner says I can add it. Opening the attached key file opens it in the key manager, which imports it as unverified when I confirm.
- **US-7.9** Key blocks pasted into the message text aren't read. The key manager imports them when I paste or drop them in.
- **US-7.10** Secret key material found in mail is never imported (RFC 9787 section 8.2.1.3). Opening an attachment that holds a secret key imports nothing secret and says why (US-10).
- **US-7.11** A banner says when a message added or updated a key, and a setting turns collecting keys from mail off.

### US-8 Where keys live

*As a user, I want to choose where my public and secret keys are stored, with the macOS keychain as the default for secret keys.*

*As a user, I want my keys on my other Macs.*

- **US-8.1** Ruru reaches keys only through Sequoia (US-9), so where they live is the user's Sequoia configuration. Every part uses Sequoia's default locations and its standard configuration file, never environment variables. The key manager shows the locations in effect, read-only, and warns if a running sq uses a different home.
- **US-8.2** The storage for each secret key is chosen when it is made or imported: the keychain by default, or Sequoia's own soft-key store. The key manager can move a key between the two later.
- **US-8.3** Public keys stay wherever the certificate store keeps them, by default the shared cert-d directory that other Sequoia tools use. Ruru has no keychain backend for public keys, and doesn't mirror keys between stores.

**In the keychain**

- **US-8.4** Secret keys in the keychain go through a keystore backend the Ruru team writes. Only Ruru's signed code can read them, and they're usable only while the Mac is unlocked, with authorisation as Usable keys describes.
- **US-8.5** Each item is a generic password item holding standard OpenPGP secret key data (RFC 9580), without an OpenPGP passphrase: a passphrase-protected key is unlocked once at import. The keychain's own fields are only an index of fingerprint, key ID, email addresses and key type. The layout is published as a versioned schema document.
- **US-8.6** Keychain-specific choices are set through a small, versioned interface that the keychain backend adds to the keystore server. Only the key manager uses it, and stock clients such as sq see an ordinary keystore.
- **US-8.7** Each key is either synced through iCloud Keychain, or kept to this Mac, which it leaves only in a backup (US-11) or in an export protected with a passphrase (US-10).
- **US-8.8** When iCloud Keychain is on, the key manager offers sync whenever a key is made or imported, ticked by default, and says what it costs: a synced key can't be kept to this Mac or use the Secure Enclave, and anyone who gets into my Apple account or one of my trusted devices can reach it. Otherwise, keys are kept to this Mac. I can change this for each key later.
- **US-8.9** Whether a synced key can still be set to ask for authorisation on every use is tested early (early test 8). If it can't, the sync offer says so. Deleting a synced key deletes it on every Mac, and the key manager says so before it does.
- **US-8.10** Without sync, keys reach another Mac by backup and restore (US-11). Each Mac keeps its own settings and correspondence store, and only keychain keys sync automatically, so two Macs used side by side keep separate key-change histories, as the user guide says. Public keys and trust move however my certificate store is set up, and can be fetched again (US-6).

**On a card**

- **US-8.11** Cards are supported on a best-effort basis. The keystore server Ruru ships includes Sequoia's OpenPGP-card backend, so keys on a card such as a YubiKey, once set up with sq, work like any other key the keystore can reach. Ruru adds nothing of its own for cards: setup doesn't cover them, and no banner or rule is specific to them.
- **US-8.12** A card's PIN is asked for in the keystore server's own passphrase dialog. How long a card stays unlocked, and whether it wants a touch, are up to the card, not the authorisation window.
- **US-8.13** While a card is out, its keys are out of reach and don't count as mine: mail encrypted to them can't be decrypted, and mail I signed with them may show as unsigned, until the card is back.
- **US-8.14** Polish for cards comes in a later release (see Goals and non-goals).

### US-9 Keys shared with other OpenPGP software

*As a user, I want other OpenPGP software on my Mac to be able to use the same keys, and I want Ruru's keychain work to be reusable by others.*

- **US-9.1** Secret keys are reached through [Sequoia's keystore](https://docs.rs/crate/sequoia-keystore-backend/latest), and public keys and trust through [Sequoia's certificate store](https://docs.rs/crate/sequoia-cert-store/latest). These are the only way any part of Ruru reaches keys, and nothing reads the keychain items directly. A key of the user's own is split the way Sequoia splits it: the certificate in the certificate store and the secret key material in the keystore, matched by fingerprint.
- **US-9.2** The Ruru team writes the keystore's macOS keychain backend and offers it upstream as open source. Backends are compiled into the keystore, so the signed keystore server Ruru ships includes the keychain, OpenPGP-card and soft-key backends. It runs as a signed part of Ruru, because only signed code with the right entitlement can use the shared keychain group ([Apple TN3137](https://developer.apple.com/documentation/technotes/tn3137-on-mac-keychains)).
- **US-9.3** Other programs built on Sequoia, such as a stock `sq`, reach the same keys through the running server, which they find through the keystore's rendezvous file, without needing Ruru's developer account. Early test 10 sets which sq releases are supported. Other vendors' software can't read the keychain items itself.
- **US-9.4** Ruru's keystore server starts at login and stays running. macOS restarts it if it crashes, and its authorisation windows end with it. If sq starts its own stock server first, keychain-held keys seem to be missing: Ruru's components check that the keychain backend is present and say so if it isn't, and the key manager offers to replace a server that isn't Ruru's. Every component checks what the server returns: signatures against the public key, and session keys by the message's integrity protection. A server that isn't Ruru's can refuse to work, but can't forge a result.
- **US-9.5** Sequoia's keystore can't reliably tell which program is connecting, so prompts can't name the program asking.
- **US-9.6** GnuPG-compatible tools can't use the keys this way yet, because Sequoia's GnuPG replacement still talks to gpg-agent ([issue](https://gitlab.com/sequoia-pgp/sequoia-chameleon-gnupg/-/issues/137)). The command-line tool (US-14) covers the common cases.

### US-10 Managing my keys

*As a user, I am willing to use a separate software package to manage PGP keys, including key generation, revocation and signing. I might prefer it, since it lets me manage keys in one place but use them, through a shared keychain, in several.*

**US-10.1** *From RFC 9787 section 8.2.2: a mail program should warn about, or fix, problems with the user's own keys.*

- **US-10.2** The key manager is an app of its own, which reaches keys only through Sequoia's keystore and certificate store. The Mail extension manages no keys, beyond showing key details.
- **US-10.3** First release: generate keys (Setup); import keys from standard OpenPGP files through Sequoia's own import, which covers anything GnuPG exports in standard formats, while LibrePGP v5 keys are refused with the reason; export public keys, and secret keys protected with a passphrase, v4 keys in a form GnuPG can import and v6 keys in RFC 9580 form, which the key manager says GnuPG can't read yet; revoke keys, from a saved revocation certificate or a new one, with instructions for publishing the revocation; delete keys; set trust; accept a key change.
- **US-10.4** Second release: certify other people's keys, change expiry dates, and help gather other people's certifications of my keys (RFC 9787 section 8.2.1.2).
- **US-10.5** With US-12: add a post-quantum encryption subkey to an existing key, and, from its second step, pair a v6 key with a v4 key for the same address.
- **US-10.6** The key manager opens OpenPGP key files, from Finder or from attachments in Mail. Secret keys come only from keys made on this Mac or imports I start, never from mail (section 8.2.1.3). Opening a file that holds a secret key imports nothing secret: the key manager shows the key, offers to import its public part, and points to Import or Restore. A secret key I've mailed to myself can be saved and brought in with Import, since that's an import I start.
- **US-10.7** The service checks my keys on its schedule and warns by a notification that opens the key manager, which shows a badge until I deal with it, when one of my keys has expired or will soon (proposed: within 30 days), has been revoked, or has no user ID matching an address I send from. From the second release, it offers to fix what it can, such as extending an expiry date.

### US-11 Backing up and restoring my keys

*As a user, I want to export all my keys, or all my key pairs, for offline storage, restore them later, and keep my revocation certificates safe separately.*

- **US-11.1** A Back Up command writes one file: an OpenPGP message encrypted with a passphrase I choose. It always holds everything: a keyring with my key pairs (every key of mine whose secret key the keystore can reach, with its public part) and every public key in the certificate store; my revocation certificates; and Ruru's own data, in a format the functional specification defines: my verified marks, the records of where each key came from, my settings and the correspondence store. Moving to a new Mac takes one backup and one restore.
- **US-11.2** The key manager can suggest a strong passphrase, and never stores it. GnuPG can import the keyring once the file is decrypted: secret keys in it are in a form GnuPG can import for v4 keys, and in RFC 9580 form for v6 keys.
- **US-11.3** Every backup asks for authorisation, whatever the authorisation window.
- **US-11.4** Secret keys that can't be exported, such as keys on a card, aren't in the backup, but their public parts are.
- **US-11.5** Verified marks and the records of where keys came from are included as this Mac's local certifications, with the public part of the local key that made them. Restore checks them and re-creates each with the restoring Mac's own local key, after asking me once.
- **US-11.6** Restore shows what a backup holds before importing anything, and can stop there. It merges certificates the way Sequoia does, rather than overwriting, so nothing newer already present is lost. The correspondence store is merged too: entries for addresses this Mac doesn't have are added, this Mac's own entries are kept, and conflicts are listed for me. Restored secret keys go into the storage I choose, the keychain by default.
- **US-11.7** A separate Export Revocation Certificates command writes them to a file of their own, or prints them, so they can be stored apart from the secret keys.
- **US-11.8** After a key is made, imported or changed, the key manager reminds me to back up, and shows a badge until I do.

### US-12 Post-quantum cryptography

*As a user, I want support for at least one NIST-approved post-quantum algorithm, such as ML-DSA. A different algorithm is fine if the OpenPGP standards or other implementations make it a better choice.*

- **US-12.1** Supports the two algorithms that [RFC 9980](https://www.rfc-editor.org/rfc/rfc9980.html) makes mandatory, in two steps. First, from the first release built on a Sequoia release that includes RFC 9980: verifying ML-DSA-65+Ed25519 signatures, encrypting and decrypting with ML-KEM-768+X25519, and adding ML-KEM-768+X25519 encryption subkeys to existing keys (US-10). Second, in a later release: signing with ML-DSA-65+Ed25519.
- **US-12.2** ML-KEM-768+X25519 can be added to an existing v4 key as a subkey. Once a key has a post-quantum encryption subkey, mail to it is encrypted only to that subkey.
- **US-12.3** ML-DSA is allowed only on v6 keys, which GnuPG can't read yet, so a v6 post-quantum key comes only with the second step, as half of a pair: the key manager lets me pair a v6 post-quantum key with a v4 key for the same address, and signing with the pair adds both signatures, as RFC 9980 allows, so GnuPG users can still verify the classical one. Autocrypt advertises the v4 key until Autocrypt v2.
- **US-12.4** When some recipients have post-quantum encryption subkeys and others don't, the compose panel says the message isn't post-quantum secure, as RFC 9980 suggests.

### US-13 Publishing my key in a Web Key Directory (second release)

*As a user, I want to publish my key in a Web Key Directory on my own domain.*

- **US-13.1** The key manager exports a Web Key Directory tree for the addresses I choose, laid out for both the direct and advanced methods in the [WKD draft](https://datatracker.ietf.org/doc/draft-koch-openpgp-webkey-service/), ready to copy to my web server. Ruru never uploads anything itself.
- **US-13.2** By default, each published key carries only the user IDs for addresses in that domain.
- **US-13.3** The key manager can check a published directory: through the service, it fetches each address's key and confirms it matches.

### US-14 Using my keys from the command line (second release)

*As a user, I want to use my keys from the command line, for example to sign git commits, through a Stateless OpenPGP (SOP) tool that comes with Ruru.*

- **US-14.1** A command-line tool in the key manager's app bundle signs, verifies, encrypts and decrypts with keys reached through Sequoia's keystore (US-9), asking for authorisation as Mail does, in a window of its own (Usable keys).
- **US-14.2** It implements the SOP command-line interface, leaving out the subcommands that write secret keys to standard output, such as generate-key and change-key-password, and documents the subset. Naming keys in the keystore instead of key files is an extension, documented as one.
- **US-14.3** For git, it also accepts the small set of gpg options that git uses to sign and verify commits.
- **US-14.4** It never writes secret key material to standard output or to files.

### US-15 Diagnostics without mail content

*As a user, I want diagnostics I can paste into a bug report without exposing mail content.*

- **US-15.1** The key manager has a Copy Diagnostics command. It produces plain text I can read before sharing: versions of the apps, macOS and the OpenPGP library; settings; counts of entries in the correspondence store; whether the extension is enabled; recent error codes and timings; and counts of keys by type.
- **US-15.2** The report contains no message content, addresses, subjects, key fingerprints or key material. It never includes crash reports, but says where macOS keeps them, so I can decide whether to share one.
- **US-15.3** For one message I choose, it can also describe the MIME structure: content types, sizes and nesting, with every header value and all content removed.
- **US-15.4** Nothing is ever sent anywhere automatically.

### US-16 Uninstalling cleanly

*As a user, I want to uninstall cleanly, and remove keychain items only when I ask.*

- **US-16.1** Everything Ruru ships lives inside the key manager's app bundle, so deleting the app removes it all, and Mail carries on normally without the extension.
- **US-16.2** The background items are registered from inside the bundle, so deleting the app stops them from starting at the next login (early test 9). If macOS doesn't do this cleanup itself, the key manager's offer to remove its settings also unregisters them.
- **US-16.3** The key manager offers to remove its settings before I delete it: the app group container and its own preferences. Keys and revocation certificates each need their own confirmation.
- **US-16.4** Keys and their revocation certificates stay where they are unless I choose to remove them, and the key manager offers to back them up first (US-11). Removing keys lists them, asks for confirmation and says the removal can't be undone.

### US-17 Corresponding with Proton Mail users

*As a user, I want to be able to exchange encrypted mail with, and send signed mail to, correspondents who use Proton Mail.*

- **US-17.1** Keys for Proton addresses are found automatically, through the WKD Proton publishes for its own domains ([Proton](https://proton.me/blog/security-updates-2019)).
- **US-17.2** Proton users can encrypt to me without extra steps once my key is in a Web Key Directory on my domain (US-13), because Proton's servers look up keys for outside domains through WKD. Otherwise a Proton user imports my key, which my signed mail carries (US-7).
- **US-17.3** Signed, encrypted, and signed and encrypted mail from Proton users is read correctly. Proton's GopenPGP library is part of the interoperability test suite.
- **US-17.4** Before each release, the maintainer's own Proton account is used to test every combination end to end, in both directions.

## Settings

**SET-1** Every lasting setting is changed in Ruru Keys, the key manager. Mail's own Settings window offers only Apple's controls for extensions: turning ours on or off, and uninstalling it.

| ID | Where | What lives there |
| --- | --- | --- |
| **SET-2** | Mail Settings › Extensions | Turning the extension on or off, and uninstalling it. Apple's controls only |
| **SET-3** | Mail's account settings | Only what Ruru depends on: keeping drafts on the Mac, part of Setup |
| **SET-4** | Key manager | Every lasting setting below |
| **SET-5** | Compose panel | Choices for one message: acknowledging untrusted keys, choosing among candidate keys |
| **SET-6** | Message banners | One-click actions: decrypting, looking up the sender's key, and opening the key manager to verify a key or a key change. Importing an attached key happens by opening the attachment (US-7) |
| **SET-7** | Command-line tool | Follows the same settings and doesn't change them |

| ID | Setting | Default | Where |
| --- | --- | --- | --- |
| **SET-8** | Show Signature Problems | Off | US-1 |
| **SET-9** | Signed list mail with a footer counts as signed | Off | Message structure |
| **SET-10** | Lookups when sending | On | US-6 |
| **SET-11** | Refreshing stored keys | On | US-6 |
| **SET-12** | Lookup sources: an ordered list of WKD and keyservers, each keyserver marked as checking addresses or not, tried in order or all at once | WKD, then keys.openpgp.org, which checks addresses; tried in order | US-6 |
| **SET-13** | Trust policy | Address-checked or better; or verified only. The web of trust adds a choice from the second release | Usable keys |
| **SET-14** | Stricter algorithm floor | None | Usable keys |
| **SET-15** | Collect keys from mail | On | US-7 |
| **SET-16** | Autocrypt header | On | US-7 |
| **SET-17** | How long one authorisation lasts | 10 minutes, for keys in the keychain; also every use, 60 minutes, or until I step away | Usable keys |
| **SET-18** | Where each secret key lives | The macOS keychain | US-8 |
| **SET-19** | iCloud Keychain sync, for each key | Offered ticked when iCloud Keychain is on; otherwise kept to this Mac | US-8 |
| **SET-20** | Check for updates | On, daily | Quality, testing and release |
| **SET-21** | Warn at Send when encryption is possible but off | On | US-5 |

- **SET-22** Only keyservers marked as checking addresses produce address-checked keys. Keys from the others are unverified (see Usable keys).
- **SET-23** When sources are tried all at once, every key found goes into the certificate store, and one is chosen as Usable keys describes.

## Failure behaviour

**FB-1** The extension never crashes or blocks Mail. Reading fails open: the user sees what Mail would show without the extension. Sending fails closed: nothing is ever sent with less protection than the user asked for. The extension never hands back an unprotected message when protection was asked for. If early test 2 shows that Mail sends anyway after a refusal, that becomes a documented limitation, not a weaker rule, and the compose panel warns before Send wherever a refusal can be predicted.

**Reading**

1. **FB-2** **Service down, not answering or too busy** within a set time (proposed: 5 seconds, plus 1 second for each MB over 1 MB). The message shows as Mail shows it without the extension. A banner offers Retry, and the message is redisplayed when the service is back.
2. **FB-3** **Keys out of reach**: the keystore can't be reached, or the running keystore server has no keychain backend (US-9). Encrypted mail comes back as the placeholder US-2 describes, and the banner says why. Signatures are still checked, since that needs only public keys.
3. **FB-4** **Authorisation cancelled.** The message comes back as the placeholder US-2 describes. The banner names the key and offers to try again.
4. **FB-5** **Malformed or hostile OpenPGP data.** A malformed signature or key part is treated as unprotected, and with Show Signature Problems on, the banner gives the reason. Encrypted data that can't be read shows the placeholder with the reason (US-2). Limits on size, nesting and decompression stop such data from exhausting the service (see Security and privacy requirements).
5. **FB-6** **A failed key lookup.** The key counts as missing, with no error shown.

**Sending**

6. **FB-7** **Service down, too busy or out of time, keys out of reach or authorisation cancelled**, when signing or encrypting was asked for. Mail refuses to send and says why, and the draft stays. Encoding has the same deadline as decoding (proposed: 5 seconds, plus 1 second for each MB over 1 MB), not counting time spent at an authorisation prompt. Lookups still running at Send are waited for within that deadline, and any that haven't finished count as no key.
7. **FB-8** **A recipient's key revoked or expired since composing began.** Keys are checked again at Send. Mail refuses to send and names the recipient.

**Always**

8. **FB-9** Every failure has an error code that appears in the diagnostics (US-15). Nothing from a message's content is logged.

## Setup

**SU-1** The key manager runs setup on first launch. Setup can be left and resumed, and the key manager shows what is still undone until everything is.

1. **SU-2** **Background items.** The keystore server and the service register as background items, and macOS tells the user. Setup explains both. If either is refused, or later switched off in System Settings, the key manager says what stops working and how to allow it again.
2. **SU-3** **GPG Mail.** If GPG Mail is installed, the key manager asks the user to turn its extension off in Mail's settings, because two OpenPGP extensions would compete for the same messages. It finds GPG Mail by its app's bundle identifier, since it can't read Mail's settings (Architecture constraints).
3. **SU-4** **Turning on the extension.** The key manager opens Mail's Settings with instructions, and shows the extension as working once it has connected to the service.
4. **SU-5** **My key.** Make a new key, or import one from a file (with instructions for exporting from GnuPG). For a new or imported key, setup asks where it lives and whether to sync it, with the keychain preselected and, when iCloud Keychain is on, sync ticked (US-8). Importing from GnuPG brings other people's public keys too. The instructions include GnuPG's local signatures, so keys I certified there arrive certified by my own key and count as verified (early test 19). GnuPG's own trust settings don't come across. A new key defaults to Ed25519 for signing and X25519 for encryption, in the v4 legacy forms, because GnuPG users can't encrypt to v6 keys yet. It expires after three years, and US-10 warns ahead of expiry. I type my name and addresses, since the key manager can't read Mail's accounts. A revocation certificate is made for every key of mine: when it's made, and when it's imported with its secret key. The key manager asks me to save it somewhere other than this Mac. A v6 key with the same algorithms is offered as a choice, with that trade-off explained. Post-quantum protection comes from US-12.
5. **SU-6** **Drafts on the Mac.** For each account, I confirm that drafts are kept on the Mac, following the key manager's instructions. The key manager can't read Mail's account settings itself (Architecture constraints). When I first send from an address of mine that setup hasn't seen, the key manager adds that account to the checklist. If early test 24 finds that S/MIME and Ruru conflict, this step also explains the choice for each account with an S/MIME identity.
6. **SU-7** **Mail and system settings**: setup recommends settings to turn off, such as notification previews and Apple Intelligence summaries for Mail, as early test 18 finds them.
7. **SU-8** **Publishing**, optional: a pointer to uploading the key to keys.openpgp.org myself, and from the second release, exporting a Web Key Directory (US-13). Ruru never uploads anything.
8. **SU-9** **A check that it works**: send myself a signed and encrypted message, and confirm it reads back as both.

## Accessibility and languages

**Accessibility**

- **AL-1** Every window, panel and banner works with VoiceOver and with the keyboard alone, and follows the system's text size and contrast settings.
- **AL-2** Trust and status are never shown by colour alone. Each always has words or a symbol as well. On surfaces Mail draws, Ruru's text names the state in words.

**Languages**

- **AL-3** The first release is in English and Dutch. Two languages are enough to expose gaps in multilingual support, and the maintainer can check both.
- **AL-4** Every user-facing string lives in string catalogues, so further languages need no code changes. Dates and numbers follow the user's locale.
- **AL-5** A release is blocked while any string lacks a checked translation in both languages.
- **AL-6** Tests include a pseudo-language that lengthens every string, so layouts that clip text are caught. Layouts don't assume left-to-right text, so right-to-left languages can be added later.
- **AL-7** Text taken from keys stays quoted data in every language (see Security and privacy requirements).

## User interface

**UI-1** This inventory gathers every surface the user sees. The stories hold the details.

| ID | Surface | Owner | States |
| --- | --- | --- | --- |
| **UI-2** | Message status | Mail | Unprotected; signed; encrypted; signed and encrypted |
| **UI-3** | Message banner | Extension | One at a time, by the priority below |
| **UI-4** | Placeholder for an encrypted message | Extension | Shown until the message is decrypted: says it's encrypted, and points to the banner's Decrypt button or, without one, to its reason (US-2) |
| **UI-5** | Recipient marking in compose | Extension | Trusted key or untrusted key, each with its level; key changed; no key |
| **UI-6** | Sign and encrypt buttons | Mail, told by the extension | Available, or unavailable with the reason |
| **UI-7** | Refusal at Send | Mail, told by the extension | Every refusal that US-4, US-5, Failure behaviour (Sending), Message structure and Security and privacy requirements describe, each with its reason |
| **UI-8** | Compose panel | Extension | Candidate keys; acknowledging untrusted keys; Send Unencrypted (US-5); the not-post-quantum-secure notice (US-12); a note that the message will be signed because encryption is on (US-4) |
| **UI-9** | Key manager | Ruru Keys | Setup (resumable); keys list, mine and other people's, with trust level, source, expiry and storage; key detail with fingerprints, user IDs, subkeys, certifications, the history of key changes and actions; import; back up and restore; export revocation certificates; WKD export (second release); settings; diagnostics; with US-12, post-quantum subkeys and key pairs |
| **UI-10** | Warnings about my own keys (US-10) | Key manager | A macOS notification from the service, and a badge in the key manager until dealt with |
| **UI-11** | System prompts | macOS or the keystore server | Keychain authorisation; the keystore server's passphrase or PIN dialog; the login item notice |

**UI-12** **Banner priority.** MailKit gives a decoded message one banner, so when several apply, the first of these wins:

1. **UI-13** A failure or a step with an action: service unavailable, keys out of reach or authorisation cancelled, each with Retry; or a key not yet authorised, with Decrypt; or none of my keys can decrypt it, which lists the fingerprints it was encrypted to.
2. **UI-14** A protection note: a message the extension can't read or check, with the reason (a format such as LibrePGP v5 or GnuPG's OCB packets, no integrity protection, or an algorithm Sequoia doesn't support); an encrypted part attached as a separate message, a signed part inside an unsigned message, a forwarded protected message, signed list mail with a footer, a message decrypted with a warning, protected and outer From addresses that differ, or a message too large to check.
3. **UI-15** A trust note: first a key change, with an action that opens the key manager at both keys; otherwise a valid signature from an unverified key, with Verify, or a key not held, with Look up.
4. **UI-16** A signature problem, when Show Signature Problems is on.
5. **UI-17** A key notice: a key collected or updated, an attached key for someone else, or an attached secret key that imports nothing.
6. **UI-18** A subject note: a subject that travelled unencrypted.

**UI-19** When other notices apply too, the banner's title says how many. If the top notice has an action, dealing with it redisplays the message, and the next notice shows. If it has none, its button is Details, which opens the extension's own view listing every notice that applied, each with its own action (early test 22). Everything Ruru draws links to its explanation in a user guide, which ships in English and Dutch. Mail's own surfaces (banners, refusals, recipient markings) can't carry links or styling, so their text names the state in words and names the guide topic, and the key manager's Help menu opens the guide.

## Message structure

**MS-1** Outgoing messages are always protected as a whole. Incoming messages are always displayed, but each gets one security status, which reflects only protection that covers the whole message. The one exception is signed list mail with a footer, and only when the user turns on that setting, which is off by default. This follows [RFC 9787](https://www.rfc-editor.org/rfc/rfc9787.html), the IETF's guidance for mail programs. It also fits MailKit, which gives each message a single security status plus an optional banner.

**Sending**

- **MS-2** Signing and encryption always wrap the whole message: signature inside, encryption outside (RFC 9787 section 5.2). Attachments are always inside the protection (section 7.2), and headers are protected as RFC 9788 describes (section 5.1). At Send, a signed or encrypted message that refers to remote content is refused, asking the user to remove it (section 9.9). Early test 2 checks that Mail honours the extension's refusal.

**Reading**

| ID | Structure received | Status shown | Banner | RFC 9787 |
| --- | --- | --- | --- | --- |
| **MS-3** | Signing or encryption wraps the whole message | Signed, encrypted, or both | None, unless the subject travelled unencrypted (US-2) | Section 6.1 |
| **MS-4** | A message with a List-ID header and exactly two parts: a signed part, then one plain-text footer under the footer size limit (proposed: 4 KB) | Not signed. Signed when the setting for signed list mail with a footer is on | Says the list added a footer, which isn't signed. With the setting off, it also names the signed part's signer when the signature checks out | Section 6.2.1.1 |
| **MS-5** | A signed part anywhere else inside an unsigned message | Not signed | Names the inner part's signer when its signature checks out. A failed signature is treated as no signature, unless Show Signature Problems is on, which gives the reason | Section 6.2.1 |
| **MS-6** | A forwarded message (`message/rfc822`) that is signed or encrypted | The outer message's own status | Mentions the protected message inside, which is left as it is: Mail decodes it when it is opened on its own | Section 6.3 |
| **MS-7** | An encrypted part inside an unencrypted message | Not encrypted | Says an encrypted part was decrypted and attached as a separate message | Section 6.2.2 |
| **MS-8** | Inline PGP: `-----BEGIN PGP` blocks in plain text | None | None; never validated or decrypted | Section 6.2.3 |

**MS-9** **Encrypted parts inside unencrypted messages.** RFC 9787 says to decrypt them, but to keep the result a separate part that is never merged with the rest or quoted in replies (section 6.2.2). So a decrypted part is attached as a separate message, never shown inline beside the other parts. Remote content is blocked for the whole message, and replies must be encrypted (US-5). This depends on Mail not quoting attached messages in replies, which early test 4 checks. If Mail does quote them, these parts stay encrypted instead, and that becomes a documented deviation.

**MS-10** **Inline PGP.** Never validated or decrypted. RFC 9787 forbids validating signatures outside MIME structure, and decrypting such text would put it into Mail where replies could quote it (section 6.2.3).

## Security and privacy requirements

**SEC-1** The riskiest bugs in mail encryption are about what the user is told, not the cryptography. These requirements apply to every component.

**Threat model**

Defended against:

1. **SEC-2** **A malicious sender.** Crafted messages: parsing isolated in the service, size limits and fuzzing. Forged signatures: a signed status only when the whole message is signed by a trusted key matching From, except signed list mail with a short footer when the user turns that setting on. EFAIL-style mixing: parts never merged, and integrity protection required. Keys slipped in through mail: unverified, with key-change warnings. Spoofed banner text: names from keys appear only as quoted data.
2. **SEC-3** **An attacker on the network.** Lookups use HTTPS only, nothing is looked up while reading unless the user chooses Look up, so reading can't be tracked, and updates are signed.
3. **SEC-4** **A malicious or compromised keyserver or WKD host.** It can supply at most an address-checked key, never a verified one, and the key-change warning catches a swapped key once its address has an expected set, even when the swapped key is better trusted.
4. **SEC-5** **The mail provider.** Encrypted mail stays encrypted on the server, drafts stay on the Mac, and subjects are protected (US-3).

Partly defended against:

1. **SEC-6** **Other software running as the user.** It can't read keychain items, or secret keys on a card. Keys in Sequoia's soft-key store are files protected only by their passphrase, and the key manager says so when the user chooses that storage. It can ask the keystore to use the keys, but only through a prompt of its own, if early test 17 passes. It can also change public keys and trust in the shared cert-d directory, for example by forging verified marks. It may be able to read Mail's own copies of decrypted mail, which Ruru can't control.
2. **SEC-7** **Someone at the user's unlocked Mac.** They can read the user's mail, as with any mail program. Using keys in the keychain needs Touch ID or the password, except inside an open authorisation window, and screen lock ends every window. How long a card stays unlocked is up to the card (US-8). Changes to trust and to the Send checks need the password or Touch ID too.
3. **SEC-8** **Someone in the user's Apple account, or with one of their trusted devices.** They can reach keys the user chose to sync through iCloud Keychain, as the sync offer says (US-8).

**SEC-9** Out of scope: malware with root or kernel access, or a compromised macOS or Mail; physical attacks on cards; who mails whom, which email headers reveal by design; and a quantum attacker reading mail sent to anyone without a post-quantum key.

**Logging**

- **SEC-10** No message content, addresses, subjects, key material or passphrases in any log, at any level.
- **SEC-11** Default-level log entries carry only event types, timings and error codes. Anything else uses the unified log's private markers.

**Untrusted input**

- **SEC-12** MIME and OpenPGP parsing of mail happens only in the crash-contained service (see Architecture constraints), in memory-safe languages. The key manager and the command-line tool parse only files the user opens, through the same Rust core, with the same limits and fuzzing. The extension's fast path is a fixed-string search over raw bytes, not parsing: it allocates nothing that depends on the input, so malformed input can't make it fail.
- **SEC-13** Hard limits stop compression bombs and runaway recursion (proposed values): nesting depth at most 32; at most 1,000 MIME parts; decompressed output at most 256 MB and at most 20 times the input. Incoming messages over 100 MB aren't processed: they fail open, with a banner saying the message was too large to check. At Send, a message over 100 MB that needs signing or encrypting is refused, with the reason.
  - **SEC-14** These limits, the queue sizes in Architecture constraints, the list-footer size in Message structure, the lookup timeouts and back-off in US-6, and the time budgets and timeouts in Failure behaviour and in Quality, testing and release, are all set in one place at compile time, so they are easy to adjust.
  - **SEC-15** Message data crosses XPC in memory, never as temporary files.

**What the user is told**

- **SEC-16** A message shows as signed or encrypted only when the protection covers the whole message, with the one list-footer exception when its setting is on (see Message structure).
- **SEC-17** Outgoing encryption always has integrity protection. Content encrypted without it is never decrypted. Content encrypted with a cipher RFC 9580 deprecates is decrypted with a warning, and the message is never shown as encrypted (RFC 9787 section 6.5).
- **SEC-18** Remote content is blocked in every message shown as signed or encrypted, and in every message where anything was decrypted (RFC 9787 section 9.9). MailKit's security information has a setting for exactly this ([MEMessageSecurityInformation](https://developer.apple.com/documentation/mailkit/memessagesecurityinformation)).
- **SEC-19** New signatures never use an algorithm RFC 9580 deprecates. Signatures that Sequoia's standard policy rejects are reported as not valid (US-1). Names and addresses taken from keys appear in banners only as quoted data, never as status words, so a key can't spoof the status (RFC 9787 section 6.1).

**Secret keys**

- **SEC-20** Secret key operations happen only inside the keystore. Every other component gets results, never long-term secret key material. The service holds decrypted session keys in protected memory, cleared as US-2 describes. The one exception is the key manager, which holds secret key material briefly while it makes, imports, exports or moves a key, in Sequoia's protected memory, wiped after use.
- **SEC-21** They are never written anywhere except the storage the user has chosen, or an export file the user asked for, and never logged.
- **SEC-22** Key material and decrypted content are wiped from memory after use, and core dumps are turned off in every part.

**Network**

- **SEC-23** Key lookups use HTTPS only, and only as the user's lookup settings allow (US-6).
- **SEC-24** No telemetry: no analytics and no crash-reporting service. The only network traffic is key lookups, key refreshes and update checks. Lookups when sending, refreshes and update checks each have a setting; a lookup I start, with Look up or US-13's check of a published directory, needs none. Crash reports stay in macOS's own local reports.

**Supply chain**

- **SEC-25** Dependencies are pinned with checksums. CI checks the relevant vulnerability databases on every build.
- **SEC-26** Release builds are reproducible from a tagged commit, signed with Ruru's Developer ID and notarised, with a software bill of materials.

**Disclosure**

- **SEC-27** A published security policy with a contact address and response targets, and GitHub's private vulnerability reporting turned on for every repo (see Project organisation, on the Project tab). The maintainer owns advisories.

## Quality, testing and release

**QA-1** The release bar is that Mail never crashes because of this software, on any message the maintainer has.

**Tests**

- **QA-2** **Archive corpus.** Before each release, every message in the maintainer's own mail archive goes through the decoder on the maintainer's Apple silicon Mac, running a supported macOS. The archive never leaves that Mac and is never committed. To pass: no crashes, no hangs, and every message within the performance budgets below.
- **QA-3** **Committed corpus.** Interoperability samples from Thunderbird, Proton Mail, Mailvelope, GnuPG and Delta Chat, plus deliberately malformed messages.
- **QA-4** **Interoperability.** Ruru joins the [OpenPGP interoperability test suite](https://tests.sequoia-pgp.org/), which already exercises GopenPGP, Sequoia, GnuPG and others.
- **QA-5** **Fuzzing.** Continuous fuzzing of every MIME and OpenPGP entry point.
- **QA-6** **Platforms.** The full suite runs on each supported macOS in virtual machines on Apple silicon, and on manta for the Intel slice on Sequoia.
- **QA-7** **macOS betas.** The suite runs on each new macOS beta soon after it appears. Regressions in MailKit go to Apple.

**Performance (proposed budgets)**

- **QA-8** Non-PGP messages under 1 MB are handed back untouched in under 1 ms each. Larger ones take time linear in their size, because the whole message is searched.
- **QA-9** PGP messages are decoded within 200 ms, plus 100 ms for each MB over 1 MB, not counting key lookups.

**Release**

- **QA-10** Version numbers, release notes and a signed tag for each release.
- **QA-11** Builds are signed with Ruru's Developer ID and notarised.
- **QA-12** Signed, notarised builds are published as GitHub releases, linked from Ruru's web page. Ruru doesn't use the Mac App Store, which avoids the question of how Sequoia's LGPL fits the App Store's terms. Anyone may package the open-source parts however they like, and the maintainer plans MacPorts ports for some of them.
- **QA-13** Updates come through [Sparkle](https://sparkle-project.org/), signed with Ruru's own update key; anything unsigned is refused. The update feed is published on Ruru's web page at ruru.strandkip.nl, a domain the maintainer controls, never at a hosting service's own address, so moving the repos can't break a copy already shipped. The key manager checks when it opens and daily while it's open, as a setting that is on by default, and the service shows a notification when no check has run for a week. Sparkle's optional system-profile reporting is off.
- **QA-14** An update installs when the key manager quits. It replaces the whole bundle, restarts the service and the keystore server, registers the background items again, and then asks me to quit and reopen Mail (early test 25). The extension and the service speak a versioned protocol, and a new service still accepts the previous extension version's requests. Copies installed by a package manager are updated by that package manager, never by Sparkle.
- **QA-15** Post-quantum support (US-12) ships only in a release built on a Sequoia release that includes RFC 9980.
- **QA-16** Settings, keys and everything in the State table survive upgrades of the software: stored data carries a version, and a newer release migrates it. An older release refuses to start on newer data, and says so.

### Early tests

These are tried on real Macs before the functional specification is settled, because each answer can change how a requirement is met. Where an answer is no, the fallback applies and is documented as a deviation. Numbers of withdrawn tests aren't reused.

| ID | Question | Where | If the answer is no |
| --- | --- | --- | --- |
| **ET-1** | What does Mail do when the extension is slow, or exits in the middle of a call? | Failure behaviour; Background, on the Project tab | The extension does as little as possible itself and hands all work to the service |
| **ET-2** | Does Mail honour the extension's refusal to send? | US-4, US-5, Failure behaviour, Message structure | A documented limitation. The compose panel warns before Send wherever a refusal can be predicted, and the extension still never returns an unprotected message when protection was asked for |
| **ET-3** | Does MailKit tell the extension that the original of a reply or forward was encrypted? | US-5; Accepted platform limitations, on the Cross-checks tab | Documented as a deviation |
| **ET-4** | Does Mail quote an attached message in replies? | Message structure | Encrypted parts inside unencrypted messages stay encrypted |
| **ET-5** | Does Mail send the headers the extension writes? | US-3, US-7 | Documented as a deviation |
| **ET-6** | How far can Mail's message list, and replies, show a protected subject? | US-3 | The list shows the placeholder |
| **ET-8** | Can a key synced through iCloud Keychain still need authorisation for each use? | US-8 | The sync offer says so |
| **ET-9** | Does deleting the app stop the background items from starting at login? | US-16 | Ruru Keys unregisters them first |
| **ET-10** | Does a stock sq speak the keystore protocol of Ruru's keystore server? | US-9 | Supported sq releases are listed |
| **ET-13** | Do messages go unprocessed when Mail is offline or on a poor connection? | Accepted platform limitations, on the Cross-checks tab | Documented as a deviation |
| **ET-14** | Does an open compose window see newly imported keys? | US-4; Accepted platform limitations, on the Cross-checks tab | Documented as a deviation |
| **ET-15** | Can the command-line tool read the app group's settings without a prompt? | Architecture constraints, Settings | It gets its settings from the service instead, over a connection added for that |
| **ET-16** | Can the sandboxed extension reach the service's launch agent through a name in the app group? | Architecture constraints | The service becomes an XPC service inside the extension, and refreshes and own-key checks move to the key manager |
| **ET-17** | Can the keychain backend tie an authorisation window to one keystore connection? | Usable keys | One window covers every client of the keystore server, and the threat model says so |
| **ET-18** | What do Mail and macOS keep or show of a decrypted message: Mail's caches, the Spotlight index, Quick Look, notification previews, Apple Intelligence summaries, Siri suggestions? | Threat model; Accepted platform limitations, on the Cross-checks tab | Not a yes-or-no question: the results go into user documentation, and setup recommends which settings to turn off |
| **ET-19** | Does Sequoia honour the local certifications in GnuPG's export that my own key made? | Setup, Usable keys | Only exportable certifications count, and setup says which keys need verifying again |
| **ET-20** | Can the keychain backend say whether a key is unlocked without prompting? | Usable keys, US-2 | The service tracks each key's authorisation window itself, from when it last asked for authorisation |
| **ET-21** | Does Mail decode a message again when it's next displayed, after showing a placeholder for it? | US-2 | Choosing Decrypt again redisplays it, with no prompt while the authorisation lasts |
| **ET-22** | Can a banner's button open the extension's own view? | User interface | The banner shows only the top notice, and its title says how many others apply |
| **ET-24** | What does Mail do when an account has an S/MIME identity and the extension is on? | Goals and non-goals, Setup | A documented limitation, and setup explains the choice for each account |
| **ET-25** | Is replacing the app bundle safe while Mail has the extension loaded? | Quality, testing and release | Updates wait until Mail has quit |
| **ET-26** | When encryption is on and I add a recipient with no key, does Mail keep encryption on, so that the refusal at Send applies? | US-4, US-5, Failure behaviour | The encrypt button is reported as available whenever my own key is in reach, and the refusal at Send catches recipients with no key. This departs from US-4, and is documented |

## Open questions

None of these blocks the functional specification, which leaves a named placeholder for each.

- [ ] **Mail extension licence.** Which licence and price, if any, for the Mail extension?

## Glossary

| Term | Meaning |
| --- | --- |
| Address-checked | A trust level (see Usable keys) |
| App group | The shared container and identifier Ruru's signed parts use for settings and the correspondence store |
| Authorisation window | How long one authorisation to use a key in the keychain lasts (see Usable keys) |
| Autocrypt | A standard header in outgoing mail that carries the sender's key |
| Banner | The strip Mail shows above a message that the extension has decoded, with an optional action |
| cert-d | The shared directory of public keys that Sequoia tools use by default |
| Certificate store | Sequoia's component for public keys and trust, wherever the user has configured it to keep them |
| Command-line tool | `ruru`, Ruru's command-line tool (US-14) |
| Compose panel | The extension's panel in Mail's compose window, for choices about one message |
| Correspondence store | The service's small store of per-correspondent memory (see State, under Architecture constraints) |
| Expected set | The keys expected for an address (see Key changes, in Usable keys) |
| Extension | Ruru for Mail, the MailKit extension |
| Gossip | Other recipients' keys, carried as Autocrypt-Gossip headers inside an encrypted message. Sent, but not collected (US-7) |
| Inline PGP | OpenPGP data pasted into a message's text rather than structured with MIME. Not supported |
| Introducer | A key I name as trusted to certify other people's keys, for the web of trust (Usable keys; second release) |
| Key change | A key outside an address's expected set becoming the chosen key for it, or signing mail from it (see Key changes, in Usable keys) |
| Key manager | Ruru Keys, the app for keys and settings. Its bundle holds every other part |
| Keystore | Sequoia's component for secret keys, with pluggable backends such as the keychain or a card |
| Keystore server | The process that hosts the keystore. Ruru ships a signed build with the keychain backend |
| Local key | A key Sequoia keeps on this Mac to make local certifications: my verified marks and the records of where each key came from |
| OpenPGP card | A hardware token, such as a YubiKey, that holds secret keys and uses them without letting them out |
| PGP/MIME | OpenPGP inside MIME structure, as RFC 3156 defines. The only format supported |
| Placeholder | The short body shown for an encrypted message until it is decrypted (see US-2) |
| Rollover | A newer key certified by a key in an address's expected set (see Key changes, in Usable keys) |
| Ruru | The software this document specifies: all five parts, as shipped. The Ruru team is the maintainer and the robots who build it |
| Service | The process that does all parsing and cryptography for the extension |
| Soft-key store | Sequoia's own store of secret keys as files, protected only by their passphrases |
| SOP | Stateless OpenPGP, a standard command-line interface that the command-line tool implements |
| Trust policy | The rules I set that decide which keys are trusted (see Usable keys) |
| Unverified | A trust level (see Usable keys) |
| Usable key | A key that passes the fixed rules in Usable keys |
| Verified | A trust level (see Usable keys) |
| WKD | Web Key Directory: a domain publishing its users' keys over HTTPS |
