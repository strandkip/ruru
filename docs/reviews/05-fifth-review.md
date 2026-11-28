# Fifth fresh-reader report on the Ruru requirements

Counts: guesses 14 (0 blockers), contradictions 6 (0 blockers), ambiguities 14 (0 blockers), missing requirements 5 (0 blockers), broken or wrong cross-references 4 (0 blockers). Total: 43 items, no blockers.

What I read: prd.md lines 1 to 786, which is all of the Requirements tab (lines 3 to 702) and all of the Project tab (lines 703 to 786). I read the Cross-checks tab in full (the tool returned it complete, rev 10) and the Decisions tab in full (complete, rev 8). I made no edits.

## 1. Guesses I had to make

1.1 **Spec can decide. Which key starts an expected set, and when** (Usable keys: Key changes). The document says "The set starts the first time I encrypt to that address", but it never says that the key used becomes the first member. It also doesn't say whether "encrypt" means a successful encode at Send or the moment the key is chosen in compose. My guess: the key chosen for that address at the first encode starts the set.

1.2 **Spec can decide. What happens to the old key when a change is accepted** (Usable keys: Key changes). "Accepting adds the new key to the set" but says nothing about the old key. A rollover explicitly keeps the older key; acceptance doesn't say. My guess: the old key stays, as with a rollover, so mail it signed earlier still shows as signed.

1.3 **Spec can decide. Do keys verified without a key-manager action join a set?** (Usable keys; Setup step 4; early test 19). Keys certified in GnuPG arrive "certified by my own key and count as verified". Key changes says verification "through the web of trust" ends a change. But a key joins the set "only when I verify or accept it". My guess: a key that reaches Verified by any route joins an existing set for that address, and only explicit key-manager actions start a new set. Otherwise one GnuPG import would create hundreds of sets.

1.4 **Spec can decide. Rollover scope and how inherited trust is recorded** (Usable keys: Choosing a key, Key changes). Choosing a key applies "rollovers first" in general. Key changes defines a rollover as certification by "a key in the set". The document doesn't say what kind of certification counts, or whether the inherited level is written to the certificate store, where sq would see it. My guess: a rollover needs a valid certification of the shared user ID by a key in the set, and the inherited level is worked out at use time, never stored.

1.5 **Spec can decide. "Newest" key** (Choosing a key; US-7). This could mean the key's creation time or the date Ruru recorded it. US-7 dates collected keys "by the signature's creation time, or by the Date header", which hints at the second. My guess: the primary key's creation time, with the recorded date used only to show where the key came from.

1.6 **Spec can decide. The unlocked check and session-key lifetime for soft-key and card keys** (US-2; Usable keys: Authorisation; US-8; early test 20). Decoding must never make a call that could prompt, and session keys last "as long as the authorisation lasts". But the window covers keychain keys only, and a card may want a PIN or a touch that the keystore can't predict. My guess: during decoding, card keys are always treated as locked, so they show the placeholder and Decrypt. Session keys from soft keys and cards last as long as the keychain window setting.

1.7 **Spec can decide. How long the service lives** (Architecture: the service is "started by launchd on demand"; Authorisation: "one long-lived connection"; US-2: session keys "in the service's memory only"). If the idle service exits, the authorisation window tied to its connection ends and the session keys are lost. My guess: the service stays running while any window or session key is live.

1.8 **Spec can decide. Where the keystore server gets the window setting after a restart** (Authorisation; US-8). "The key manager passes it to the keystore server." But the server starts at login, possibly before the key manager has ever run. My guess: the keychain backend keeps the last value it was given, and defaults to 10 minutes.

1.9 **Spec can decide. Restoring settings and the correspondence store onto a Mac that already has its own** (US-11; US-8: "Each Mac keeps its own settings and correspondence store"). Only merging certificates is specified. Overwriting could roll back expected sets, and taking the union could widen them. My guess: restore adds entries only for addresses missing locally, lists any conflicts, and replacing settings needs authorisation.

1.10 **Spec can decide. Which settings need the password or Touch ID** (Usable keys: "any setting that decides what shows as signed or trusted, or that turns off a Send check"). The document doesn't list them. My guess: the trust policy, the algorithm floor, the list-footer setting, Warn at Send, the "checks addresses" mark on a lookup source (it makes keys address-checked, so trusted by default), lengthening the authorisation window, and restoring settings.

1.11 **Spec can decide. "Whether I've written to them"** (State table). No requirement reads this field. My guess: it marks the addresses I correspond with, for the two-year expiry. Otherwise, drop it and log the decision.

1.12 **Spec can decide. The banner for old mail signed by a trusted key outside the set** (Key changes: Old mail arriving late; US-1). Such a message shows as unsigned, but it is neither a key change nor an untrusted key, so no banner is defined for it. My guess: a trust note saying the key isn't one expected for this address, with an action that opens the key manager.

1.13 **Spec can decide. The command-line tool and trust, in the second release** (US-14; Architecture). The tool reads settings but not the correspondence store. Which trust rules apply to `verify` and to git's gpg-style output isn't said. My guess: the trust policy applies, expected sets don't, and that difference is documented.

1.14 **Spec can decide. How I choose a message for the MIME-structure diagnostic** (US-15). The key manager can't read Mail's files. My guess: I open a saved .eml file in the key manager, or drop one onto it.

## 2. Contradictions

2.1 **Spec can decide. Decisions on cards against Usable keys and US-8.** The Decisions row "My own keys are recognised automatically" says Ruru can tell a key is mine "from its secret key or from a card it has seen". Usable keys says "A key is mine when the keystore can reach its secret key material", and US-8 says that while a card is out its keys "don't count as mine". The Requirements tab should govern, but How to read gives that rule only for Cross-checks, not for Decisions.

2.2 **Spec can decide. Warned or refused?** Decisions says keys that fail the trust policy "are warned about, never refused", and Usable keys says such a key "is allowed with a warning at Send (US-4)". US-4 says "At Send, Mail refuses to send and names them, unless I've acknowledged those keys". US-4's refuse-then-acknowledge is precise, so it governs. Someone reading only Usable keys would build a warning that doesn't block.

2.3 **Spec can decide. How a key leaves this Mac.** US-8 says a key kept to this Mac "leaves only in a backup (US-11)". US-10's first release exports "secret keys protected with a passphrase". Export is a second way out, and US-8 needs correcting.

2.4 **Spec can decide. "Fails open" against the placeholder.** The Failure behaviour preamble says "Reading fails open: the user sees what Mail would show without the extension". Reading items 2 to 4 return a placeholder and a banner, which Mail on its own would never show. The numbered items govern, and "fails open" should be read as "never blocks display".

2.5 **Spec can decide. Testing on manta against the binary's minimum.** Platform targets says "The universal binary's minimum is the oldest supported release", which is macOS 26 today. The same section says "manta tests Intel only on macOS 15", and Quality says the suite runs "on manta for the Intel slice on Sequoia". A build that needs macOS 26 can't run on macOS 15. The specification needs either a separate test build for 15.5, or manta testing only if the stretch goal goes ahead.

2.6 **Spec can decide. Is the Project tab functional or not?** Its introduction says these sections "bind how the work is run, not what the software does". Yet Licensing and costs, under "Requirements", says "The key manager's About window lists the licences of all third-party code", and that the extension "never links Sequoia or the Rust core, and never speaks the keystore protocol". My guess: treat both as binding requirements.

## 3. Ambiguities

3.1 **Spec can decide. "PGP mail" in the Send checks** (Non-goals, S/MIME; US-5; early test 24). (a) Mail with PGP signing or encryption turned on. Under this reading US-5's check, which fires when encryption is off, could never apply. (b) Any mail from a From address with a usable PGP key of mine. My guess is (b).

3.2 **Spec can decide, but it's the most important item here. Encrypt button "unavailable" against "encryption is on"** (US-4, US-5, Failure behaviour). US-4 says the button is unavailable unless every To and Cc recipient has a usable key. US-5 says "If encryption is on but some recipients have no key, Mail refuses". (a) Mail greys the button and turns encryption off. Then adding a Cc without a key after turning encryption on sends plain text, and no check fires, which breaks "nothing is ever sent with less protection than the user asked for". (b) The button greys but stays on, and the refusal applies. No early test asks which of these Mail does. My guess: add an early test. If (a) turns out to be true, report encryption as available whenever my key is in reach, rely on the refusal at Send, and flag that this departs from US-4.

3.3 **Spec can decide. "Unverified key" in the trust note** (User interface, banner priority 3, against US-1). (a) Only keys at the Unverified level get the Verify banner. (b) Any key that fails the trust policy gets it, including an address-checked key under "verified only". US-1 says "a key that isn't trusted", so my guess is (b).

3.4 **Spec can decide. When the subject note shows** (US-2; Message structure table, first row; banner priority 6). (a) Only on encrypted messages whose subject wasn't protected with `hp="cipher"`. (b) On every protected message, including signed-only ones, whose subject always travels in clear. My guess is (a).

3.5 **Spec can decide. "Placeholder" means two things.** The Glossary uses it for the stand-in body of an encrypted message. US-3 and the fallback for early test 6 ("The list shows the placeholder") use it for the `[...]` outer subject. My guess: early test 6 means the subject.

3.6 **Spec can decide. "Preferring post-quantum keys where they exist"** (Usable keys: the trust policy). It's listed as an algorithm floor, but it describes a preference. Choosing a key has no post-quantum step, and the Settings table has no such setting. (a) A switch that reorders keys within a trust level. (b) A rule that refuses classical keys when a post-quantum key exists for the address. My guess is (a).

3.7 **Spec can decide. What "later found" means for a held key** (Usable keys: Trust levels; US-6 refresh). (a) Any fetch counts, including the weekly refresh by fingerprint, if what comes back carries that user ID. (b) Only a lookup by address counts. My guess is (a), for WKD and for keyservers that check addresses.

3.8 **Spec can decide. Key updates from a sender who doesn't match** (US-7, Receiving). "Updates to a key already held merge automatically", but "A key that doesn't match the sender… isn't collected". (a) Updates merge whatever message carries them. (b) They merge only from the key's own sender. My guess is (a), since the held primary key signs them.

3.9 **Spec can decide. Messages over 100 MB** (Security: Untrusted input; Architecture: the fast path). (a) Every message over 100 MB gets the "too large to check" banner. (b) Only those that hit the fast path do. My guess is (b).

3.10 **Spec can decide. The fallback for early test 8** (US-8; threat model). (a) Synced keys still need authorisation, but can't be set to ask on every use. (b) Synced keys can't carry keychain access control at all, so they would go unprompted unless the keystore server enforces prompts itself. The threat model's "needs Touch ID or the password" rules out leaving them unprompted. My guess is (a), with prompts enforced by the keystore server if (b) turns out to be true.

3.11 **Spec can decide. Early tests whose fallback doesn't match "If the answer is no"**. For test 13, "no" is the good outcome, yet the fallback is "Documented as a deviation". Test 10 is a yes-or-no question, but its fallback, "Supported sq releases are listed", answers "which releases?". Test 1's fallback is already the design. My guess: reverse test 13, and read "no" for test 10 as "sq can't share keys", which US-9 would then document.

3.12 **Spec can decide. "Set trust"** (US-10, first release). (a) Marking or unmarking a key as verified. (b) Setting introducer trust, which belongs to the second-release web of trust. My guess is (a).

3.13 **Spec can decide. Order of precedence between sections** (How to read: Conflicts). Only three are ranked: Security over Architecture over the stories. Usable keys, Failure behaviour, Message structure, User interface and Settings have no rank, which matters for 3.2. My guess: rank them between Architecture and the stories, and flag each conflict.

3.14 **Spec can decide. How the web of trust fits the policy** (Usable keys, second release). (a) It is a third policy choice that excludes the other two. (b) It is a switch that adds introducer paths to the Verified level under either policy. Both readings are supported: "with the web of trust on" suggests (b), and "adds a third" suggests (a). My guess is (b).

## 4. Missing requirements

4.1 **Spec can decide. Early test 3 doesn't cover forwards.** US-5's rule with no override covers "A reply to, or forward of" an encrypted message, and depends on early test 3. That test asks only about replies.

4.2 **Spec can decide. Adding or revoking user IDs on my own keys.** Neither release of US-10 includes it. Yet the own-key check warns about a key with "no user ID matching an address I send from", and Setup notices new From addresses.

4.3 **Spec can decide. Setup when Sequoia already holds my keys.** Setup step 4 offers only making or importing a key. A sq user's existing keystore keys would count as mine automatically, but would skip the revocation certificate, the storage choice and the sync offer.

4.4 **Spec can decide. The certificate store or correspondence store being unreachable or corrupt.** Failure behaviour covers only the keystore being out of reach. My guess: reading treats keys as missing, and sending fails closed.

4.5 **Spec can decide. Decrypt with anonymous recipients.** US-2 says such a message is "tried against each of my secret keys" and that the banner "lists the key fingerprints it was encrypted to". It doesn't say which locked keys Decrypt prompts for, in what order, or what is listed when there are no fingerprints.

## 5. Broken or wrong cross-references

5.1 **Refusals at Send** (User interface table). The list "Every refusal that US-4, US-5, Failure behaviour (Sending) and Security and privacy requirements describe" leaves out Message structure. That section holds the refusal for remote content at Send, and the Cross-checks row for section 9.9 cites it as "Message structure (refusal at Send)".

5.2 **The subject-note decision** (Decisions row "The note about an unencrypted subject can't be dismissed"). It cites User interface, which has no dismissal rule for any notice, so the requirement it explains isn't on the Requirements tab. My guess: no notice is dismissible.

5.3 **The Glossary's Rollover and Key change entries** don't say what Key changes says. "A newer key certified by an older one" drops "a key in the set". "A key… taking its place" drops "or signing mail from it".

5.4 **The "Where" column of the Early tests table is incomplete.** Test 18 leaves out Setup, whose step 6 cites it. Test 17 leaves out the threat model, which cites it. This is harmless.

I checked every reference:
- **Early tests:** every number cited on any tab is 2, 3, 4, 5, 6, 8, 9, 10, 15, 16, 17, 18, 19, 20, 21, 22, 24 or 25, and all exist. None cites 7, 11, 12 or 23. Tests 1, 13 and 14 are cited only from the table itself.
- **Stories:** every reference to US-1 to US-17 resolves and says what it claims.
- **Sections and tabs:** every name cited exists.

## 6. Verdict

Yes. A specification writer can work from this document alone. Every gap can be settled and logged under the document's own rule for points it is silent on, so there are no blockers to fix first.

Four items would be worth the maintainer's attention early, because they bear on safety:
1. 3.2: does turning encryption on survive Mail greying the button? This needs an early test.
2. 1.2 and 1.9: how accepting a change, and restoring a backup, change expected sets.
3. 1.10: which settings need Touch ID.
4. 2.1: state that the Requirements tab also governs the Decisions tab.
