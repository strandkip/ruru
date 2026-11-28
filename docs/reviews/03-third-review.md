# Third fresh-reader report on the PGP for macOS Mail requirements

Counts: section 1 has 13 items (2 high), section 2 has 16, section 3 has 18, section 4 has 12, section 5 has 11.

The reader read all 904 lines of the four tabs (Requirements, Project, Cross-checks, Decisions), exported into one file, and used no other source.

## 1. Guesses I had to make

1.1 **High. Which From address counts when headers are protected** (US-1, US-3, Usable keys, Security and privacy requirements). Every signer check is against "a user ID matching the From address", and US-3 reads RFC 9788 protected headers. The document never says which From counts when the protected (inner) From and the outer From differ, or what is shown then. Best guess: match against the protected From. If it differs from the outer From, don't show the message as signed, and show a protection-note banner.

1.2 **High. A message with more than one signature, or a correspondent with more than one live key** (Usable keys: Key changes, Choosing a key; US-1; US-12). There is one expected key per address, and any other key "signing mail from it" is a key change. Yet US-12 has signing with a v6+v4 pair add two signatures, and people do use separate keys on separate devices. Nothing says how a message with several signatures is judged, or whether the second key of a pair raises a change. Best guess: the message is signed if any valid signature comes from a trusted key that isn't under a key change. Other signatures in the same message are ignored for key-change purposes.

1.3 **Medium. Deadline for encoding at Send** (Architecture constraints: Load; Failure behaviour; Security and privacy; Performance). Only decoding has a budget and a timeout. Encoding has neither, and it's unclear whether time spent at a Touch ID or PIN prompt counts. Best guess: time at a prompt is excluded, otherwise the read timeout formula applies (5 s plus 1 s per MB), and running out gives the "too busy" refusal.

1.4 **Medium. "Unless the recipients already have it"** (US-7, State table). Nothing defines how this is known or when it resets. Best guess: set once I've sent that address my current key, or received mail from it encrypted to that key; reset whenever my key, its subkeys or its expiry change.

1.5 **Medium. When a lookup stops** (US-6, Settings, Usable keys). "First in WKD, then on the keyservers" and "tried in order" don't say whether a hit ends the search, which decides how many parties learn each typed address. Best guess: stop at the first source that returns a usable key with a matching user ID; "all at once" applies only to keyservers, after WKD finds nothing.

1.6 **Medium. Which keys are refreshed, and from where** (US-6). "Fetched keys … are refreshed" leaves out keys collected from mail, imported or restored, so their revocations would never be seen. The source and interval aren't stated. Best guess: refresh every public key except my own, by fingerprint from the keyserver list (and WKD where WKD was the source), on a randomised interval of about a week.

1.7 **Medium. What uninstall's "remove its settings" removes** (US-16, State table). Deleting the app leaves the app group container (correspondence store, error-code files, preferences), the key manager's preferences and the revocation-certificate directory. Best guess: it deletes the app group container and the key manager's preferences and unregisters the background items; revocation certificates and keys each need their own confirmation.

1.8 **Medium. What Autocrypt state is for** (State table, US-7). The correspondence store keeps "each correspondent's Autocrypt state", but no rule uses it. It looks like a lost rule. Best guess: used only for Autocrypt Level 1's timestamp rules, with no effect on trust or the buttons.

1.9 **Medium. Which process runs own-key checks and posts the notification** (Architecture constraints, US-10, User interface). The key manager may not be running. Best guess: the service checks and posts the notification; clicking it opens the key manager, which shows the badge.

1.10 **Low. Web-of-trust defaults** (Usable keys, Settings). No values are given for when an introducer is first named, and "or" suggests only one of certifications or depth. Best guess: Sequoia's defaults for full trust, with both adjustable.

1.11 **Low. Authorisation for keys in the soft-key store** (Usable keys names only the keychain and cards; US-8). Best guess: the keystore server asks for the passphrase in its own dialog, and the same windows apply.

1.12 **Low. How the user picks a message for the MIME-structure report** (US-15). The key manager can't read Mail's files. Best guess: the user drags a message or a saved .eml file onto the key manager, and the service parses it.

1.13 **Low. "Lists the key fingerprints it was encrypted to"** (US-2, Banner priority 1). Anonymous recipients carry no identifier, and older messages carry only key IDs. Best guess: fingerprint when a held key matches, otherwise the key ID, otherwise "hidden recipient".

## 2. Contradictions

2.1 US-3 says it reads protected headers "for PGP/MIME as well as S/MIME", but S/MIME is a non-goal, and the fast path's strings include no S/MIME types.

2.2 US-4: to stop the warning for good, verify the key or, for a key change, accept it. Usable keys: accepting makes the new key the expected one "without verifying it". An accepted unverified key is still untrusted, so Send keeps refusing.

2.3 US-7: a new key "never silently displaces a key already held". Usable keys: before an expected key exists "nothing counts as a change", and Choosing a key step 4 picks "the newest key". So a newer unverified Autocrypt key can quietly become the chosen key.

2.4 Settings: every lasting setting is changed in the key manager except marking a preferred key; the compose panel holds "choices for one message"; US-10 says the extension manages no keys. But picking a key in the compose panel "counts as accepting it", a lasting change made inside Mail.

2.5 US-8: the key manager "can move a key between kinds of storage later", but moving keys onto a card "remains a stretch goal".

2.6 Security: parsing "happens only in the crash-contained service", but the key manager and command-line tool run on the Rust core and parse key files, backups and messages themselves.

2.7 Releases: the first release includes "every binding section that isn't a story", but Architecture constraints ships a command-line tool and the User interface lists WKD export, both second release and unmarked there.

2.8 US-1 lists "key unavailable" as a reason shown only with Show Signature Problems on, but US-6 and Banner priority 3 always offer a Look up banner for a key not held.

2.9 Security: messages over 100 MB "fail open", which isn't limited to reading; sending must fail closed.

2.10 US-10 and US-11 export secret keys "in a form GnuPG can import", but GnuPG can't read v6 keys, which Setup offers.

2.11 Early test 2's fallback turns refusals into warnings, against "nothing is ever sent with less protection" and US-5's "no override". Which rule gives way isn't said.

2.12 US-6 looks recipients up while composing, but Accepted platform limitations says an open compose window doesn't see newly imported keys.

2.13 US-10: the key manager works "only through Sequoia's keystore and certificate store", but the Architecture table also has it talk to the service and the update server. Low.

2.14 US-8: "every part uses Sequoia's default locations", but with sharing off the keystore server uses the app group container and a soft-key directory of its own. Low.

2.15 US-8: "without sync, I move keys … by backing up and restoring", but "on this Mac" keys can move with Migration Assistant. Low.

2.16 The Load rule states as fact that a turned-away decode "is checked again when next displayed"; early test 21 asks exactly that. Low.

## 3. Ambiguities

3.1 Correspondence entries unused for two years are dropped, and the store can be cleared, but it also holds my own From addresses, Autocrypt settings, preferred keys and keys marked as mine. (a) Everything goes; (b) only correspondents' entries.

3.2 "Share my keys with other Sequoia programs" off: (a) only the keystore is hidden; (b) the certificate store is isolated too.

3.3 Key change versus a trust upgrade: an unverified expected key, then a different address-checked key from WKD. (a) a key change; (b) a quiet upgrade. Also, does a web-of-trust path count as verifying the new key?

3.4 "Merging an updated key never widens trust": (a) only new user IDs; (b) also stops a held unverified key becoming address-checked when later found through WKD.

3.5 "If a synced key can't still need authorisation for each use, the sync offer says so" is garbled. (a) synced keys can't use every use but get a timed window; (b) synced keys need no authorisation while the Mac is unlocked.

3.6 The fixed rule "a user ID matching the address" covers encryption but, read literally, not checking signatures. The Glossary's "Usable key" reads as if refusing keys that fail the policy switches off the fixed rules.

3.7 Untrusted versus unverified: with "Trust only verified keys" on, an address-checked key is untrusted but not unverified, and the banners and recipient markings have no state for it.

3.8 US-5, encryption on but some recipients have no key: (a) Mail refuses to send (missing from Refusal at Send); (b) the encrypt button becomes unavailable.

3.9 Acknowledging untrusted keys: (a) a dialog at Send; (b) refuse, then acknowledge in the panel and send again.

3.10 Secret keys by mail: "never from mail", yet opening one "points to Import or Restore". (a) a saved backup mailed to myself can be imported deliberately; (b) never.

3.11 "Judged by the message's date": the Date header (sender-controlled), the signature time, or the arrival time? And does a backdated message signed by a different key get the key-change banner?

3.12 Setup step 6 sets storage and sync after step 4 has made the key: (a) defaults for later keys; (b) applies to step 4's key, against "chosen when it is made or imported".

3.13 US-14 "the same authorisation as in Mail": (a) shares Mail's window; (b) the same kind of prompt. Usable keys implies (b).

3.14 Restore "merges rather than overwrites, so a newer copy … is kept": (a) merged; (b) newer wins. Are verified marks in a key-pairs backup, or only in "everything"?

3.15 "Mark a key as mine": (a) any key, which then counts as verified for all its addresses; (b) only keys with evidence, such as a card key.

3.16 "Key material": (a) long-term keys only; (b) includes session keys, which the service holds (US-2), contradicting the Secret keys section.

3.17 Failure behaviour 2 and 3, "the message stays encrypted": (a) the US-2 placeholder plus a banner; (b) Mail's raw view.

3.18 User interface: "owner" of banners and recipient markings is the Extension, but the paragraph calls them Mail's own surfaces. Low.

## 4. Missing requirements

4.1 State across several Macs: verified marks, expected keys, preferred keys, keys marked as mine, Autocrypt settings and all settings stay on one Mac, and backups leave out the correspondence store.

4.2 Protecting trust data: where the local keys behind verified marks and source records live, and how cert-d is protected from other software. The threat model covers secret keys only.

4.3 Authenticating the keystore server before sending it signing or decryption requests.

4.4 Header confidentiality on outgoing mail: which headers besides the subject are hidden, and the subject of a reply to a header-protected message.

4.5 Living alongside Mail's own S/MIME.

4.6 Incoming content the project won't handle (LibrePGP v5, no integrity protection, turned-away decodes, unsupported algorithms) has no status or banner.

4.7 Guarding actions that change trust (verify, accept, mark as mine, introducers, turning off Send checks) with authorisation.

4.8 Lookups still running at Send.

4.9 Mail accounts added after Setup. Low.

4.10 Revocation certificates for imported or restored keys, and their backup and removal. Low.

4.11 Missing decision records for weighty defaults, and the promised crypto-backend decision record. Low.

4.12 Glossary gaps: correspondence store, trust policy, introducer, authorisation window, local key, app group, placeholder, soft-key store, OpenPGP card. Low.

## 5. Broken or wrong cross-references

5.1 Conformance rows 4.1.2.2, 6.5 and 9.9 say "Security requirements"; the section is "Security and privacy requirements".

5.2 Conformance row 6.1 points only to Message structure; the rule is also in Security and privacy requirements.

5.3 Early test 9 asks only about the keystore server, but US-16 relies on it for both background items.

5.4 Early test 2 leaves out US-5 and Failure behaviour; early test 14 leaves out US-6.

5.5 Summary: "Tools beyond Mail come in the second", but the key manager and sq sharing are first release.

5.6 Architecture constraints shows "[embedded content: …]" (an export placeholder for the diagram, not a defect in the doc itself).

5.7 How to read relies on the fresh-reader review, which isn't part of the document.

5.8 The Decisions row on MailKit hooks leaves out US-3.

5.9 Licensing: "(the bundle is described in US-16)" — Architecture constraints describes it.

5.10 Setup step 4: "US-10 warns 30 days ahead", but US-10 marks 30 days as proposed.

5.11 Message structure says "test early" without the early test numbers (2 and 4). Low.

## 6. Verdict

Yes, a coherent functional specification could be written from this document alone; it is unusually complete, and its cross-references nearly all resolve. Fix first, in order:

1. The key-change model (1.2, 2.2, 2.3, 2.4, 3.3, 3.4): it breaks on the project's own v6+v4 pairs and on correspondents with more than one key.
2. Which From address is authoritative when headers are protected (1.1).
3. Making Send fail closed consistently: early test 2's fallback, the 100 MB limit and the missing encode deadline (2.9, 2.11, 1.3).
4. Protecting trust state: what turning sharing off covers, where the local keys live, authenticating the keystore server, and state across several Macs (3.2, 4.1 to 4.3).

Then the quick fixes: drop S/MIME from US-3, mark the command-line tool and WKD export as second release in the non-story sections, and correct the section names in the conformance table.
