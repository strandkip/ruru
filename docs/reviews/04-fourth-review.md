# Fourth fresh-reader report on the Ruru requirements

Counts: section 1, 12 items (1 high); section 2, 6 items; section 3, 12 items; section 4, 5 items; section 5, 7 items.

Read: Requirements tab, every line (prd.md lines 1 to 704). Project tab, every line (prd.md lines 706 to 789). Cross-checks tab, all of it, from the live document (revision 10, returned complete). Decisions tab, all of it, from the live document (revision 6, returned complete).

## 1. Guesses I had to make

1.1 **High** **Who runs authorisation windows for cards and soft keys** (Usable keys: Authorisation; US-8; US-9; Architecture constraints; early tests 15, 17, 20). The window length is "one setting for every key". Screen lock, sleep and the rest end "every window", and there is one window per key per connection. But Ruru writes only the keychain backend: cards and soft keys use Sequoia's stock backends, and early test 17 asks only whether the *keychain* backend can tie a window to a connection. Nothing says whether Ruru changes Sequoia's server or its other backends to enforce windows. Nothing says how the keystore server learns the setting either: early test 15's fallback ("from the service") is a connection the Talks-to table doesn't have. One writer will put the window logic in the keychain backend only, and another will change the server for every backend. Best guess: the window logic lives in Ruru's build of the server and covers every backend, the server reads the setting from the app group, and the change is offered upstream.

1.2 **Medium** **What the expected set does to older signed mail** (Usable keys: Key changes). A rollover successor "takes that key's place", but the document doesn't say whether the predecessor leaves the set. If it does, all earlier mail signed by the predecessor gets the key-change banner. The late-mail rule covers only keys "collected from mail" in messages dated before the set started. It doesn't say what happens when a key already held, but outside the set, signed such a message. Best guess: the predecessor stays in the set, and no signature dated before the set started raises a key-change banner, whichever key made it.

1.3 **Medium** **Is Send blocked when the compose panel lists candidate keys?** (Usable keys: Choosing a key; User interface). "Otherwise the rules above choose the key, and Send isn't blocked" implies that Send is blocked when candidates are listed. But rule 3 always picks a key, and "Refusal at Send" lists no such state. Best guess: Send is refused until I pick a key, and that refusal is added to the list.

1.4 **Medium** **When "the recipients already have" my key** (US-7, Sending; State). My key goes with every signed or encrypted message "unless the recipients already have it", and the correspondence store keeps "whether they have my key". Nothing says how Ruru learns this, whether every recipient must have it, or whether an updated key (a new subkey or expiry date) still counts as had. Best guess: an address has my key once Ruru has sent it the key with its current self-signatures. The key is attached if any To or Cc recipient lacks it.

1.5 **Medium** **What a backup holds, and in what form** (US-11; Setup step 4; State). The file is in "standard OpenPGP form" that "GnuPG can read once it's decrypted", yet it holds settings and the correspondence store, which aren't OpenPGP data. The list of contents leaves out revocation certificates, while Setup makes a new one on restore "from a backup that lacks one", which implies some backups have them. Restore re-creates verified marks, but says nothing of the source records that make keys address-checked, which are also local certifications. Best guess: a passphrase-encrypted OpenPGP message whose plaintext is a container holding a keyring GnuPG can import, the revocation certificates and Ruru's own data. Source records are re-created with the new Mac's local keys, like verified marks.

1.6 **Medium** **Which v6 and post-quantum keys can be made, and when** (Setup step 4; US-12; US-10; Releases). Setup offers "v6 and post-quantum keys" as choices. But in US-12's first step there is no ML-DSA signing, ML-DSA is allowed only on v6 keys, and encrypting always signs, so a v6 post-quantum key made then couldn't be used. Best guess: the first release offers v6 keys with Ed25519 and X25519. Once Sequoia is ready, "post-quantum" means an ML-KEM subkey added to a v4 key. v6 ML-DSA keys come only with the second step, as half of a pair.

1.7 **Medium** **How I choose the message for a MIME-structure report** (US-15; Architecture constraints; Security: Untrusted input). The key manager can't read Mail's files, the extension can't write files, and only the service parses mail. Nothing says how "one message I choose" reaches the service. Best guess: I save the message from Mail and drop the file on the key manager, which passes it to the service.

1.8 **Medium** **What Autocrypt state decides** (State; US-7; Usable keys: Choosing a key). The store keeps each correspondent's Autocrypt state "only for Autocrypt Level 1's rule that the newest header wins, and never affecting trust or the buttons". But no requirement says what winning changes: collected keys simply join the certificate store as unverified, and Choosing a key picks the newest key by its own rule. One writer will use the state to choose among unverified keys, and another only to decide whether to collect a key. Best guess: it only stops an older header from collecting or updating a key that a newer header has superseded, and plays no part in choosing.

1.9 **Low** **Defaults for later keys** (Setup steps 4 and 6; US-8; Settings). Step 6 sets "Defaults for later keys" for storage and sync, but step 4 preselects "step 6's defaults" before step 6 has run. Settings lists storage and sync only for each key, and US-8 says sync is always offered ticked. Best guess: there are two lasting settings, default storage and default sync, starting at the keychain and ticked. They belong in the Settings table, and step 4 shows their starting values.

1.10 **Low** **Per-address settings that don't exist** (State; US-15). State says per-address settings are kept in the correspondence store. Clearing it "never touch[es] my own addresses and settings", and diagnostics give "per-address entries" as counts. Yet the Settings table has no per-address setting, and Decisions rejects the two obvious ones (Autocrypt for each address, a preferred key). Best guess: there are none, and the wording means the store's entries for each correspondent.

1.11 **Low** **An encrypted part inside an unencrypted message when no key is unlocked** (Message structure; US-2; Failure behaviour). Only the case where decryption succeeds is described. The placeholder and Decrypt are defined only for whole messages. Best guess: the part is left as it is, the banner offers Decrypt or asks for the card, and the part is attached as a separate message once it is decrypted.

1.12 **Low** **Early test 16's fallback** (Architecture constraints; Decisions). If the service becomes an XPC service inside the extension, the key manager loses the service it relies on for accepting key changes, Clear, US-13's check, diagnostics counts and card lookups. The correspondence store also has no writer while Mail is closed. Best guess: the key manager runs its own copy of the service code, and the store gets a second writer, with locking.

## 2. Contradictions

2.1 **Unreadable encrypted mail.** US-2 says "An encrypted message the extension can't read ... shows the placeholder with the reason", and banner priority 2 (User interface) always gives the reason. Failure behaviour, Reading 4, says malformed OpenPGP data "is treated as unprotected. With Show Signature Problems on, the banner gives the reason." For a malformed `multipart/encrypted` message, these give different bodies and different banners.

2.2 **Keys on cards.** US-8 says "The storage for each secret key is chosen when it is made or imported: the keychain by default, a card, or Sequoia's own soft-key store." The same bullet, and the stretch goals under Goals and non-goals, say "Moving keys onto a card remains a stretch goal". Choosing a card for a key that is being made or imported is moving it onto a card. Setup step 4's "use a card" means a key already on one, so it isn't affected. US-11's "Restored secret keys go into the storage I choose" has the same problem.

2.3 **My own new key.** Usable keys, Trust levels, says my own keys count as verified "so my signatures show as signed and copies in Sent read back properly". Key changes says "a signature from a key outside the set never shows as signed while the address has a set". Setup step 8 has me send myself an encrypted message, which starts a set for my own address (the set "starts the first time I encrypt to that address"). So a key I make or import later, unless it's a rollover, is outside that set, and mail I sign with it shows as unsigned, with the key-change banner.

2.4 **What the placeholder says.** US-2 and User interface: the placeholder says the message is encrypted and tells me "to choose Decrypt in the banner above". Failure behaviour, Reading 2 and 3, and US-2's "can't read" case use the same placeholder, but there the banner offers Retry, offers to try again, or has no action. The text points to a button that isn't there.

2.5 **Banners on messages protected as a whole.** The first row of Message structure's Reading table gives the banner as "None, unless the subject travelled unencrypted". But other banners also apply to messages whose protection wraps the whole message: US-7's "A banner says when a message added or updated a key", US-1's untrusted-key banner for the signature inside an encrypted message, and the key-change banner.

2.6 **The list of refusals.** User interface says its inventory "gathers every surface the user sees", but its "Refusal at Send" row lacks three refusals required elsewhere. They are a message over 100 MB that needs protection (Security: Untrusted input), a missed Send deadline, and a removed card or cancelled authorisation (Failure behaviour, Sending 6).

## 3. Ambiguities

3.1 **"Otherwise a banner says the sender's key has changed"** (Key changes, When reading). (a) Every signed message from an address that has a set and that doesn't show as signed gets the key-change banner, even when an untrusted key in the set signed it. (b) The key-change banner appears only when the signing key is outside the set, and the untrusted-key banner appears otherwise.

3.2 **A decode turned away because the queue is full** (Architecture constraints: Load; Failure behaviour, Reading 1; banner priority). (a) It counts as "not answering": priority 1, with Retry. (b) It counts as "the service too busy": a priority 2 note with no action, so Details. It's also unclear whether there is a banner at all, since Load says Mail "shows it as it would without the extension".

3.3 **Look up while reading, and "each a setting"** (Security: Network; US-6; Decisions). "The only network traffic is key lookups, key refreshes and update checks, each a setting." (a) The Look up button always works, because I start it, like US-13's check (Decisions: "no setting is needed"). (b) It is turned off along with "Lookups when sending". The same question applies to Setup's lookup by a card's fingerprint.

3.4 **"Encrypted in any way"** (US-5; Goals and non-goals, S/MIME). (a) Only OpenPGP encryption counts, since the extension leaves S/MIME alone and "the Send checks apply only to PGP mail". (b) S/MIME counts too, so a plain reply to S/MIME mail, sent from an address that has a PGP key, is refused.

3.5 **"Encryption is possible"** (US-5). (a) As written: every To and Cc recipient has a trusted key. (b) Encryption would actually succeed: my signing key is reachable and there are no Bcc recipients. Under (a), Mail refuses a plain message because encryption is possible, then refuses the encrypted one because of its Bcc recipients.

3.6 **Recipient markings under "verified only"** (Usable keys: Choosing a key; User interface). The marking shows "the trust level of the chosen key", but the listed states are "Trusted key, with its level; unverified key; key changed; no key". An address-checked key that fails a verified-only policy would be marked (a) trusted, address-checked, or (b) unverified. Neither is right, so a state is missing.

3.7 **Details, and actions it hides** (User interface, banner priority). When the top notice has no action, the button is Details, "listing every notice that applied". (a) The list is text only, so a lower notice's action, such as Look up or Verify, can't be reached. (b) The view offers each notice's action.

3.8 **Which changes need the password or Touch ID** (Usable keys: The trust policy; threat model). "Changing the trust policy and turning off the Send checks" need it. (a) Only the one trust-policy choice and US-5's setting. (b) Also the algorithm floor, which is listed under the trust-policy heading, and other settings that change what shows as signed, such as signed list mail with a footer.

3.9 **The archive corpus test** (Quality, testing and release: Tests). "Every message within the time budget" means (a) the performance budgets (1 ms, or 200 ms plus 100 ms per MB) or (b) the timeout in Failure behaviour. "The maintainer's Mac" means (a) whichever Mac runs a supported macOS or (b) manta, which may not be supported at all.

3.10 **Dismissing the subject banner** (US-2; banner priority 6). The dismissal lasts (a) for that message, remembered across redisplays, though State has nowhere to keep it; (b) only until Mail next redisplays the message; or (c) for that sender, or for good. It's also unclear whether dismissing counts as the banner's action.

3.11 **"Post-quantum protection was possible for part of a message"** (US-12). (a) Some recipients have post-quantum subkeys and some don't. (b) The same, plus the case where the encryption is post-quantum but the signature isn't, which in the first step is every such message.

3.12 **The key in my Autocrypt header** (US-7; US-12; Choosing a key). When a v4 key has both an X25519 and an ML-KEM subkey, "the current encryption subkey" is (a) the post-quantum one, matching "encrypted only to that subkey", or (b) the classical one, which Autocrypt Level 1 peers can use. And when I have several keys for the address, the header carries (a) the signing key (the newest usable one) or (b) every usable key.

## 4. Missing requirements

4.1 **Matching addresses.** User ID matching, expected sets, WKD and the correspondence store all compare addresses, but nothing says how. Nothing covers case, Unicode and IDN forms, display names, or messages with several From addresses or a Sender header.

4.2 **Stored data across upgrades.** "Settings and keys survive upgrades", but nothing covers the correspondence store (expected sets and key-change history), the rolling error files or versions of the keychain schema, or what a downgrade does.

4.3 **The separate message made from a decrypted part.** Message structure attaches a decrypted part "as a separate message", but doesn't say what headers that message gets, what it is called, or how it shows that it came from an encrypted part.

4.4 **Where releases and updates come from.** The private extension repo builds the bundle, but releases are "GitHub releases", the update server that Sparkle checks isn't named, and nothing says whether the daily check happens while the key manager isn't running.

4.5 **Running the command-line tool.** US-14 puts the tool inside the app bundle, but doesn't say how it gets onto the user's PATH, or what git is set to call.

## 5. Broken or wrong cross-references

5.1 US-3: "A reply to such a message uses the protected subject wherever Mail allows it (early test 6)". Early test 6 asks only about Mail's message list, and no test covers replies.

5.2 Architecture constraints, Load: a decode turned away "is checked again when next displayed (early test 21)". Early test 21 asks about decoding again after a placeholder, and its Where column lists only US-2. Its fallback, choosing Decrypt again, doesn't apply to a message that failed open, which has no placeholder.

5.3 US-12: "adding such subkeys to keys (Setup)". Setup only offers post-quantum choices for a new key. Adding a subkey to an existing key is in US-10.

5.4 Early test 15's Where column gives "Architecture constraints, Settings". Neither says that the command-line tool or the keystore server reads the app group's preferences. The fallback ("from the service") also needs connections that the Talks-to table gives neither part.

5.5 Early test 24's Where column lists US-4, which says nothing about S/MIME. Its fallback has setup "explain the choice for each account", but Setup has no step that does this.

5.6 Early test 14's Where column lists US-6, but the behaviour it tests ("the extension asks the service afresh for every recipient marking") is in US-4.

5.7 How to read this document, the Open questions bullet: "The fresh-reader review kept beside this document lists many such points". The review isn't one of the four tabs, so the reader can't see those points or their suggested answers.

All 17 story numbers point to real stories, and no tab refers to the withdrawn early tests 7 or 23.

## 6. Verdict

Nearly. From this document alone, a writer could draft every functional specification except the keystore server's, listing the guesses above as decisions for the maintainer to review. The keystore server's specification needs an answer to 1.1 first. Most of the other items are edge cases in key changes, Send and banners. A writer would have to guess there, and the guesses would change what the user sees.

Fix first, in this order:

1. 1.1: authorisation windows for every backend, and how the keystore server gets the setting.
2. 2.3 with 1.2: expected sets for my own address, rollovers, and older mail.
3. 2.1 with 2.4: what unreadable encrypted mail shows.
4. 1.3 with 2.6: Send refusals, meaning candidate keys and the missing states.
5. 1.5: what a backup holds, and its form.
6. 1.4: when my key is attached.
7. 2.2 with 1.6: which keys can be made where, and when.
8. 3.1 with 3.2: which banner a key change and a full queue get.
9. 1.7 and 1.8, then section 5.
