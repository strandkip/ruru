# Ruru — implementation plan

Draft, 28 November 2026. Written against the [requirements](requirements/requirements.md), version 1.0.

This plan puts the first release in order: eight milestones, each with the requirements it delivers, the specifications it needs first, and the success criteria that close it. It gives no dates, because the pace of the work isn't known yet; the maintainer reviews the pace after M2 and can add dates then.

## How to read this plan

- **Scope** lists the requirement IDs a milestone delivers. Every requirement in version 1.0 is assigned to exactly one milestone, to "Throughout", or to "After the first release". A milestone may start work on later requirements, but it is judged only on its own.
- **Specifications first** names the functional specifications written before the milestone's code. They go in docs/specs/, one milestone ahead of the code, and each settles and logs the points the requirements leave open in its area, including those in the [fifth review](reviews/05-fifth-review.md).
- **Checking the plan.** tools/check-ids confirms that every requirement is assigned exactly once. It counts the IDs in the first sentence of each Scope line, of Throughout and of After the first release, so a mention of an ID that isn't being assigned goes in a later sentence.
- **Success criteria** are pass or fail, and each cites the requirements or tests it proves. The maintainer checks them at the milestone review and closes the milestone, or doesn't.
- **The maintainer's part** lists what only the maintainer can do: decisions, signing, and using Ruru day to day.
- Milestone numbers are never reused. A milestone that is split or dropped leaves its number behind, as requirement IDs do.

## Principles

- **Unknowns first.** The early tests come before the specifications are settled, because a fallback can change the design (How to read this document, Early tests).
- **Reading before sending.** Reading fails open and sending fails closed (FB-1), so mistakes in reading cost less while the parts are new.
- **Verifying before decrypting.** Verifying needs only public keys, so the trust model is built and used before the keychain backend and authorisation arrive.
- **Usable at every step.** From M3 on, each milestone ends with something the maintainer uses in Mail every day. GPG Mail is already switched off, so nothing competes with it (SU-3).
- **Independent review.** The security reviews at M5 and M7 are done by an agent that hasn't seen the work being reviewed.

## Throughout

These apply to every milestone and are checked at every review, rather than delivered by one: GN-1 to GN-9 (the goals), GN-16 to GN-21 (the non-goals), SEC-1, SEC-9 and SEC-24 (what the threat model covers, and no telemetry).

## Before M0

The maintainer:

1. Enrols in the Apple Developer Program as an individual (Governance). The team ID fixes the app group and keychain access group (AC-29), so it comes before any code that depends on it.
2. Settles the names of the other two repos, proposed as strandkip/sequoia-keystore-keychain and strandkip/ruru-mail (Project organisation), and creates them.
3. Answers each open question at the end of this plan before the milestone it blocks.

## M0: Foundations

**Goal.** An empty but real Ruru: every part builds and is signed and notarised, and the agents' workflow runs. M0 needs no Mac running macOS 26 or 27: builds and tests run on GitHub's macOS runners, and the maintainer signs on their own Mac.

**Scope.** AC-1 to AC-10, AC-23 to AC-25, AC-29, AC-30, PT-5, SEC-25 and QA-11.

**Specifications first.**
- Build, repos and CI: the repo layout, the Rust core crate, the Xcode projects, the universal build, dependency pinning, and the hand-over of unsigned builds to the maintainer for signing.
- The extension–service protocol: the XPC interface, its versioning, and the first two calls (ping, and "return this message unchanged").

**Success criteria.**
1. CI builds one universal bundle (arm64 and x86_64) holding all five parts from a tagged commit (AC-1, PT-5).
2. The maintainer signs and notarises it (QA-11).
3. In CI, the service answers the extension–service protocol's ping from a test client, and hands a message back unchanged.
4. CI fails a build that links anything outside the public SDK (AC-23), and reports dependencies without pinned checksums or with known vulnerabilities (SEC-25).
5. CI runs tools/check-ids, which confirms that every requirement ID cited in docs/ exists and that this plan assigns every requirement once.
6. Every change so far arrived as a pull request with tests, and no agent holds signing or notarisation credentials (Governance).

**The maintainer's part.** Signing and notarising the first build, and merging.

## M1: A Mac for testing

**Goal.** A Mac running macOS 26 or 27, with Mail signed in to test accounts, that the agents can reach to run tests against Mail. Without one, nothing that needs Mail itself can be tested, which is most of M2 and every milestone after it.

**Scope.** No requirements of its own. It makes possible the testing that the early tests and the platform suite need.

**Specifications first.** None.

**Success criteria.**
1. A Mac runs macOS 26 or 27, preferably Apple silicon, so that it can also run macOS 26 and 27 in virtual machines (QA-6).
2. Mail on it is signed in to at least one test account that holds no real mail.
3. The agents can install a build on it, drive Mail, and collect the results, without the maintainer at the keyboard for each run.
4. The M0 bundle installs there, Mail lists the extension, and the extension hands every message back untouched.

**The maintainer's part.** All of it: choosing the Mac, setting it up, and deciding how the agents reach it. M1 can happen alongside M0, at whatever point suits, but M2 can't start without it.

## M2: Early tests answered

**Goal.** Every early test has an answer, and every "no" has its fallback adopted.

**Scope.** ET-1 to ET-6, ET-8 to ET-10, and ET-13 to ET-26. ET-7, ET-11, ET-12 and ET-23 are withdrawn. ET-16 runs first, because its answer decides whether the architecture stands.

**Specifications first.** None. Each test gets a short test plan in docs/early-tests/ before it runs.

**Success criteria.**
1. Each test has a record in docs/early-tests/, with the method, the macOS versions and Macs used, the answer, and the evidence.
2. Each test that touches Mail was run on macOS 26 and 27 on the M1 Mac, and the Intel answer is recorded where it can differ.
3. The sandboxed extension reaches the service's launch agent through the app group name, or ET-16's fallback is adopted and the requirements are changed to match (ET-16, AC-9).
4. Each "no" has its fallback written into the requirements or a specification by pull request, with a decision record where the fallback changes the design.
5. Code written for the tests lives in experiments/ and nothing in the product depends on it.
6. The maintainer has reviewed every answer.

**The maintainer's part.** Running, or helping to run, the tests that need Mail on a real Mac, and reviewing the answers. Then the pace review, and dates if wanted.

## M3: Signed mail

**Goal.** Mail shows signed PGP/MIME mail correctly, with the full trust model, and never crashes.

**Scope.** US-1, US-3.1 to US-3.3, US-6.2 to US-6.4, US-6.7, US-7.5 to US-7.11, US-8.1, US-8.3, US-10.2, US-10.6, UK-1 to UK-6, UK-8 to UK-12, UK-14, UK-16, UK-17, UK-19, UK-20, UK-22 to UK-24, AC-11 to AC-16, AC-22, AC-26 to AC-28, FB-1, FB-2, FB-5, FB-6, FB-9, MS-1, MS-3 to MS-6, MS-8, MS-10, SEC-2 to SEC-5, SEC-10 to SEC-16, SEC-18, SEC-23, UI-2, UI-3, UI-12 to UI-19, AL-2, AL-7, QA-2, QA-3, QA-5, QA-8 and QA-9.

The key manager appears here in a first cut, enough to import keys from GnuPG's export and to mark a key as verified (US-10.2, US-10.6, and the verifying part of UK-18). M6 completes it.

**Specifications first.**
- Message decoding: the fast path, MIME structure, the status each structure gets, header protection, and the limits.
- Trust: usable keys, trust levels, the trust policy, and key changes.
- Banners and words: every banner, its priority, and its text in English, for the maintainer to approve (Governance: what the interface claims).
- Key lookups when reading, and keys from mail.

**Success criteria.**
1. Every message in the maintainer's archive goes through the decoder with no crash and no hang, within the budgets (QA-2, QA-8, QA-9).
2. The committed corpus of signed mail from Thunderbird, Proton Mail, Mailvelope, GnuPG and Delta Chat shows the status MS-3 to MS-6 and MS-8 give each structure (QA-3).
3. Fuzzing runs continuously on every MIME and OpenPGP entry point, with no open crash (QA-5).
4. Killing the service in the middle of a decode leaves Mail running, with the message as Mail would show it and a Retry banner (AC-27, FB-2).
5. Tests show that no log, at any level, holds message content, addresses, subjects or key material (SEC-10, SEC-11).
6. Tests cover every trust level and key-change case in Usable keys, including rollovers and old mail (UK-19 to UK-24).
7. The maintainer has read signed mail in Mail with Ruru for two weeks, with no crash.

**The maintainer's part.** Approving the words on every banner, and two weeks of daily use.

## M4: Encrypted mail

**Goal.** Mail decrypts PGP/MIME mail with keys in the keychain, and asks for authorisation only when the user chooses Decrypt.

**Scope.** US-2, US-8.4 to US-8.6, US-9, UK-7, UK-13, UK-32 to UK-36, FB-3, FB-4, MS-7, MS-9, SEC-6, SEC-7, SEC-17, SEC-20 to SEC-22, UI-4 and UI-11.

**Specifications first.**
- The keychain backend and its schema document, in strandkip/sequoia-keystore-keychain (US-8.5).
- Decryption and authorisation: the placeholder, Decrypt, session keys, and authorisation windows.

**Success criteria.**
1. Encrypted messages in the archive and the committed corpus decrypt when a key is authorised, and show the placeholder when none is, without ever waiting for a prompt during decoding (US-2.3, US-2.4).
2. A stock sq uses the same keychain keys through Ruru's keystore server (US-9.3, ET-10).
3. Screen lock, sleep and switching users end every authorisation window, in a test on a real Mac (UK-34).
4. Tests show that no decrypted content reaches disk from Ruru's components (US-2.10), and that content without integrity protection is never decrypted (SEC-17).
5. The M3 criteria still pass, now with encrypted mail in the corpus.
6. The maintainer has read encrypted mail in Mail with Ruru for two weeks, with no crash.

**The maintainer's part.** Two weeks of daily use.

## M5: Sending

**Goal.** Mail signs and encrypts outgoing mail, and refuses to send rather than send less protection than was asked for.

**Scope.** US-3.4, US-4, US-5, US-6.1, US-6.6, US-7.1 to US-7.4, US-17, UK-15, UK-21, UK-25 to UK-31, FB-7, FB-8, MS-2, UI-5 to UI-8, SEC-19 and QA-4.

**Specifications first.**
- Message encoding and the Send checks: structure, header protection, choosing keys, and every refusal.
- Key lookups when sending, and Autocrypt.

**Success criteria.**
1. A test triggers every refusal named in US-4, US-5, FB-7, FB-8, Message structure and Security and privacy requirements, and in none of them does Mail send the message (FB-1).
2. Mail that Ruru sends is read correctly by Thunderbird, Proton Mail, Mailvelope, GnuPG and Delta Chat, and Ruru takes part in the OpenPGP interoperability test suite (QA-4).
3. The Proton Mail combinations in US-17.4 all pass, in both directions.
4. Copies in Sent read back as signed and encrypted (US-4.3).
5. An independent security review of reading and sending has been done, and each finding is fixed or recorded as a decision.
6. The maintainer has sent and read PGP mail with Ruru for two weeks, with no crash and no message sent less protected than asked.

**The maintainer's part.** Reviewing the security findings, and two weeks of daily use. From here, Ruru can replace GPG Mail day to day.

## M6: Keys and setup

**Goal.** Ruru Keys is complete for the first release, and a new user can set Ruru up without help.

**Scope.** US-6.5, US-8.2, US-8.7 to US-8.13, US-10.1, US-10.3, US-10.7, US-11, US-15, US-16, UK-18, AC-17 to AC-21, SET-1 to SET-23, SU-1 to SU-9, AL-1, AL-3 to AL-6, UI-1, UI-9, UI-10, SEC-8 and QA-16.

**Specifications first.**
- The key manager: keys, settings and their authorisation, diagnostics, and uninstalling.
- Setup.
- Backup and restore, including the format of Ruru's own data in a backup.
- Stored data and its versions.

**Success criteria.**
1. On a clean Mac, setup alone takes a new user to a signed and encrypted message to themselves that reads back as both, in English and in Dutch (SU-1 to SU-9).
2. A backup restored on a second clean Mac gives the same keys, verified marks, key sources, settings and correspondence store (US-11).
3. Every setting in the Settings table exists with its default, and each one UK-18 names needs the login password or Touch ID.
4. A test confirms that Copy Diagnostics holds none of what US-15.2 forbids.
5. After uninstalling, nothing of Ruru runs at the next login (US-16, ET-9).
6. Every string has a checked translation in both languages, and every window works with VoiceOver and with the keyboard alone (AL-1, AL-5).
7. Data written by an earlier build is migrated by a later one, and an older build refuses newer data (QA-16).

**The maintainer's part.** Checking the Dutch, and a setup run on a Mac that has never had Ruru.

## M7: First release

**Goal.** Ruru 1.0, signed, notarised and updatable, on every supported macOS.

**Scope.** PT-1 to PT-4, PT-7, QA-1, QA-6, QA-7, QA-10, QA-12 to QA-14, SEC-26 and SEC-27.

**Specifications first.**
- Release, updates and the web page: Sparkle, the update feed at ruru.strandkip.nl, the user guide, release notes and the security policy.

**Success criteria.**
1. The full suite passes on every supported macOS in virtual machines on Apple silicon, and on manta for the Intel slice (QA-6). Intel on macOS 26 is noted as untested (PT-7).
2. No message in the archive or the committed corpus crashes Mail, on any supported macOS (QA-1).
3. The release builds reproducibly from its tagged commit, with a software bill of materials, and is signed and notarised (SEC-26).
4. Sparkle updates an earlier build in place, keeping settings and keys, and refuses an unsigned update (QA-13, QA-14).
5. An independent security review of the whole first release is done, and each finding is fixed or recorded as a decision.
6. Every first-release requirement has a test or a recorded manual check, listed by ID.
7. The web page at ruru.strandkip.nl carries the release, the update feed, the user guide in English and Dutch, and the security policy (SEC-27).
8. The keychain backend has been offered to Sequoia upstream (US-9.2).
9. The Mail extension's licence is decided (Open questions, in the requirements).

**The maintainer's part.** Signing the release, the signed tag, and the decision to ship.

## After the first release

Not planned in detail yet: the second release (US-10.4, US-13, US-14 and the web of trust), post-quantum support once Sequoia includes RFC 9980 (US-10.5, US-12, QA-15), card polish (US-8.14), and the stretch goals (GN-10 to GN-15, PT-6).

## Open questions

- **Daily use.** The daily-use criteria in M3, M4 and M5 need the maintainer's everyday Mail on a supported macOS: 26 or 27. That means either moving everyday mail to the M1 Mac or another new one, or bringing forward the stretch goal of macOS 15.5 on manta (GN-10, PT-6). The archive corpus has a narrower need: QA-2 runs it on the maintainer's own Apple silicon Mac on a supported macOS, and the archive never leaves that Mac, so neither manta nor a test Mac the agents share will do unless it is the maintainer's own. Which Mac does each? (Blocks M3.)
- **Test mail accounts.** The committed corpus and the interoperability criteria need test accounts with Thunderbird, Proton Mail, Mailvelope, GnuPG and Delta Chat users at the other end. Which accounts, and who holds them? (Blocks M3.)
- **Private repo minutes.** strandkip/ruru-mail is private, so its CI minutes come out of a limited allowance, and macOS minutes cost more. Is that acceptable, or does the extension's CI run elsewhere? (Blocks M0.)

## Changing this plan

Changes go through pull requests, like changes to the requirements. A change to a milestone's scope or success criteria after the milestone has started needs the maintainer's agreement in the pull request.
