# Review of "PGP for macOS Mail — product requirements" (draft of 2026-11-27)

I read the whole document, all 750 lines, before writing any of this. I used only the document, plus general knowledge of macOS, MailKit, OpenPGP and the RFCs it cites. Item IDs (G, C, A, M) are mine, for cross-reference. Within each section, items are ranked most important first.

## 1. Spec outline

1. **Scope and traceability.** What the first release contains, how requirement IDs map to spec sections, and named placeholders for open questions and early tests ET-1 to ET-15.
2. **Components and packaging.**
   - 2.1 Mail extension: Swift, sandboxed. The MailKit decoder, encoder, compose-session and security-view handlers, and the fast path.
   - 2.2 PGP service: an XPC process. MIME and OpenPGP processing, the policy engine, lookups and refresh.
   - 2.3 Keystore server: Sequoia's keystore with keychain, card and soft-key backends. Login item and prompts.
   - 2.4 Key manager: an app covering setup, keys, trust, settings, diagnostics and uninstall. Its bundle holds everything else.
   - 2.5 Command-line tool: SOP, plus the gpg options git uses.
   - 2.6 Bundle layout, identifiers, entitlements, sandbox profiles, app group and keychain access group.
3. **Interfaces.**
   - 3.1 MailKit mapping: each call Mail makes, what the extension does, timing and fallbacks.
   - 3.2 Extension–service XPC protocol: operations, types, size limits, timeouts, error codes, versioning and checks on who is connecting.
   - 3.3 The boundary between Swift and Rust: the "narrow internal interface" to Sequoia.
   - 3.4 Keystore IPC and the keychain backend: the operations used, the project's additions, and compatibility with a stock sq.
   - 3.5 Network: WKD (direct and advanced), HKPS, Sparkle.
4. **Data and state.**
   - 4.1 Certificate store: contents and where each key came from (source, fetch time, originating message).
   - 4.2 Keychain schema, version 1 (published separately).
   - 4.3 Settings schema in the app group: defaults and migration.
   - 4.4 Correspondence state: preferred key, key last used, key-change history, acknowledgements.
   - 4.5 Diagnostics buffer and the error-code catalogue.
5. **Key policy.** Fixed rules, trust levels, the user's policy, the key-selection algorithm, and detection of key changes and rollovers.
6. **Reading.** Classifying the structure, verifying, decrypting, header protection, collecting keys, working out status and banner, blocking remote content, redisplay.
7. **Sending.** Encoding status, address annotation, lookups, the checks at Send in order, and building the message: signature, encryption, header protection, Autocrypt, key parts.
8. **Key lookup and refresh.** Sources, order, privacy controls, scheduling.
9. **Key manager behaviour.** Setup, key list and detail, generate, import, export, WKD export and check, trust, warnings about my own keys, uninstall.
10. **Command-line tool behaviour.**
11. **Failure behaviour.** For each case: how it's detected, what goes back to Mail, which banner or refusal appears, and the error code.
12. **Security.** Logging, input limits, handling of secrets, process isolation, network, supply chain.
13. **User interface.** Status, banners and their priority, recipient markings, the compose panel, refusals, key manager windows and notifications. Also wording placeholders, accessibility and localisation.
14. **Install, update and uninstall.**
15. **Verification.** Corpus, fuzzing, interoperability, performance budgets, and how early-test results feed in.

## 2. Guesses I had to make

Each item gives what it concerns, what is missing or unclear, the guess I would make, and how much it matters.

### High

**G1. Where non-key state lives.**
- *Concerns:* Architecture constraints, "One home for state" ("The service keeps nothing of its own"). Also Usable keys (rule 3, "the key I used last"; key changes), US-5, US-6, US-16, US-21, US-23, US-27, and the User interface's key detail ("the history of key changes").
- *Missing:* The document allows three homes: Sequoia's keystore, its certificate store, and the app group's preferences. But many requirements need history about each correspondent that neither Sequoia store holds:
  - the key last used for each address, and the history of key changes;
  - where each key came from, from which message, and when;
  - whether a recipient already has my key;
  - which senders I've written to (US-27's fallback for junk mail);
  - which addresses I send from (US-23);
  - recent error codes (US-21).

  No component owns this state, and nothing says how long it's kept. Putting it in preferences would leave correspondents' addresses in a plist, and in Copy Diagnostics' "settings".
- *Guess:* Record where a key came from as a certification by a local CA key for each source, in the certificate store. This is how sq records where it fetched a key, so other Sequoia tools can see it. Keep everything else in one small store in the app group container, written only by the service. It holds addresses and fingerprints, never content, and has a retention limit (proposed: entries unused for two years are dropped). Error codes for diagnostics stay in memory (the last 100). Flag the conflict with "One home for state".
- *Matters:* High. Without this there is no data model.

**G2. How the service runs as a process.**
- *Concerns:* The Architecture constraints diagram ("a separate XPC process"), crash containment ("restarts the service"), Setup 3, the fallback for Early test 15, refresh in US-6, Failure behaviour 1.
- *Missing:* The service could be an XPC service embedded in the extension, which only the extension can reach and which is started for each client. Or it could be a launch agent with a named Mach service, which the key manager and the CLI can also reach. Setup 3 ("once it has connected to the service") and ET-15's fallback ("They get their settings from the service") imply other components talk to it. Refreshes need something that runs when Mail isn't open. The document also doesn't say who may connect or how many copies run.
- *Guess:* A launch agent registered by the key manager through ServiceManagement. It has a Mach service name prefixed with the app group, starts on demand, runs once per user, and accepts connections only from code signed by the project's team.
- *Matters:* High.

**G3. Languages, and the boundary between Swift and Rust.**
- *Concerns:* Architecture constraints ("Swift for everything…", "behind a narrow internal interface"), Licensing and costs, US-18, US-25.
- *Missing:* Which language each of the five parts is written in. Whether MIME parsing is in Swift or Rust, and whether it's the project's own code or a library. How the key manager and the CLI reach Sequoia: by linking a Rust library, or through the service. What the "narrow internal interface" contains.
- *Guess:* One Rust crate of the project's own (ISC licence) wraps sequoia-openpgp, the certificate store, the keystore client and sequoia-wot, and exposes them to Swift through a C ABI. MIME parsing is done in Rust, in that crate. The service and the key manager are Swift processes that link it. The CLI is written in Rust.
- *Matters:* High.

**G4. Sandboxing, entitlements and file locations.**
- *Concerns:* Architecture constraints (only the extension is said to be sandboxed; "One team"), US-8, US-25 (the rendezvous file and compatibility with a stock sq).
- *Missing:* Whether the service, keystore server, key manager and CLI are sandboxed. Which entitlements each needs: network client, app group, keychain access group, hardened-runtime exceptions. How sandboxed code would reach cert-d and the keystore's rendezvous file at Sequoia's standard locations, which a stock sq must share (US-25).
- *Guess:* Only the extension is sandboxed, as MailKit requires. The other parts run under the hardened runtime, unsandboxed, signed with Developer ID, and use Sequoia's standard paths.
- *Matters:* High.

**G5. Authorisation prompts while decoding.**
- *Concerns:* US-13 ("Decrypting needs the same authorisation as signing"), US-3, Failure behaviour 1 and 3, Background (2,500 messages in 19 seconds), the performance budgets.
- *Missing:* Mail calls the decoder for messages it is syncing or indexing, not only the one being read, and the MailKit decode call returns synchronously. The document doesn't say whether decoding may raise a keychain, Touch ID or card prompt. Nor does it say what happens when the prompt outlasts the 5-second timeout. Syncing a folder of encrypted mail could produce a stream of prompts, or time out on every message.
- *Guess:* Decoding never waits on a prompt. If the needed key isn't already unlocked, the message comes back still encrypted, with a banner whose action decrypts it (and prompts at that point). Mail then reloads visible messages. Time spent in a prompt doesn't count towards any timeout.
- *Matters:* High.

**G6. What one authorisation covers.**
- *Concerns:* US-3 ("5 minutes by default, or every use"), US-8, US-18, US-25, Settings.
- *Missing:* Several things are unstated:
  - Does one authorisation cover one key, or all of them?
  - Does it cover one client, or every client of the keystore server, including the CLI and a stock sq?
  - Do screen lock, sleep or fast user switching end it?
  - Are there other durations? LocalAuthentication caps biometric reuse at five minutes, so if it's built that way, 5 minutes is also the maximum.
- *Guess:* One authorisation covers one key and is shared by all clients. Screen lock and sleep end it. There are only two values. The prompt names the program asking, where it can. (See M2.)
- *Matters:* High. This is a security property.

**G7. Size limits, time budgets and large messages.**
- *Concerns:* Security and privacy requirements ("Hard limits on nesting depth, number of MIME parts and decompressed size"), Failure behaviour 1 (5 seconds), the performance budget (200 ms), US-13 (decrypted content never written to disk), the archive corpus ("every message within the time budget").
- *Missing:* There are no numbers for the limits or for maximum message size. Nothing says whether 200 ms and 5 seconds apply whatever the size, though a 50 MB encrypted attachment can't meet either. Nothing says how large payloads cross XPC without temporary files.
- *Guess:* Proposed limits: nesting depth 32, 1,000 parts, and decompressed output no more than 256 MB and no more than 20 times the input. Budgets and the timeout grow with size (proposed: plus 100 ms and plus 1 second per MB beyond 1 MB). Payloads cross XPC as in-memory data or shared memory, never as files.
- *Matters:* High.

**G8. How the components find the user's Sequoia configuration.**
- *Concerns:* Summary ("Keys live wherever the user chooses"), Goal 5, US-8, US-25.
- *Missing:* Processes started by Mail or launchd don't see shell environment variables. The Settings table has no setting for where public keys or the keystore live. Nothing says how the project's components learn "the user's Sequoia configuration", or which configuration mechanisms are honoured.
- *Guess:* Honour Sequoia's default locations and its configuration file, and no environment variables. The key manager shows the locations in effect, read-only.
- *Matters:* High. It decides whether "wherever the user chooses" is true.

**G9. Defaults for new keys.**
- *Concerns:* Setup 4, US-7, US-23, US-12.
- *Missing:* Setup 4 says new keys default to Ed25519 and X25519 in the v4 format, but not which algorithm identifiers. RFC 9580's new identifiers may not work with older GnuPG. The legacy EdDSA and ECDH forms are labelled deprecated by RFC 9580 (see A2). Also missing:
  - the default expiry;
  - which user IDs the key gets, since the key manager can't list Mail's accounts;
  - whether a revocation certificate is made, and where it goes, given that revoking isn't in the first release.
- *Guess:* Use the legacy forms in v4 for GnuPG compatibility, and allow them under A2's second reading. Default expiry is 3 years. The user types a name and the addresses. A revocation certificate is generated when the key is created and offered for export.
- *Matters:* High.

**G10. Keystore operations the project needs but Sequoia may not provide.**
- *Concerns:* US-8 (choosing a backend for each key), US-19 (sync per key, this-Mac-only, deleting on every Mac), US-7 (import), US-19 and US-22 (exporting secret keys), Setup 4 (generating), the Secure Enclave stretch goal, and US-25 ("the only way any part of the project reaches keys").
- *Missing:* Whether Sequoia's keystore protocol already offers these operations, or whether the project must extend the protocol or the backend interface:
  - generating a key in a chosen backend, or importing into one;
  - exporting a secret key;
  - moving a key between backends;
  - storage options for each key.

  If the project extends it, nothing says how a stock sq stays compatible.
- *Guess:* The project adds a versioned extension interface to its keystore server, used only by the key manager. Stock clients see an ordinary keystore.
- *Matters:* High.

### Medium

**G11. Caching decryption results.**
- *Concerns:* US-13, Architecture constraints ("The service keeps nothing of its own"), US-3.
- *Missing:* Whether session keys or decoded results may be kept in memory between repeated decode calls for the same message. With "every use" authorisation, each redisplay would otherwise prompt.
- *Guess:* Cache session keys in the service's memory, keyed by a digest of the message. Clear the cache at screen lock, at sleep, and when the authorisation window ends. Never write it to disk.
- *Matters:* Medium.

**G12. Banners missing from the priority list.**
- *Concerns:* User interface (banner priority), the Message structure table, US-13, Security and privacy requirements ("decrypted with a warning"), Goal 2 (LibrePGP).
- *Missing:* The five-level list leaves out banners that other sections require:
  - the mailing-list footer note;
  - a forwarded message that is protected;
  - a signed part inside an unsigned message;
  - the warning about a deprecated cipher;
  - "none of my keys can decrypt this", with fingerprints;
  - an unsupported format.
- *Guess:* "Can't decrypt" goes at level 1 without Retry. The deprecated-cipher warning goes at the top of level 2. The footer, forwarded-message and inner-signed-part notes go at level 2. An unsupported format goes at level 4.
- *Matters:* Medium. Only one banner shows, so the order is behaviour.

**G13. What "the message's details" are.**
- *Concerns:* User interface ("The message's details list everything that applied"), US-1 (signature details).
- *Missing:* MailKit shows details from the extension when the user clicks a signer. A message shown as unsigned or unencrypted has no signer to click, and a banner has only one action. The document doesn't say where the details are.
- *Guess:* Offer the details from the signer view where there is one. Otherwise offer them from the banner's action when that banner has no other action. Flag the cases where the details can't be reached.
- *Matters:* Medium.

**G14. How recipient markings map onto MailKit.**
- *Concerns:* User interface (recipient marking), Usable keys ("each recipient's marking shows the trust level"), US-4, US-5, Accessibility.
- *Missing:* MailKit's address annotations come in three kinds (success, warning, error), each with text. The document has four states and doesn't map them. Nor does it say whether "no key" is marked while encryption is off, which would flag most addresses as errors for someone who rarely encrypts.
- *Guess:* A trusted key is a success annotation, with the trust level in words. An unverified key or a key change is a warning. No key is an error only when encrypt is on, and isn't marked otherwise.
- *Matters:* Medium.

**G15. The checks at Send: order and presentation.**
- *Concerns:* User interface ("Refusal at Send"), US-4, US-5, US-15, Message structure (remote content), Failure behaviour 6 and 7, Governance (wording).
- *Missing:*
  - the order of the checks when several apply;
  - whether one refusal lists every problem;
  - whether an acknowledgement or override in the compose panel survives edits to the recipients;
  - the wording, which Governance reserves to the maintainer.
- *Guess:* One refusal lists every problem in a fixed order: hard failures first, then the ones the user can override. An acknowledgement is tied to an address and fingerprint pair, and lapses when either changes. Wording is left as named placeholders.
- *Matters:* Medium.

**G16. How key lookups work.**
- *Concerns:* US-6, Settings (keyservers "tried in order or all at once").
- *Missing:*
  - whether lookups "when sending" happen as addresses are entered, or at Send;
  - whether finding a key in WKD stops the keyserver query;
  - what makes "tried in order" stop;
  - caching of failed lookups, timeouts, rate limits and proxies;
  - whether a lookup the user asks for honours the acceptable-sources setting.
- *Guess:* Look up each address as Mail asks for its annotation. Try WKD first, then the keyservers in order, stopping at the first hit. Remember failed lookups for 24 hours. Allow 10 seconds per source, use the system's proxy settings, and honour the acceptable sources always.
- *Matters:* Medium.

**G17. Scheduling refreshes.**
- *Concerns:* US-6 (refreshed "regularly … each on its own random schedule"), Settings.
- *Missing:*
  - the interval;
  - which certificates get refreshed: those the project fetched, everything in cert-d (including keys added by sq), or my own;
  - which source each refresh uses;
  - which process runs refreshes while Mail and the key manager are closed.
- *Guess:* Each certificate is refreshed at a random time averaging 7 days. Only certificates the project fetched or collected are refreshed. Each is tried first at its original source, then on the keyservers. A launchd schedule runs the service to do it.
- *Matters:* Medium.

**G18. Warnings about my own keys while the key manager is closed.**
- *Concerns:* US-23, User interface (notification and badge).
- *Missing:* Which process checks and posts the notification when the key manager isn't running. How "an address I send from" is known without reading Mail's accounts.
- *Guess:* A small helper in the key manager's bundle runs the check on the refresh schedule and posts the notification. The addresses are the user IDs on my keys, plus the From addresses the extension has seen in compose (stored as in G1).
- *Matters:* Medium.

**G19. Learning Mail's state from outside Mail.**
- *Concerns:* Setup 2 ("If GPG Mail's extension is on"), Setup 3 ("shows the extension as working"), US-21 ("whether the extension is enabled"), Setup 8 ("confirm it reads back as both"). Setup 5 is a separate conflict (C6).
- *Missing:* I know of no documented API that says whether a Mail extension, ours or GPG Mail's, is turned on. The document doesn't say how these things are found out.
- *Guess:*
  - GPG Mail: look for its app bundle, and ask the user to check.
  - "Working": the extension has reached the service recently.
  - Setup 8: the extension tells the service when it has read back a message from me to me.
- *Matters:* Medium.

**G20. Encrypting to myself, and what encryption requires of my own keys.**
- *Concerns:* US-4 ("also encrypted to the sender's own key"; "Encrypting always signs too").
- *Missing:* Which of my keys is used to encrypt to myself when I have several. Whether the encrypt button needs a usable key of my own with an encryption subkey: US-4's rule for the button mentions only recipients.
- *Guess:* Encrypt is available only when the From address has a usable signing key whose certificate also has a usable encryption subkey. The message is encrypted to that certificate.
- *Matters:* Medium.

**G21. How a signed and encrypted message is built.**
- *Concerns:* US-4 ("The signature goes inside the encryption"), Message structure (Sending), RFC 3156.
- *Missing:* RFC 3156 allows two forms: OpenPGP's combined sign-and-encrypt, or `multipart/signed` nested inside `multipart/encrypted`. The document doesn't say which is sent, or which are read.
- *Guess:* Send the combined form (RFC 3156 section 6.2), and read both.
- *Matters:* Medium. It affects interoperability.

**G22. Choosing formats across several recipients.**
- *Concerns:* Goal 2 ("Output formats follow what each recipient's key says it supports").
- *Missing:* The rule when recipients' keys, including mine, advertise different features: SEIPDv2 and AEAD, v6 signatures, compression.
- *Guess:* Use the features every recipient supports, as Sequoia does by default.
- *Matters:* Medium.

**G23. Pairing post-quantum and classical keys.**
- *Concerns:* US-12, US-16, Setup 4.
- *Missing:*
  - how a v6 ML-DSA key is linked to the classical key that adds the second signature;
  - which of the two keys Autocrypt advertises, and which one I encrypt to myself with;
  - whether my own key counts as a recipient for the "isn't post-quantum secure" notice.

  See C4 and C10.
- *Guess:* In the key manager the user names a classical partner key for each v6 key. Autocrypt carries the v4 key until Autocrypt v2. Encrypting to myself uses every key of mine that matches the From address.
- *Matters:* Medium.

**G24. Matching addresses to user IDs.**
- *Concerns:* Usable keys ("A user ID matching the address"), US-1, US-27, US-20.
- *Missing:*
  - whether case matters;
  - internationalised domains and addresses;
  - sub-addressing (user+tag@);
  - user IDs that aren't in "Name <address>" form;
  - messages with several From addresses or a Sender header;
  - which From counts when protected headers (RFC 9788) disagree with the outer ones.
- *Guess:* Compare whole addresses, ignoring case, after normalising the domain with IDNA. Sub-addresses aren't stripped. Use the protected From when there is one. If it disagrees with the outer From, show the message as unsigned and say so in the details.
- *Matters:* Medium.

**G25. What revocation and expiry mean.**
- *Concerns:* Usable keys (fixed rules; "Decrypting is the exception"), US-13, Security and privacy requirements.
- *Missing:*
  - Does a revocation for compromise make signatures made before it invalid? RFC 9580 distinguishes hard and soft revocations.
  - Do my own revoked keys still decrypt old mail? Only expired keys are mentioned.
  - Does the user-ID rule apply to keys used for decrypting? It can't mean matching the From address there.
  - Does Sequoia's date-based acceptance of older SHA-1 signatures apply, or the document's flat refusal?
- *Guess:* A hard revocation invalidates every signature, and a soft one only those made after its date. My revoked keys still decrypt, with a note. Keys used for decrypting don't need a matching user ID. SHA-1 is refused outright, which is stricter than Sequoia's default; the spec says so.
- *Matters:* Medium.

**G26. How the trust levels map onto Sequoia.**
- *Concerns:* Usable keys (trust levels; "built on Sequoia's own policy and web-of-trust machinery"), Settings.
- *Missing:* How "marked as verified", "address-checked" and "trusted by default" map onto Sequoia's trust root, trust amounts and certifications. Which level wins when a key came from several sources. Whether verifying a key covers all its user IDs or one address.
- *Guess:*
  - Verified: a full-amount link from the trust root, for one user ID.
  - Address-checked: a certification by the CA key for that source. The trust root fully trusts that CA unless "Trust only verified keys" is on.
  - The highest level wins.
- *Matters:* Medium.

**G27. Merging key updates that arrive in mail.**
- *Concerns:* US-27 ("new subkeys, later expiry dates and revocations").
- *Missing:* New user IDs and certifications by other people aren't mentioned. Merging any number of other people's certifications from mail invites certificate flooding.
- *Guess:* Merge everything self-signed, including new user IDs, which get a key notice. Drop other people's certifications that arrive in mail. Cap a certificate's size.
- *Matters:* Medium.

**G28. Messages and keys in LibrePGP formats.**
- *Concerns:* Goal 2 (LibrePGP v5 "not supported").
- *Missing:* What the user sees when a message arrives encrypted with LibrePGP's OCB packet or signed with a v5 key. Whether v5 keys arriving in Autocrypt headers or attachments are collected.
- *Guess:* Reading fails open, with a banner naming the format, as in G12. v5 keys aren't collected. The project's own keys never advertise LibrePGP features.
- *Matters:* Medium.

**G29. Formats for exporting secret keys and trust.**
- *Concerns:* US-19 ("exports keys … including trust settings"; "protected with a passphrase"), US-22, the non-goal of handling only standard OpenPGP data.
- *Missing:* The format of the passphrase-protected export; the S2K choice decides whether GnuPG can import it. How trust settings are expressed as standard OpenPGP data. Whether preferred keys and other settings go too.
- *Guess:* An ASCII-armoured transferable secret key. Use Argon2 S2K for v6 keys and iterated-salted S2K for v4 keys, so GnuPG can import them. Trust goes as the trust root's certifications. Other settings aren't exported.
- *Matters:* Medium.

**G30. Keychain item details.**
- *Concerns:* US-8 (the keychain schema).
- *Missing:* The schema is to be published, so the spec has to fix:
  - one item per key, or one per subkey;
  - whether the stored secret key packets are passphrase-protected;
  - what happens to an imported key's passphrase;
  - the accessibility class and access-control flags;
  - how items are named and versioned.
- *Guess:* One item per secret key, holding its subkeys, with the packets stored unprotected inside the item. The passphrase is asked for once at import and removed. Items are available "when unlocked, this device only" unless synced, need user presence, and carry the schema version in an attribute.
- *Matters:* Medium.

**G31. Passphrases for soft keys.**
- *Concerns:* US-8 ("any other backend the keystore offers"), US-25 (the soft-key backend is shipped), Architecture constraints ("No pinentry").
- *Missing:* Who asks for a soft key's passphrase when it's used, and how, given there's no pinentry.
- *Guess:* The keystore server asks in the same system dialog it uses for a card's PIN (US-26).
- *Matters:* Medium.

**G32. A stock keystore server starting first.**
- *Concerns:* US-25 ("If no server is running, sq starts its own stock one"), Failure behaviour 2, Setup 1.
- *Missing:* What happens if sq, or the project's own client library, starts a stock server before the login item runs. How the project recovers once it sees that the keychain backend is missing.
- *Guess:* The project's own clients never start a server themselves. The key manager offers to replace a stock server it finds running. The extension shows Failure behaviour 2's banner.
- *Matters:* Medium.

**G33. Versioning the XPC protocol across updates.**
- *Concerns:* Quality, testing and release ("An update replaces the whole bundle, then restarts the service and the keystore server"), Project organisation (the protocol is in the app repo, the extension in a private repo).
- *Missing:* Mail keeps the old extension process running after an update, so an old extension can find itself talking to a new service. There is no rule for versioning or compatibility.
- *Guess:* The extension and the service exchange a version when they connect. If the versions don't match, the extension behaves as in Failure behaviour 1, and its banner asks the user to restart Mail.
- *Matters:* Medium.

**G34. The minimum macOS, and how long versions are supported.**
- *Concerns:* Platform targets ("Its minimum macOS version is the oldest release in scope").
- *Missing:* Which release is the oldest in scope: 26.0, or a later 26.x. Whether macOS 26 on Apple silicon is supported; it's implied but not stated. What happens to support when macOS 28 ships.
- *Guess:* The minimum is 26.0 (15.5 if the stretch goal is met). Apple silicon is supported on 26 and 27, and Intel on 26 on a best-effort basis. Later, the current and the previous major release are supported.
- *Matters:* Medium.

**G35. Autocrypt details.**
- *Concerns:* US-16.
- *Missing:*
  - the `prefer-encrypt` value;
  - whether the minimal key includes a signing subkey when the primary key doesn't sign;
  - which key goes in the header when I have both v4 and v6 keys;
  - how "unless the recipients already have it" is known;
  - whether the per-address setting also controls the attached key part;
  - whether the header goes on unprotected mail too, through MailKit's extra-headers hook.
- *Guess:* Omit `prefer-encrypt` (no preference). Include the signing subkey when there is one. Advertise the v4 key. "Already have it" means I've sent it to them before, or they've encrypted to it (stored as in G1). The setting controls both the header and the key part. The header goes on all outgoing mail.
- *Matters:* Medium.

**G36. Command-line tool details.**
- *Concerns:* US-18.
- *Missing:*
  - which SOP draft is implemented, and which subcommands (see C14);
  - how keys held in the keystore are named;
  - which gpg options and `--status-fd` lines git needs, and how trust levels map to GnuPG's TRUST_ lines;
  - how the tool gets onto PATH;
  - what it does with no GUI session, as over SSH, where no prompt can appear.
- *Guess:* Implement the latest SOP draft at the time of the spec, minus the subcommands that output secret keys. Name keystore keys with a documented special designator holding the fingerprint. Emit GOODSIG, VALIDSIG and TRUST_ lines, with verified as TRUST_FULLY, address-checked as TRUST_MARGINAL and unverified as TRUST_UNDEFINED. The key manager offers to make a symlink. Without a GUI session the tool fails with a clear error.
- *Matters:* Medium.

**G37. How a decrypted inner part is presented.**
- *Concerns:* Message structure ("attached as a separate message, never shown inline"), US-14, Early test 4.
- *Missing:* The MIME form of the attached message, and what happens to the encrypted original. Mail often displays attached messages inline, and ET-4 only tests whether Mail quotes them in replies.
- *Guess:* A `message/rfc822` part with attachment disposition replaces the encrypted part. Add an early test for whether Mail displays it inline.
- *Matters:* Medium.

**G38. Requirement IDs and precedence for sections the rules leave out.**
- *Concerns:* How to read this document (Requirement IDs; Conflicts).
- *Missing:* Goals and non-goals, Platform targets, Architecture constraints, User interface and Message structure are binding, but have no ID prefix, and the spec must cite IDs. Positions inside Usable keys' subsections aren't defined. The conflict order ranks only three groups.
- *Guess:* Invent the prefixes GOAL, PT, AC, UI and MS. Number Usable keys' bullets straight through. Rank every unlisted binding section alongside the user stories.
- *Matters:* Medium.

### Low

**G39. A locked or unpaid extension.**
- *Concerns:* Licensing and costs ("it is unlocked inside that bundle"), Open questions.
- *Missing:* Leaving the price open is fine, but nothing says what a locked extension still does.
- *Guess:* Reading (verify and decrypt) and fail-closed sending never depend on a licence.
- *Matters:* Low.

**G40. The order of setup steps.**
- *Concerns:* Setup 4 and 6, US-19.
- *Missing:* Step 6 chooses where secret keys live, after step 4 has already made the key. US-19 offers sync "whenever a key is made".
- *Guess:* Ask where to keep the key, and whether to sync it, inside step 4.
- *Matters:* Low.

**G41. Knowing whether iCloud Keychain is on.**
- *Concerns:* US-19 ("When iCloud Keychain is on, the key manager offers sync").
- *Missing:* I know of no documented API that reports this.
- *Guess:* Always offer sync, explaining that it works only if iCloud Keychain is on.
- *Matters:* Low.

**G42. The header protection policy.**
- *Concerns:* US-20.
- *Missing:* Which RFC 9788 header confidentiality policy outgoing mail uses. Whether the legacy `protected-headers="v1"` form, as sent by older Thunderbird and Enigmail, is read.
- *Guess:* Use `hcp_baseline`. Read the legacy form for display, but never treat it as confidential.
- *Matters:* Low.

**G43. What counts as a mailing-list footer.**
- *Concerns:* The Message structure table (the footer row).
- *Missing:* The exact structure, content types and size of a footer. What happens with lists that rewrite From.
- *Guess:* A `multipart/mixed` with exactly two parts: the signed part first, then a text part under 2 KB. If the list rewrote From, the message shows as unsigned.
- *Matters:* Low.

**G44. What counts as remote content.**
- *Concerns:* Message structure (Sending), Security and privacy requirements.
- *Missing:* Which references count: images, CSS `url()`, frames, prefetch links. Plain hyperlinks presumably don't.
- *Guess:* Anything Mail would load automatically.
- *Matters:* Low.

**G45. Several signatures on one message.**
- *Concerns:* US-1, US-2.
- *Missing:* What happens when one signature part holds several signatures, or there are several signers.
- *Guess:* The message shows as signed if any valid signature from a trusted key matches the From address. The details list all of them.
- *Matters:* Low.

**G46. Anonymous recipients and key IDs.**
- *Concerns:* US-13.
- *Missing:* Trying each secret key may raise a prompt for each one. Older (v3) encrypted-session-key packets carry key IDs, not fingerprints, so the "lists the key fingerprints" bullet can't always be met.
- *Guess:* Try keys that are already unlocked first, with at most one prompt per storage. Show key IDs where that's all there is.
- *Matters:* Low.

**G47. Key sources, the algorithm floor and the post-quantum preference.**
- *Concerns:* Settings, Usable keys.
- *Missing:* The list of acceptable key sources. The options for the algorithm floor. Where "preferring post-quantum keys" fits into the rules for choosing a key.
- *Guess:* The sources are WKD, each keyserver, Autocrypt, gossip, attachments and file import. The floor offers a minimum RSA size and a "post-quantum only" choice. The post-quantum preference applies within a trust level, before "last used", and any change it causes is a key change, warned about as usual.
- *Matters:* Low.

**G48. Logging by the Rust components.**
- *Concerns:* Security and privacy requirements (Logging).
- *Missing:* Sequoia and its libraries log through their own channels. Nothing says how that logging meets the rule of no addresses or key material.
- *Guess:* Library logging is off in release builds, or routed to the unified log through a shim that marks every value private.
- *Matters:* Low.

**G49. Migrating the keychain schema and settings.**
- *Concerns:* US-8 ("a versioned schema document"), Quality, testing and release ("Settings and keys survive upgrades").
- *Missing:* Rules for migrating to a new version, and for going back to an old one.
- *Guess:* Migrate forwards only. Keep old items until the migration is confirmed.
- *Matters:* Low.

**G50. The fallback for Early test 1.**
- *Concerns:* Early tests, item 1.
- *Missing:* The fallback ("hands all work to the service") is already the architecture, so there's no plan if Mail still dies when the extension is slow.
- *Guess:* Set the extension's own timeouts below whatever Mail's limit turns out to be, once the test has measured it.
- *Matters:* Low.

**G51. Choosing a message for the diagnostics report.**
- *Concerns:* US-21 ("For one message I choose").
- *Missing:* How the user picks the message, since the key manager can't read Mail's files.
- *Guess:* The user drags a message, or a saved .eml file, from Mail onto the key manager.
- *Matters:* Low.

**G52. Hooks for the stretch goals.**
- *Concerns:* Goals and non-goals (stretch goals), How to read ("designed for").
- *Missing:* The trust level of a DNSSEC-validated OPENPGPKEY record. A Secure Enclave key can't be "standard OpenPGP secret key data" (US-8). The API differences on macOS 15.
- *Guess:* Treat a validated DNS key as address-checked. The schema reserves an item type for Secure Enclave references.
- *Matters:* Low.

**G53. Package-manager installs and reproducible builds.**
- *Concerns:* Quality, testing and release ("Copies installed by a package manager"), Supply chain ("reproducible from a tagged commit").
- *Missing:* How the app knows a package manager installed it. What "reproducible" means when code signatures differ between builds and the extension's source is private.
- *Guess:* A build flag turns Sparkle off. Builds are reproducible except for code signatures, and only for the public parts.
- *Matters:* Low.

**G54. The error-code scheme.**
- *Concerns:* Failure behaviour 8.
- *Guess:* Stable numeric codes, grouped by component and documented in the spec.
- *Matters:* Low.

**G55. Wording of what the interface claims.**
- *Concerns:* Governance ("What the interface claims … Decides").
- *Missing:* No status, banner or refusal text is given.
- *Guess:* The spec uses named string placeholders, each with proposed English text for the maintainer to approve.
- *Matters:* Low.

**G56. Removing settings before uninstalling.**
- *Concerns:* US-22 ("offers to remove its settings before I delete it").
- *Missing:* What makes the key manager offer this: it can't know it's about to be deleted. Whether the offer also removes the CLI symlink (G36).
- *Guess:* An Uninstall command in the key manager, which also removes the symlink.
- *Matters:* Low.

## 3. Contradictions

**C1. The fast path and structures that need a closer look.** High.
- Architecture constraints, "A fast path": "The extension returns non-PGP messages untouched, judging from the Content-Type alone."
- Message structure, reading table: "An encrypted part inside an unencrypted message | Not encrypted | Says an encrypted part was decrypted…" and "A signed part followed by a footer, in a message with a List-ID header | Signed". US-14: "That part is decrypted and attached as a separate message." US-27: "whether it came as an attached `application/pgp-keys` part, in an Autocrypt header…". US-16: "Autocrypt headers on incoming mail are collected".
- All of these arrive in messages whose top-level Content-Type is `multipart/mixed` or `text/plain`, just like ordinary mail, and Autocrypt is a header, not a Content-Type. Either the fast path looks deeper than "Content-Type alone", which strains the 1 ms budget, or none of these features ever runs.
- I would assume the fast path is a bounded scan of the raw bytes for the PGP MIME types and an Autocrypt header, and that anything matching goes to the service.

**C2. The language rule and what the components must do.** High.
- Architecture constraints: "Swift for everything that talks to any Apple framework except Security. The Security framework, and with it the keychain, is reached only from Rust, inside Sequoia's keystore."
- US-26: "the user is asked by the project's signed keystore, in a system dialog". A dialog needs an Apple interface framework, called from inside the Rust keystore.
- Early test 15: "Can the command-line tool and keystore server read the app group's settings…? … They get their settings from the service instead." Reading preferences, or calling XPC, is Apple-framework work in the Rust keystore server, and in the CLI if that's Rust.
- US-3 and US-8, the authorisation window ("5 minutes by default"). Reusing an authorisation for keychain items normally means passing a LocalAuthentication context with the Security call, so the Rust keystore would use LocalAuthentication.
- US-6: "Lookups use HTTPS only, through the network backend of Sequoia's certificate store". On macOS, HTTPS from Rust normally uses the Security framework for TLS or trust roots, outside the keystore.
- Quality, testing and release: "Updates come through Sparkle". Sparkle checks code signatures with the Security framework, from the key manager.
- I would read the rule as covering code the project writes, allow small shims, and flag it.

**C3. Parsing in the extension and parsing only in the service.** High.
- Security and privacy requirements, Untrusted input: "MIME and OpenPGP parsing happens only in the crash-contained service".
- Architecture constraints: "The extension returns non-PGP messages untouched, judging from the Content-Type alone." The extension must at least parse the top-level header block, and more if C1 is resolved by looking deeper.
- Background notes that GPG Mail's crash was in its MIME parser. By the document's precedence rule Security wins, which would send every message to the service. The 1 ms budget would then have to include an XPC round trip.
- I would allow a minimal, bounded, non-allocating byte scan in the extension, defined as not being parsing, and flag it.

**C4. Encrypting to every subkey defeats an added post-quantum subkey.** Medium-high.
- Usable keys: "the message is encrypted to all of that key's valid encryption subkeys."
- US-12: "Encryption fits existing keys. ML-KEM-768+X25519 … can be added to an existing key without replacing it."
- A v4 key with both its old X25519 subkey and a new ML-KEM-768+X25519 subkey gets the session key wrapped for the classical subkey too. A future quantum attacker can recover it there, so the added subkey buys no post-quantum protection.
- I would assume that when a key has a valid post-quantum encryption subkey, mail is encrypted only to post-quantum subkeys.

**C5. Accepted platform limitations and US-15.** Medium-high.
- Accepted platform limitations, opening sentence: "Using only published hooks costs three things GPG Mail used to do: … and warning about plain replies to encrypted mail."
- US-15: "A reply to, or forward of, a message that was encrypted in any way must itself be encrypted … There's no override." The RFC 9787 conformance rows for 3.1/6.2.2.1 and 5.4 say "Meets if tests pass".
- The limitation's own table row says "test early whether it's enough", so the opening sentence is the odd one out. How to read this document says a cross-check that disagrees with a story means "the story is wrong". Read literally, that deletes US-15's check (see A3).
- I would treat the opening sentence as the error, and keep US-15 pending ET-3.

**C6. The drafts check in Setup.** Medium.
- Setup 5: "For each account, the key manager checks that drafts are kept on the Mac".
- US-9: "no reading Mail's own files or preferences."
- MailKit doesn't expose account settings, so published interfaces can't do this check. I would make it a checklist the user confirms for each account, with instructions.

**C7. Verifying keys and setting preferred keys from Mail.** Medium.
- Settings, location table: "Message banners | One-click actions: looking up the sender's key, verifying a key". US-2: the banner "offers to verify the key".
- Against that, US-7: "The Mail extension has no key management of its own beyond showing key details". Goals and non-goals: "Generating, revoking or certifying keys inside Mail. That belongs in the key manager." US-5: "the user marks the key as verified in the key manager".
- Similarly, Settings: "Every lasting setting lives in the key manager", against the compose panel's "marking one as preferred" (Settings table; Usable keys).
- A one-click verify, on a message from the very sender being vouched for, is the riskiest action in the product. I would have the banner open the key manager at that key's verification view, with fingerprint comparison. The compose panel's preferred mark would be written to the key manager's settings.

**C8. Secret key material outside the keystore.** Medium.
- Security and privacy requirements, Secret keys: "Secret key operations happen only inside the keystore. Every other component gets results, never key material."
- US-7: "import keys from standard OpenPGP files". US-19: "Exported secret keys are protected with a passphrase." US-22: "offers to export them first". Setup 4: making a key.
- Done by the key manager, all of these put secret key material in the key manager's process. I would assume the keystore server does generation, import (from a file handle the key manager passes) and passphrase-protected export, which depends on G10.

**C9. Exporting secret keys in the first release.** Medium.
- US-7, first release: "export public keys". Neither release lists exporting secret keys.
- US-19: "Without sync, the key manager exports keys and imports them on the other Mac, including trust settings. Exported secret keys are protected with a passphrase." US-22: "the key manager offers to export them first".
- I would put secret export in the first release.

**C10. One signing key, or two signatures.** Medium.
- Usable keys: "My own signing key is chosen without trust levels: the preferred key, or else the newest usable one."
- US-12: "When signing with ML-DSA, the message also carries a classical signature … so GnuPG users can still verify it."
- ML-DSA is allowed only on v6 keys, which GnuPG can't read, so the classical signature has to come from a second, v4, key. I would allow a named partner key (G23).

**C11. Whether the extension talks to the keystore.** Medium.
- Licensing and costs: "The Mail extension reaches the open-source parts only through documented interfaces: XPC to the PGP service, and Sequoia's keystore protocol. It never links Sequoia directly."
- Architecture constraints: "The extension hands anything PGP to the service", with a diagram showing the extension calling only the service. US-25: "These two Sequoia interfaces are the only way any part of the project reaches keys: the Mail service, the key manager and the command-line tool", which leaves the extension out.
- Speaking the keystore protocol from Swift would also need a client library, which in practice is Sequoia's. I would have the extension talk only to the service.

**C12. A banner for subjects that travelled unencrypted.** Medium.
- US-14: "The banner also notes when the subject travelled unencrypted." User interface, banner priority 2: "a subject that travelled unencrypted".
- Message structure table: "Signing or encryption wraps the whole message | Signed, encrypted, or both | None".
- A fully encrypted message without protected headers is exactly the case where the subject travelled unencrypted, yet the table gives it no banner.

**C13. A signed part inside an unsigned message.** Low to medium.
- US-2: "With Show Signature Problems turned on … The same banner reports a failed signature on a part inside an unsigned message." The setting is off by default.
- Message structure table: "A signed part anywhere else inside an unsigned message | Not signed | Names the inner part's signer, and whether the signature checked out". No setting is mentioned.
- I would always name the signer and say whether the signature checked out, and give the failure reason only with the setting on.

**C14. SOP and keeping secret keys off standard output.** Low to medium.
- US-18: "It implements the Stateless OpenPGP (SOP) command-line interface."
- The same story: "It never writes secret key material to standard output or to files."
- SOP's `generate-key` and `change-key-password` write secret keys to standard output by definition. I would implement SOP without those subcommands, document the subset, and return SOP's error for an unsupported subcommand.

**C15. An interface inventory that misses surfaces.** Low to medium.
- User interface: "This inventory gathers every surface the user sees."
- US-15's refusal that "says encryption is possible" and its "Send Unencrypted" control in the compose panel aren't in the inventory. Nor is US-15's handling of recipients without keys, or US-12's "The compose window says so" notice.
- The inventory's states for "Refusal at Send" and "Compose panel", and the Settings table's "Compose panel" row, leave these out.

**C16. Crash reports in Copy Diagnostics.** Low to medium.
- Security and privacy requirements, Network: "Crash reports … reach the project only if the user shares them through Copy Diagnostics (US-21)."
- US-21's list of contents has no crash reports, and says "The report contains no message content". A crash report from the service could hold fragments of a message.
- I would leave crash reports out of the report and tell the user where macOS keeps them.

**C17. "Settings" in diagnostics, and no addresses.** Low.
- US-21: the report includes "settings", and "contains no message content, addresses…".
- Settings has entries for each address: "Autocrypt header, per address" and "Preferred key, per address". I would report those as counts.

**C18. The Summary and first-release key management.** Low.
- Summary: "Key management beyond generating and importing keys and marking trust comes later."
- US-7's first release adds "export public keys; delete keys; … choose the preferred key for each address". US-17 (WKD export) and US-19 (sync choices, export) add more.

**C19. Intel as a target, or best effort.** Low.
- Platform targets table: Intel Macs, "Target".
- The text below it: "Intel on Tahoe is supported on a best-effort basis … the release notes say it is untested."

**C20. The glossary's definition of a usable key.** Low.
- Glossary: "Usable key | A key that passes the fixed rules in Usable keys".
- Usable keys: "A key that fails the trust policy is still usable … unless the user has chosen to refuse such keys". So whether a key is usable also depends on a setting.

**C21. Who asks for a card's PIN.** Low.
- Architecture constraints: "a card asks for its own PIN or touch".
- US-26: "the user is asked by the project's signed keystore, in a system dialog".

**C22. Who merges.** Low. Both are context sections.
- Governance: the maintainer "Approves merges, at least for security-relevant code".
- Project organisation: "Robots work through pull requests, and only the maintainer merges."

**C23. Slips in the cross-references.** Low.
- RFC 9787 conformance says "Five items depend on Mail behaving as documented …; each names its fallback". Only the 6.2.2 row names one.
- Its 4.1.2.2 row ("Never encrypt without integrity protection | Security requirements") points to a section that only says such content "is never decrypted". Nothing requires outgoing encryption to have integrity protection.
- Licensing and costs cites US-22 for unlocking a paid extension, which US-22 doesn't cover.

## 4. Ambiguities

**A1. What is in the first release.** High.
- Summary: "The first release covers reading … and writing … PGP/MIME mail, plus automatic key lookup." How to read this document: "Everything here is a requirement", and stretch goals are "not needed for the first release".
- Reading 1: every binding story is in the first release, apart from items marked "Second release", the stretch goals, and US-12, which waits on Sequoia. That puts US-16, US-17, US-18, US-19, US-20 and US-26 in version 1.
- Reading 2: the first release is the Summary's list, and the other stories come later.
- The size of the spec and the release plan depend on it.

**A2. What "deprecate" covers.** High.
- Usable keys: "An algorithm RFC 9580 or RFC 9980 allows, and not one they deprecate." Security and privacy requirements: algorithms RFC 9580 deprecates are refused for new signatures, and signatures that use them are not valid.
- Reading 1: anything RFC 9580 labels deprecated. That includes EdDSALegacy, which nearly every existing v4 Ed25519 key uses, GnuPG's default keys among them. Most of today's modern keys would be unusable, and perhaps the project's own default key too (G9).
- Reading 2: only what RFC 9580 says must not be used for that operation: MD5, and SHA-1 in signatures, for example. The legacy forms stay allowed in v4 keys.
- I would take reading 2.

**A3. The rule for cross-checks.** Medium-high.
- How to read this document: the conformance table and Accepted platform limitations restate requirements, and "If one disagrees with a story, the story is wrong and gets fixed". It also says the spec "flags every conflict it finds, rather than resolving it quietly".
- Reading 1: the cross-check wins, and the spec follows it.
- Reading 2: the story stays binding, since cross-checks aren't in the binding list. The disagreement is flagged, and "the story is wrong" only says which text gets edited later.
- There's also no rule for a cross-check that disagrees with a binding section that isn't a story, such as Message structure. Under reading 1, C5 deletes a requirement.

**A4. Which keys count as "usable" in US-15.** Medium.
- US-15: "if encryption is off but every recipient has a usable key, Mail refuses to send and says encryption is possible."
- Reading 1: usable in the defined sense, which includes untrusted keys. A correspondent known only from an Autocrypt header triggers the refusal. Turning encryption on then triggers US-5's refusal for untrusted keys, so the user is refused twice for one message.
- Reading 2: only trusted keys trigger it.
- Nor does it say whether Bcc recipients count.

**A5. "Lookups when reading" turned off.** Medium.
- US-6: "When reading, nothing is looked up by default … A signed message whose key isn't held shows a banner offering to look up the sender's key." The Settings default is "Lookups when reading | Off". Security: lookups happen "only as the user's lookup settings allow".
- Reading 1: the setting governs automatic lookups only, and the banner's Look up is always offered.
- Reading 2: with the setting off, nothing is looked up while reading, so the banner can't be offered.
- I would take reading 1.

**A6. Encrypt turned on with sign turned off.** Medium.
- US-4: "Encrypting always signs too, so there are only three choices". Mail has separate buttons, and the extension can't set them.
- Reading 1: the extension signs anyway. Mail's record of the message then says it wasn't signed when it was.
- Reading 2: Send is refused, and the user is asked to turn on signing.

**A7. When the compose panel lists candidate keys.** Medium.
- Usable keys: "The compose panel lists the candidates when several share the top level and none has been used before, or when I ask".
- Reading 1: the panel opens by itself in that case. As far as I know, MailKit opens the panel only when the user clicks.
- Reading 2: the panel lists them whenever the user opens it, and until then rule 4 (the newest key) applies.
- Under reading 2, nothing says whether Send is blocked until the user chooses.

**A8. "Signed and encrypted messages".** Medium.
- US-16: "Signed and encrypted messages also carry my public key as a part". US-20: "Outgoing signed and encrypted messages protect their headers too". US-24: "a Proton user has to import my key, which my signed mail carries (US-16)".
- Reading 1: messages that are signed, and messages that are encrypted, so any protected message.
- Reading 2: only messages that are both, which means encrypted messages, since encrypting always signs.
- US-24 needs reading 1.

**A9. "A subkey capable of the operation".** Medium.
- Usable keys, always required: "A subkey capable of the operation: signing or encryption."
- Reading 1: any part of the key with that capability, including a primary key flagged for signing, which is common.
- Reading 2: a subkey proper. Reading 2 rejects many valid keys.

**A10. What a key change is.** Medium.
- Usable keys: "When an address's key changes to a different key, I'm warned", and "A choice that differs from the key used last time is a key change". US-5: "A recipient whose key has changed since I last wrote to them".
- Reading 1: a new key turns up in the store for an address that already has one. The warning comes when it turns up, including while reading.
- Reading 2: the key chosen in compose differs from the key used last time.
- Under reading 2, a key replaced for someone I've never written to is never flagged.

**A11. "This-Mac-only".** Medium.
- US-19: "Keys marked as this-Mac-only, and keys on hardware tokens, never leave their device." Also "Without sync, the key manager exports keys".
- Reading 1: "this-Mac-only" just means not synced, and such keys can still be exported with a passphrase.
- Reading 2: it's a separate, stronger mark that also forbids export. US-22's "offers to export them first" would then skip these keys.
- Neither Settings nor the key manager's states say where the mark is set.

**A12. Encrypted forwarded messages.** Medium.
- Message structure table has two rows that could apply: "A forwarded message (`message/rfc822`) that is signed or encrypted | The outer message's own status | Mentions the protected message inside", and "An encrypted part inside an unencrypted message | Not encrypted | … decrypted and attached as a separate message".
- Reading 1: an encrypted `message/rfc822` is left alone and only mentioned. Mail decodes it when it's opened on its own.
- Reading 2: it's an encrypted part inside an unencrypted message, so it's decrypted and attached, remote content is blocked, and replies must be encrypted.

**A13. What the extension returns when the service fails.** Medium to low.
- Architecture constraints: "the extension returns an error result to Mail". Failure behaviour 1: "The message shows as Mail shows it without the extension. A banner offers Retry".
- Reading 1: the extension returns "not handled". Mail shows the raw message, and no banner is possible.
- Reading 2: it returns the original message unchanged, with a banner.
- Only reading 2 gives the banner that Failure behaviour requires.

**A14. Stretch goals "designed for".** Low to medium.
- How to read this document: "Stretch goals are designed for, but not needed for the first release."
- Reading 1: the spec contains full designs for them.
- Reading 2: the spec only makes sure nothing rules them out.
- This matters because some stretch goals collide with binding text. A Secure Enclave key can't be "standard OpenPGP secret key data" in a generic password item (US-8).

**A15. When the "not post-quantum secure" notice appears.** Low to medium.
- US-12: "If any recipient lacks a post-quantum key, the message isn't post-quantum secure. The compose window says so".
- Reading 1: for every encrypted message with any recipient lacking a post-quantum key, which today is nearly all of them.
- Reading 2: only when some recipients have post-quantum keys and others don't.
- It also doesn't say where the notice appears: recipient marking, panel or refusal.

**A16. US-9's list of frameworks.** Low to medium.
- US-9: "Only documented, public APIs from Apple's current SDK: MailKit, Security, LocalAuthentication, … and Network."
- Reading 1: an allow-list. Anything else is banned: OSLog, which the logging rules depend on; CoreFoundation; CryptoKit, which the Secure Enclave stretch goal would need.
- Reading 2: examples of public frameworks, and any public SDK framework is fine.

**A17. A secret key opened from a Mail attachment.** Low.
- US-7: "The key manager opens OpenPGP key files, from Finder or from attachments in Mail. Secret keys come only from keys made on this Mac or imports I start, never from mail". US-27: "Secret key material found in mail is never imported".
- Reading 1: opening the attachment is an import the user started, so it's allowed.
- Reading 2: anything that came in mail is refused, however it's opened. Telling where a file came from would rely on its quarantine attributes.

**A18. Banner wording when only verified keys are trusted.** Low.
- US-2: "A banner says the message carries a valid signature from an unverified key". With "Trust only verified keys" on, address-checked keys fail the policy too.
- Reading 1: the banner covers any untrusted key, so its wording should say "untrusted".
- Reading 2: only keys at the unverified level get the banner, and failed address-checked keys get none.

## 5. Missing requirements

**M1. A threat model.** High.
A security product's requirements normally say which attackers it defends against:
- a malicious sender;
- an attacker on the network;
- a malicious or compromised keyserver or WKD host;
- other software running as the same user;
- someone with the unlocked Mac;
- someone with the user's Apple account.

Several requirements are trade-offs that can't be judged without this: the 5-minute window, iCloud sync ticked by default, a stock sq's access to the keys, and verifying from a banner.

**M2. Control over which local programs can use the keys.** High.
Nothing says which local processes may ask the keystore server or the service to sign or decrypt. US-25 deliberately lets any Sequoia program use the keystore, so any software running as the user can use the keys, silently within the authorisation window. The document needs to cover:
- checks on who connects to the service's XPC interface;
- whether the keystore's prompt names the program asking;
- whether the window applies to programs outside the project;
- a way to see or withdraw a program's access.

**M3. Mail's own copies of decrypted content.** Medium-high.
US-13 stops the project's components writing decrypted content to disk. It says nothing about what Mail does with the decoded message it's given: caching, Spotlight indexing, Quick Look, printing. This needs either an accepted limitation, with testing, or a mitigation.

**M4. Concurrency and load.** Medium-high.
Mail handed GPG Mail 2,500 messages in 19 seconds. Nothing says how many requests the service handles at once, whether requests queue or are dropped, how a stuck request is cancelled, or how one slow message is kept from holding up the rest.

**M5. Compromised or lost keys in the first release.** Medium.
Revoking is in the second release (US-7), so the first release has no answer to "my key was compromised" or "I lost my Mac" beyond sq. It needs revocation certificates made with each key, prompts to back keys up, and documented use of sq in the meantime.

**M6. Re-checking when something changes.** Medium.
When a key is fetched, revoked or verified, a setting changes, or the Mac is unlocked, which displayed messages and open compose windows are checked again? US-6 covers only a newly fetched key. Nothing covers encrypted messages that were decoded while the Mac was locked.

**M7. Secrets and plaintext in memory.** Medium.
There are no rules for wiping key material and plaintext from memory, for turning off core dumps, or for keeping message data out of crash reports, which the Network section lets the user share (C16).

**M8. User documentation and help.** Low to medium.
Setup mentions instructions, and release notes are required. But nothing requires a user guide, in-app help, or an explanation behind each banner and refusal.

**M9. Times and clocks.** Low.
Signatures or keys dated in the future, a wrong clock, and the time zone used for "when the signature was made".

**M10. Legal notices.** Low.
Licence notices in the app for third-party code such as Sparkle and the Rust crates, and any export-control notice for distributing encryption software. The LGPL source offer is already covered.

**M11. Several macOS users on one Mac.** Low.
A keystore server and app group container for each user, and fast user switching.

**M12. Energy and background resource use.** Low.
Background refresh, an always-running keystore server, and any scheduled jobs, on laptops.

## 6. Verdict

Yes, mostly. The document is unusually complete on behaviour, standards and failure handling, so I could write a coherent spec for reading, sending and key policy from it alone. I couldn't do the same for the architecture without inventing a lot. Four things there are unstated or contradicted:
- where non-key state lives;
- how the five processes are built and isolated: languages, sandboxing, and which part talks to which;
- how the fast path decides that a message is PGP;
- how decryption prompts fit a synchronous decode call.

Fix these first: the state model and the process architecture (G1 to G4, C2, C11), then the fast path (C1, C3), then the first-release scope (A1).
