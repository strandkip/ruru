# Cross-checks

These restate requirements from the Requirements tab, to check them against RFC 9787 and against what Mail allows. If anything here disagrees with the Requirements tab, the Requirements tab governs, and the disagreement is flagged so the maintainer can fix one or the other. The Requirements tab is [requirements.md](requirements.md).

## RFC 9787 conformance

Ruru aligns fully with [RFC 9787](https://www.rfc-editor.org/rfc/rfc9787.html). Five items depend on Mail behaving as documented, and are marked for early testing; the Early tests table, on the Requirements tab, names each fallback, which would become a documented deviation. One item depends on a Mail setting, which the key manager's setup checklist covers.

| RFC 9787 | Guidance | Where | Status |
| --- | --- | --- | --- |
| 3.1, 6.2.2.1 | Never leak the cleartext of encrypted mail into replies | US-5; Message structure | Meets if tests pass |
| 3.1, 6.4 | A failed signature looks no worse than no signature | US-1 | Meets |
| 6.4 | A signature counts only from a key the user relies on, whose user ID matches the author | US-1, Usable keys | Meets |
| 3.2 | One protection status per message | Message structure | Meets |
| 4.1.2.2 | Never encrypt without integrity protection | Security and privacy requirements | Meets |
| 4.5 | Don't produce footer-wrapped or deeply nested structures | Message structure | Meets |
| 5.1, 9.3 | Implement header protection (RFC 9788) | US-3 | Meets if tests pass |
| 5.2 | Put the signature inside the encryption | US-4 | Meets |
| 5.3 | Offer only unprotected, signed, or signed and encrypted | US-4 | Meets |
| 5.4 | Encrypt replies to encrypted mail | US-5 | Meets if tests pass |
| 6.1 | Show the payload as the body, not the cryptographic layers; keep the status out of the content's reach | Message structure; Security and privacy requirements | Meets |
| 6.2, 6.2.1 | Layers that don't wrap the whole message don't count | Message structure | Meets |
| 6.2.1.1 | Optionally treat signed list mail with a footer as signed, with the footer marked (offered as a setting, off by default) | Message structure | Meets |
| 6.2.2 | Decrypt encrypted parts inside unencrypted messages, kept separate and out of replies | Message structure: decrypted and attached as a separate message. Fallback, if Mail quotes it in replies: left encrypted | Meets if tests pass |
| 6.2.3 | Never validate inline signatures; inline decryption is optional | Goals and non-goals | Meets |
| 6.3 | Keep a forwarded message's protection separate | Message structure | Meets |
| 6.5 | Warn about weak encryption; never show it as encrypted | Security and privacy requirements | Meets |
| 7.2 | Put attachments inside the protection | Message structure | Meets |
| 8.2.1.2, 8.2.1.3 | Help gather certifications (from the second release); generate keys locally; accept secret keys only from the user | US-10 | Meets |
| 8.2.2 | Warn about problems with the user's own keys | US-10 | Meets |
| 8.2.3 | Send the user's key with outgoing mail; protect Autocrypt headers | US-7 | Meets |
| 9.1 | Keep sent copies readable | US-4 | Meets |
| 9.2 | Don't encrypt to expired keys, but still decrypt with them | US-4, US-2 | Meets |
| 9.4.1 | Send each Bcc recipient a separate copy | US-4: encrypted mail can't have Bcc recipients, so their keys are never used; the user sends them separate messages | Meets |
| 9.5 | Encrypt drafts unless the Drafts folder can't be read by an attacker; never sign drafts | Accepted platform limitations: drafts kept on the Mac as required setup (Setup); extensions never see drafts, so never sign them | Meets with setup |
| 9.6 | With mixed recipients, let the user drop those without keys or send unencrypted | US-5 | Meets |
| 9.9 | Block remote content in protected messages; have it removed before sending one | Security and privacy requirements; Message structure (refusal at Send) | Meets if tests pass |

## Accepted platform limitations

Using only published hooks costs two things GPG Mail used to do: setting the sign and encrypt buttons, and encrypting drafts. Warning about plain replies to encrypted mail may be a third, depending on early test 3. The rest of this table is Mail behaviour that any extension has to live with. Sources: GPGTools' [known issues](https://gpgtools.org/sonoma) and [Sequoia notes](https://gpgtools.tenderapp.com/kb/gpg-mail-faq/gpg-mail-and-macos-15-sequoia-14-sonoma-known-issues), and our own crash investigation.

| Limitation | What it means for the user | Mitigation |
| --- | --- | --- |
| The extension can't set the sign and encrypt buttons | The user turns them on for each message; Mail remembers the last setting | Recipients marked as they're typed; a check at Send (US-5) |
| Drafts can't be encrypted | Drafts of encrypted messages are stored in plain text, on the server if Mail keeps drafts there | Required setup: turn off "Store draft messages on the server" for each account, so drafts stay on the Mac. RFC 9787 accepts unencrypted drafts when the Drafts folder can't be read by an attacker (section 9.5) |
| The extension may not know that a reply's original was encrypted | No automatic warning on a plain reply | MailKit does expose the original message on a reply; test early whether it's enough |
| Mail crashes if the extension dies mid-call, then stops sending it messages | One parser bug takes Mail down | Parsing in a separate, crash-contained service; corpus and fuzz testing |
| Messages may go unprocessed when offline or on a poor connection | An encrypted message shows an empty body | Verify early; it may be GPG Mail's own bug |
| Every message goes through the extension, not just PGP ones | A cost on every message | A fast path that returns non-PGP messages untouched |
| An open compose window doesn't see newly imported keys | A restart of Mail is needed | The extension asks the service afresh for every recipient marking and at Send; verify early whether Mail caches anything itself |
| Mail and macOS may keep or show decrypted content: Mail's caches, the Spotlight index, notification previews, Apple Intelligence summaries | Decrypted mail may be stored on disk by Mail, outside Ruru's control | Early test 18 finds out what they keep or show; user documentation says so, and setup recommends which settings to turn off |

## References

**Standards and drafts**

- [RFC 3156: MIME Security with OpenPGP](https://www.rfc-editor.org/rfc/rfc3156)
- [RFC 9580: OpenPGP](https://www.rfc-editor.org/rfc/rfc9580)
- [RFC 9787: Guidance on End-to-End Email Security](https://www.rfc-editor.org/rfc/rfc9787.html)
- [RFC 9788: Header Protection for Cryptographically Protected Email](https://www.rfc-editor.org/rfc/rfc9788.html)
- [RFC 9980: Post-Quantum Cryptography in OpenPGP](https://www.rfc-editor.org/rfc/rfc9980.html)
- [OpenPGP Web Key Directory, draft-koch-openpgp-webkey-service-22](https://datatracker.ietf.org/doc/draft-koch-openpgp-webkey-service/)
- [Autocrypt Level 1](https://autocrypt.org/level1.html)

**Apple**

- [MailKit](https://developer.apple.com/documentation/mailkit)
- [MEMessageSecurityInformation](https://developer.apple.com/documentation/mailkit/memessagesecurityinformation)
- [MEExtensionManager](https://developer.apple.com/documentation/mailkit/meextensionmanager)
- [Storing CryptoKit keys in the keychain](https://developer.apple.com/documentation/cryptokit/storing-cryptokit-keys-in-the-keychain)
- [Sharing access to keychain items among a collection of apps](https://developer.apple.com/documentation/security/sharing-access-to-keychain-items-among-a-collection-of-apps)

**Libraries and tools**

- [Sequoia PGP](https://sequoia-pgp.org/) and [sequoia-wot](https://docs.rs/sequoia-wot/latest)
- [Sequoia keystore backends](https://docs.rs/crate/sequoia-keystore-backend/latest)
- [Sequoia certificate store](https://docs.rs/crate/sequoia-cert-store/latest)
- [Shared OpenPGP Certificate Directory, draft-nwjw-openpgp-cert-d](https://datatracker.ietf.org/doc/draft-nwjw-openpgp-cert-d/)
- [Apple TN3137: On Mac keychains](https://developer.apple.com/documentation/technotes/tn3137-on-mac-keychains)
- [rPGP](https://github.com/rpgp/rpgp)
- [GopenPGP v3](https://github.com/ProtonMail/gopenpgp)
- [OpenPGP interoperability test suite](https://tests.sequoia-pgp.org/)
- [MailGPG](https://github.com/mahaupt/mailgpg)

**GPG Mail**

- [GPGTools home page](https://gpgtools.org/)
- [GPG Mail known issues](https://gpgtools.org/sonoma)
- [GPG Mail on Sequoia and Sonoma: known issues](https://gpgtools.tenderapp.com/kb/gpg-mail-faq/gpg-mail-and-macos-15-sequoia-14-sonoma-known-issues)

**Platforms**

- [macOS Golden Gate release (MacRumors)](https://www.macrumors.com/2026/09/14/apple-releases-macos-golden-gate/)
- [Macs compatible with macOS Tahoe (MacRumors)](https://www.macrumors.com/2025/06/09/macos-tahoe-compatible-macs/)
