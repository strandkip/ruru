# Requirements version 1.0

28 November 2026.

## Where things stand

- The product requirements reached version 1.0 after five fresh-reader reviews. The fifth found no blockers. Version 1.0 is the signed tag v1.0.
- The requirements were drafted in a Claude Doc, which is no longer maintained: this repo is the authoritative copy. Requirement IDs were added when the requirements moved here, following How to read this document, and the doc's Decisions tab became records 0001 to 0040.
- A draft implementation plan is in docs/plan.md: M0 to M7, with every requirement assigned to a milestone, to Throughout or to After the first release. It stays a draft until the maintainer accepts it. tools/check-ids confirms the assignment, and that every cited ID exists.
- Nothing has been built.

## What comes next

For the maintainer, from the plan's Before M0:

- Enrolling in the Apple Developer Program as an individual. The team ID fixes the app group and keychain access group (AC-29).
- Settling the names of the two other repos and creating them.
- Answering the plan's open questions before the milestones they block.
- Arranging the test Mac, milestone M1, when it's needed.
- GitHub Pages and the name ruru.strandkip.nl aren't set up yet. They're needed by M7, for the web page and the update feed.

For the agents:

- M0's two specifications: build, repos and CI, and the extension–service protocol.
- Test plans for the early tests can be written before the M1 Mac exists, starting with ET-16, which decides whether the architecture stands.

## Undecided

- A Mac running macOS 26 or 27 for testing against Mail: none is available yet, so it is milestone M1, for the maintainer to arrange when it's needed.
- The plan's open questions: where the maintainer's everyday Mail runs for the daily-use criteria, and which Mac runs the archive corpus; test mail accounts; and CI minutes for the private repo.
- The Mail extension's licence and price, if any (Open questions).
- The names of the two other repos: strandkip/sequoia-keystore-keychain for the keychain backend and strandkip/ruru-mail for the private Mail extension are proposals.

## For the specification writers

- The fifth review lists about 35 points the requirements leave to the specifications. Each can be decided and logged; none is a blocker. See [the fifth review](../reviews/05-fifth-review.md).
- Early tests (ET-1 to ET-26, with gaps) come before the specifications are settled, because each has a fallback that changes the design.
