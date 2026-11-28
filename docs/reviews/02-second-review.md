# Second fresh-reader report on the PGP for macOS Mail requirements

Counts: section 1 has 16 items (3 high), section 2 has 13, section 3 has 15, section 4 has 6.

I read all 832 lines of /home/claude/freshtest2/prd.md before writing this, and I used no other source. The "fresh-reader review" the document mentions wasn't available to me.

## 1. Guesses I had to make

1. **What "verified" attaches to** (Usable keys trust levels, US-2, US-27). **High.** "Verified" applies to a whole key ("I've marked the key as verified"). "Address-checked" applies to one address, because the State table says it means "certified by a WKD or address-checking keyserver source". US-27 lists what merges into a held key automatically ("new subkeys, later expiry dates and revocations") and says nothing about new user IDs. So if a verified friend's key gains a user ID for someone else's address, does it become verified for that address? My guess: every trust level attaches to one key plus one user ID (as sq links do), and a new user ID starts unverified.

2. **What a key change does when reading** (Usable keys, "Key changes are always flagged"; Threat model, defended item 3; Banner priority). **High.** The document says a change "is noticed when the new key arrives, whether I'm reading or composing", but it only gives the effect at compose and Send. No banner in the priority list is for a key change. Nothing says whether a signature from the new key shows as signed if that key is address-checked. Threat model item 3 depends on "the key-change warning catches a swapped key", yet a swapped WKD key could sign forged mail that shows as signed. My guess: a changed key counts as untrusted for signature status until it is verified, and there is a key-change banner at trust-note priority.

3. **The "every use" setting against decoding without prompts** (US-3, US-13, Settings). **High.** Under "every use" the authorisation window is zero. US-13 says Decrypt "asks once", then Mail redisplays and the message opens "without asking again during the authorisation window". Session keys are kept only "for the length of the authorisation window". The redisplay can't prompt, so the message would come back encrypted again. The document also doesn't say how the service tries a decryption "only if already authorised" through Sequoia's keystore protocol, when the keychain backend or card prompts by itself. My guess: in this mode the Decrypt action keeps that one message's session key in memory until screen lock or sleep, and the service checks the key's unlock state before any decode attempt.

4. **Whether my own keys count as trusted** (Usable keys, US-1, US-5, Setup step 8). **Medium.** Trust levels are defined only "for other people's keys". Read literally, Setup step 8 fails: the self-test could be refused at Send under US-5, or read back as unsigned under US-1. The same goes for copies in Sent. The document also never says which keys are "mine". My guess: a key whose secret part I hold, or that I've marked as mine, counts as verified for its own user IDs.

5. **The encrypt button when I have no usable key** (US-3, US-4). **Medium.** The encrypt button depends only on the recipients. But encrypting "always signs" and always encrypts to the sender's own key. With no usable secret key for From (for example, the card is out), the result is undefined. My guess: the encrypt button is unavailable, with the reason, and this is added to the Refusal at Send list.

6. **Trust after leaving GnuPG** (Summary, the trust-migration stretch goal, Usable keys, US-7). **Medium.** The first release must "replace GPG Mail day to day", but carrying trust over is only a stretch goal, and imported keys are "Unverified". So after migrating, every correspondent who isn't in a WKD or on keys.openpgp.org gets refused at every encrypted Send until each key is verified one by one. This is a scope decision. My guess: certifications my own key made in GnuPG, which come across in its export, count as verified, and the key manager offers to verify many keys at once.

7. **Collecting keys while Mail syncs old mail** (Background, US-27, Usable keys). **Medium.** Mail decodes a 20-year archive in no particular order. The document doesn't say whether keys from old messages are collected at all. It also doesn't say how the "newest key" and key-change rules treat an older key that arrives after a newer one. The likely result is many false key-change flags. Also, the US-27 banner ("added or updated a key") will mostly fire during background sync, when nobody is looking. My guess: compare keys by message date, as Autocrypt does, and never flag an older key as a change.

8. **The keystore server stops, or a stock one takes over** (US-25, Architecture table, Failure behaviour reading item 2). **Medium.** The server is "always running", but nothing says who restarts it if it crashes. Nothing says whether the project replaces a stock server that sq started in the meantime. Nothing says how two servers sharing the soft-key store behave, which can also happen with sharing off, because sq then starts its own server in the standard place. My guess: launchd keeps the server alive, and the key manager detects a stock server and offers to replace it.

9. **"Or use a card" in setup** (Setup step 4, US-26). **Medium.** Managing cards is a stretch goal, so in the first release the card's keys were made elsewhere. A card holds only key material, not the public key with its user IDs. The document doesn't say where that public key comes from. My guess: it is imported from a file or fetched by fingerprint, then matched to the card by fingerprint.

10. **Where revocation certificates are kept** (Setup step 4, US-28, State table). **Medium.** One is made with every key, and "Export Revocation Certificates" exports them later, so they are stored somewhere. The State table says everything the project keeps lives in its listed places "and nowhere else", and lists none for them. They can't go into the certificate store, because merging one would revoke the key. My guess: they go in a separate directory, as sq does, or are made fresh at export time with authorisation. The table also leaves out setup progress and the backup badge.

11. **Notices with no banner slot, and "the message's details"** (User interface). **Medium.** The banner priority list leaves out banners defined elsewhere:
    - inner signed part (Message structure table, row 3)
    - list footer (row 2)
    - forwarded protected message (row 4)
    - deprecated cipher, "decrypted with a warning" (Security)
    - "none of my keys can decrypt it… lists the key fingerprints" (US-13)
    - an attached secret key that "imports nothing and says why" (US-27)
    - key change (item 2 above)

    The document also says "The message's details list everything that applied", but the UI inventory has no surface for those details. As far as I know, MailKit only gives signed messages a signer-details view. My guess: place these notices at priority levels 2 and 5, and show the details in the view a banner action opens.

12. **The OpenPGP passphrase on keys in the keychain** (US-8). **Low.** Each item "holds standard OpenPGP secret key data", but it doesn't say whether that data keeps its passphrase or is stored unlocked behind the keychain's access control. My guess: unlocked once at import, then protected only by the keychain.

13. **Verified marks in backups and on other Macs** (US-28, US-19, State table). **Low.** Marks and key sources are certifications by local keys, which differ on each Mac and are normally non-exportable. US-28 says backups include them "as standard OpenPGP certifications". My guess: Restore re-creates them with the target Mac's local key, after confirmation.

14. **Approval for the service's launch agent** (Setup step 1). **Low.** Setup only covers the keystore server's login item. The service is also a background item that macOS lets the user switch off. My guess: setup registers and explains both.

15. **Which cryptographic backend Sequoia uses** (Architecture, "No cryptography of our own"; Licensing; US-12). **Low.** The choice (Nettle, OpenSSL, RustCrypto or Botan) affects LGPL source duties, reproducible builds and when post-quantum support can arrive. My guess: whichever backend supports RFC 9980 on macOS, recorded in a decision record.

16. **Key manager features post-quantum needs** (US-12, US-7, UI inventory). **Low.** US-12 needs two things: adding an ML-KEM subkey to an existing key, and pairing a v6 key with a v4 key. Neither appears in US-7's feature lists or the key manager's UI states. My guess: both ship with US-12.

## 2. Contradictions

1. **The list-footer exception against the whole-message rule.**
   - Message structure's intro: each message's status "reflects only protection that covers the whole message".
   - Security, "What the user is told": "A message shows as signed or encrypted only when the protection covers the whole message".
   - Threat model: "a signed status only when the whole message is signed".
   - Against these, US-1 allows "one exception for mailing-list footers", and the Message structure table shows "A signed part followed by a footer, in a message with a List-ID header" as "Signed".

   The Conflicts rule ranks Security above the stories but doesn't rank Message structure. The exception also has no limits: nothing defines a footer, and the sender controls List-ID.

2. **The full queue against fail-closed sending.** Architecture "Load" says "when the queue is full, new requests fail open". Failure behaviour says "Sending fails closed: nothing is ever sent with less protection than the user asked for". If encode requests share the queue, these disagree.

3. **Error codes in diagnostics.** Failure behaviour item 8 says "Every failure has an error code that appears in the diagnostics". The State table keeps error codes in "The service's memory only… Nothing on disk". When the service crashes or times out, that memory is lost, and the extension has no files and talks only to the service.

4. **Default for iCloud Keychain sync.** US-8 says keys "stay on this Mac unless the user chooses iCloud Keychain sync". US-19 says sync is offered "ticked by default", and Settings says "Offered, ticked".

5. **The threat model claims too much.**
   - Partly defended item 1 says other software "can't read keychain items or secret keys", and item 2 says "Using the keys needs Touch ID or the password". But US-8 allows "Sequoia's own soft-key store", which is files readable by anything running as the user, and US-3 asks only for "whatever authorisation its storage requires".
   - Defended item 2 says "nothing is looked up while reading", but US-6 has a "Lookups when reading" setting.

6. **Detecting GPG Mail.** Setup step 2 begins "If GPG Mail's extension is on…". US-9 forbids "reading Mail's own files or preferences", and Setup step 5 concedes "The key manager can't read Mail's account settings itself".

7. **RFC 9787 in the first release.** The Summary says the first release is everything needed "to meet RFC 9787". But US-7 puts RFC 9787 section 8.2.1.2 (helping gather certifications) in the second release, while the conformance table marks it "Meets".

8. **Encrypting to myself.** US-4 says mail is "encrypted to the sender's own key", one key. US-12 says "Encrypting to myself uses every key of mine that matches the From address".

9. **Other cryptography code.** Architecture says "Apple's Security framework is the only other one", meaning the only cryptographic library besides Sequoia's. Release says Sparkle updates are "signed with the project's own update key", and Sparkle carries its own EdDSA code.

10. **Switching users.** US-3 says "Screen lock, sleep and switching users end every window". US-13 says session keys clear on "Screen lock and sleep" only.

11. **Network traffic.** Security, "Network", says "The only network traffic is key lookups, key refreshes and update checks". US-17's directory check "fetches each address's key", which is none of those. The Architecture table also gives the key manager no network access, yet Sparkle presumably runs in it.

12. **Importing from GnuPG.** US-7 says Sequoia's import "covers anything GnuPG exports". Goals item 2 says LibrePGP v5 keys "are not supported".

13. **Requirement IDs.** How to read gives "the other binding sections" eight prefixes. But Goals and non-goals, Platform targets, Architecture constraints, User interface and Message structure are binding too and get none, so the specification can't cite them by ID.

## 3. Ambiguities

1. **What a key change is, and when it ends** (Usable keys, US-5, Glossary). Three definitions: a new key arriving (Glossary); a choice "that differs from the key used last time"; and a key "changed since I last wrote to them" (US-5).
   - Reading A: flagged from arrival until verified.
   - Reading B: flagged only until one acknowledged send. That accepts an unverified key for good, against US-5's "To stop the warning for good, the user marks the key as verified".

2. **Rollovers and trust levels.** The Glossary says a rollover "replaces" the old key. Choosing a key, rule 3, applies rollovers only "Within a level".
   - Reading A: the successor inherits the old key's level.
   - Reading B: it keeps its own, usually unverified, level. Rule 2 then keeps choosing the old key until it expires, after which the successor is refused at Send.

3. **"This-Mac-only"** (US-8, US-19, US-28). US-19 treats it as its own mark. US-28 says "This-Mac-only means not synced".
   - Reading A: there are two states, and every unsynced key needs extra confirmation to back up.
   - Reading B: there are three states, and only keys locked to this device need it.

4. **Opening a secret-key file** (US-7, US-27). US-7 says the key manager opens key files "from Finder or from attachments in Mail", and secret keys come "never from mail".
   - Reading A: opening any secret-key file imports nothing; only the Import command does.
   - Reading B: opening from Finder imports and opening from Mail doesn't. That needs the key manager to tell where a file came from.

5. **When lookups "when sending" happen** (US-6, US-4).
   - Reading A: only at Send, so the encrypt button stays off for new recipients.
   - Reading B: as each address is entered, which tells key sources about addresses the user may never send to.

6. **The Autocrypt setting "per address"** (US-16, Settings, State table). Settings says "every address with a usable key", which means my addresses. The State table keeps "the Autocrypt choice for each address" with per-correspondent data, which suggests recipients. It's also unclear whether the setting covers the attached public-key part as well as the header.

7. **"Acceptable key sources"** (Usable keys, Settings).
   - Reading A: it limits only which lookups are made.
   - Reading B: keys already held from excluded sources become unusable too, which overlaps "Collect keys from mail".

8. **The "subject travelled unencrypted" note** (US-14, Message structure). US-14 says "The banner also notes…", which reads as an addition to the encrypted-part banner. Message structure row 1 applies it to any encrypted message. That would put a banner on most mail from GnuPG users.

9. **Gossip** (US-16, US-27). Outgoing recipient keys could go as Autocrypt-Gossip headers or as key parts. On the way in, key parts for other recipients could count as gossip, which is collected when the address has no key, or as non-matching keys, which aren't collected.

10. **Signing in CI** (Project organisation, Governance). "Its CI produces the single signed app bundle" sits against "Robots never hold signing or notarisation credentials". Either CI holds the signing secrets, or the maintainer signs locally. Nobody is named as holding the Sparkle update key.

11. **Supported macOS** (Platform targets). The minimum is "the oldest release in scope", but the table pairs Apple silicon only with macOS 27. It's unclear whether Apple silicon on macOS 26 is supported, and there's no rule for dropping releases later.

12. **A card removed during decryption.** Usable keys requires key material "the keystore can reach right now". That would make the US-13 answer "none of my keys can decrypt it". Failure behaviour item 3 instead names the key and offers Retry.

13. **Failed signatures on inner parts.** Message structure row 3 says the banner gives "whether the signature checked out, whatever the settings". US-2 hides failures unless Show Signature Problems is on.

14. **How long authorisation lasts** (US-3). It could be two options ("5 minutes" or "every use") or a range of durations with 5 minutes as the default.

15. **Rules for surfaces Mail draws.** "Every banner and refusal links to… a user guide" and "never shown by colour alone" are hard to meet there. MailKit banners have one action, refusals are plain text, and Mail draws recipient markings itself. The rules could apply to Mail's own surfaces, or only to the extension's views.

## 4. Missing requirements

1. **Living alongside Mail's own S/MIME.** Nothing covers accounts that have both an S/MIME identity and a PGP key: which one drives the sign and encrypt buttons, and whether the Send checks (US-5, US-15) apply to S/MIME sends.

2. **Updating while Mail is running.** The update replaces the bundle that Mail has the extension loaded from. Nothing says whether Mail must restart, or how an old extension works with a new service and protocol. The release bar ("Mail never crashes because of this software") makes this important.

3. **Other places Mail may expose decrypted mail.** Early test 18 covers caches, Spotlight and Quick Look only. It leaves out Apple Intelligence summaries and categories, new-mail notification previews and Siri suggestions. Nothing says whether the project should prevent this or only document it.

4. **Mail already sent in LibrePGP formats.** Nothing says what the user sees, or whether archived mail must stay readable. An example is OCB-encrypted mail that GnuPG 2.4 sends to keys that advertise support for it.

5. **Using several Macs or moving to a new one.** The correspondence store (preferred keys, key-change history, Autocrypt choices) and settings belong to one Mac and are left out of backups (US-28). Nothing says how they are synced or moved.

6. **Network robustness for lookups.** Nothing covers system proxy settings, captive portals, backing off from keyservers, or caching failed lookups. Failure behaviour item 5 only says the key "counts as missing".

## 5. Verdict

Yes, I could write a coherent functional specification from this document alone. It is unusually thorough on architecture, failure handling and the RFC 9787 mapping, and most of the gaps above fit its rule that the specification decides and lists the decision. Fix the trust model first, because it decides what "signed" means and threat-model item 3 depends on it: what verification attaches to, what a key change does when reading and when it ends, rollovers, and my own keys. Then settle the queue and footer contradictions and the "every use" decryption loop.
