# Requirements version 1.0

28 November 2026.

## Where things stand

- The product requirements reached version 1.0 after five fresh-reader reviews. The fifth found no blockers.
- Requirement IDs were added when the requirements moved here, following How to read this document. The Decisions tab became records 0001 to 0040.
- Nothing has been built. A draft implementation plan is in docs/plan.md: eight milestones, M0 to M7, with every requirement assigned to one of them. Specifications are written one milestone ahead of the code, in docs/specs/.

## Undecided

- A Mac running macOS 26 or 27 for testing against Mail: none is available yet, so it is milestone M1, for the maintainer to arrange when it's needed.
- The plan's open questions: where the maintainer's everyday Mail runs for the daily-use criteria, test mail accounts, and CI minutes for the private repo.

- The Mail extension's licence and price, if any (Open questions).
- The names of the two other repos: strandkip/sequoia-keystore-keychain for the keychain backend and strandkip/ruru-mail for the private Mail extension are proposals.

## For the specification writers

- The fifth review lists about 35 points the requirements leave to the specifications. Each can be decided and logged; none is a blocker. See [the fifth review](../reviews/05-fifth-review.md).
- Early tests (ET-1 to ET-26, with gaps) come before the specifications are settled, because each has a fallback that changes the design.
