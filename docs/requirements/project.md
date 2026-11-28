# Project

Why Ruru exists and how the work is run. These sections bind how the work is run, not what the software does; the requirements are in [requirements.md](requirements.md).

## Background

GPG Mail 8.0b5 crashed Mail repeatedly on the maintainer's Mac mini in November 2026, and has been switched off. The trigger was a missing nil check in its MIME parser, hit while Mail synced a 20-year-old IMAP archive.

The investigation produced four lessons that shape this document:

- **Mail passes every message through the extension**, not just PGP ones. It handed GPG Mail about 2,500 messages in 19 seconds during the archive sync.
- **When an extension dies in the middle of a call, Mail dies too.** This was seen on macOS 15.8.3. It is Apple's bug, but any extension inherits it, so the extension must never crash.
- **GPG Mail writes the full text of every message it processes to the unified log**, at Default level, which macOS keeps on disk.
- **GPG Mail is a one-company beta** with a support plan moving to a yearly subscription ([GPGTools](https://gpgtools.org/)). Its known-issues list doubles as a map of what MailKit can't do ([known issues](https://gpgtools.org/sonoma)).

The OpenPGP ecosystem has also moved on. Three actively maintained libraries implement [RFC 9580](https://www.rfc-editor.org/rfc/rfc9580): [Sequoia](https://sequoia-pgp.org/) (Rust), [rPGP](https://github.com/rpgp/rpgp) (Rust) and [GopenPGP v3](https://github.com/ProtonMail/gopenpgp) (Go, from Proton). GnuPG does not yet implement RFC 9580's new formats ([rPGP format notes](https://docs.rs/crate/pgp/latest/source/docs/openpgp.md)). Ubuntu 26.10 ships Sequoia's tools by default and plans to phase out GnuPG ([OMG! Ubuntu](https://www.omgubuntu.co.uk/2026/10/ubuntu-rust-pgp-sq)).

## Governance

One human maintainer owns Ruru and is accountable for it. AI coding agents do the engineering work under the maintainer's instructions.

| Area | Robot team | Maintainer |
| --- | --- | --- |
| Design | Proposes designs and options with trade-offs | Decides |
| Code, tests, docs | Writes and reviews them; every change through a pull request with tests | Approves every merge |
| Dependencies | Tracks upstream releases and advisories; proposes updates | Approves updates |
| Releases | Prepares builds, release notes and notarisation requests | Approves the release; holds the Apple Developer ID and notarisation credentials; signs release tags |
| Security | Triages reports; drafts fixes and advisories | Owns disclosure, the security contact and the advisory |
| What the interface claims | Proposes wording for signed, encrypted and failed states | Decides; these words are the riskiest in the product |
| Apple bugs | Writes up reproducible reports | Files them through Feedback Assistant |

Robots never hold signing or notarisation credentials. Any contribution the robot team sends to an upstream library is disclosed as AI-assisted, following that project's policy.

[MailGPG](https://github.com/mahaupt/mailgpg) is a reference for the MailKit plumbing only, since it relies on GnuPG. No code is copied from it, or from any other project, without checking that its licence allows it.

The Apple Developer team matters beyond signing. Keychain sharing is limited to apps from a single development team ([Apple](https://developer.apple.com/documentation/security/sharing-access-to-keychain-items-among-a-collection-of-apps)), so the team ID fixes which apps can share keys. Anyone building from source gets their own team's access group. The maintainer enrols as an individual, because Apple enrols a sole proprietorship (an eenmanszaak) only as an individual. The Developer ID therefore carries the maintainer's own name. An individual membership can later be upgraded to an organisation, keeping its team ID.

## Project organisation

Ruru lives in the strandkip GitHub organisation (github.com/strandkip), separate from the maintainer's personal account. Ruru's web page is published from strandkip/ruru with GitHub Pages at ruru.strandkip.nl. It links to the releases and carries the update feed.

| Repo | Visibility | Holds |
| --- | --- | --- |
| strandkip/ruru | Public | Everything public except the keychain backend. Under docs/: this document, the functional specifications, decision records, the fresh-reader reviews of this document, the keychain schema, and the robots' working context (curated notes for the next session, never raw transcripts, and nothing that isn't fit to publish). Beside it, the code: the service, key manager, command-line tool, signed keystore server build, and the protocol between the extension and the service |
| strandkip/sequoia-keystore-keychain (proposed name) | Public | The Rust keystore backend for the macOS keychain, as its own crate, ready to offer to Sequoia. It is named for Sequoia rather than Ruru because it is meant to go upstream |
| strandkip/ruru-mail (proposed name) | Private for now | The Mail extension only. It builds against strandkip/ruru, and its CI produces the single app bundle, unsigned. The maintainer signs and notarises it, and signs the Sparkle update, on their own Mac, and holds the Sparkle update key. If the extension becomes open source, it merges into strandkip/ruru |

- Once reviewed, this document moves to strandkip/ruru, under docs/, as Markdown, tagged v1.0. From then on the repo is the authoritative copy and changes go through pull requests.
- Each functional specification names the version of this document it was written against.
- From v1.0, story numbers are never reused, so a withdrawn story leaves a gap.
- Robots work through pull requests, and only the maintainer merges. Each repo carries a short instructions file telling the robots to start from docs/ in strandkip/ruru.
- Releases are signed tags. Signing certificates never go in any repo.
- Ordinary issues go in the public repos. Security reports use GitHub's private vulnerability reporting.

## Licensing and costs

Every component that touches keys or does cryptography is open source. Ruru's own open-source code uses the ISC licence. The Mail extension's licence is left open. Whatever it is, the extension ships in the same app bundle as everything else, and if it is ever paid for, it is unlocked inside that bundle (the bundle is described in US-16). The aim is to cover running costs, not to make a profit.

| Component | Licence |
| --- | --- |
| Keychain backend for Sequoia's keystore, and the signed keystore build that carries it | The backend: ISC, unless Sequoia's maintainers want another licence for a backend they take upstream. The signed keystore build is Sequoia's own server, under Sequoia's licence (LGPL 2.0 or later) |
| PGP service: MIME parsing, signing, verifying, encrypting, decrypting | ISC |
| Command-line tool (US-14) | ISC |
| Key manager app | ISC |
| Keychain schema (US-8) | Published documentation |
| Mail extension: the MailKit integration and its interface | Not yet decided; may be commercial |

**Requirements**

- The Mail extension reaches the open-source parts only through the service's documented XPC interface. It never links Sequoia or the Rust core, and never speaks the keystore protocol. That keeps any licence for the extension compatible with Sequoia's LGPL, and lets the open parts be audited on their own. This needs confirming by a lawyer before a commercial release.
- Anyone can build every open-source part from source.
- The key manager's About window lists the licences of all third-party code.
- Every release includes, or links to, the exact source of each LGPL component it contains, as the LGPL requires.
- Because self-built copies have to be signed with the builder's own Apple developer account, they get their own keychain access group (see Governance).

**Costs to cover**

- The AI tokens used to build and maintain Ruru.
- The Apple Developer Program membership needed for signing and notarisation.
- Some of the maintainer's time, if possible.

Ways to cover them are open: paid signed builds, donations or sponsorship, or a grant for the open-source parts. The Mac App Store is ruled out (see Quality, testing and release, in [requirements.md](requirements.md)).
