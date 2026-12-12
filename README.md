# Ruru

Ruru adds OpenPGP to macOS Mail. It lets Mail sign, verify, encrypt and decrypt PGP/MIME mail through a Mail extension, and it keeps keys wherever the user's Sequoia configuration says, with the macOS keychain as the default for secret keys. Every part that touches keys or does cryptography is open source.

A team of AI coding agents builds and maintains Ruru, under the direction of one human maintainer, who owns releases, the signing identity and security decisions.

## Status

The product requirements are at version 1.0, and the implementation plan is a draft. Nothing has been built yet: the plan's first milestones are the foundations and the early tests.

## What's here

- [docs/requirements/requirements.md](docs/requirements/requirements.md): the product requirements. They are authoritative, and every functional specification cites their IDs.
- [docs/requirements/project.md](docs/requirements/project.md): why Ruru exists and how the work is run.
- [docs/requirements/cross-checks.md](docs/requirements/cross-checks.md): the requirements checked against RFC 9787 and against what Mail allows.
- [docs/plan.md](docs/plan.md): the implementation plan, with milestones and success criteria.
- [docs/decisions/](docs/decisions/README.md): the reasons behind requirements, one record each.
- [docs/reviews/](docs/reviews/README.md): the fresh-reader reviews of the requirements.
- [docs/context/](docs/context/README.md): working notes that the agents leave for the next session.
- [AGENTS.md](AGENTS.md): instructions for the agents, and where they start.
- [tools/](tools/): tools for working on the repo, such as check-ids, which checks the requirement IDs used across docs/.
- [tests/](tests/): the tests for the tools, run by `make test` and by CI on Linux and macOS.

The code for the service, the key manager, the command-line tool and the signed keystore server will live here too. The macOS keychain backend for Sequoia's keystore gets a repo of its own, so that it can be offered upstream, and the Mail extension is in a private repo for now.

## Reporting security problems

Please use GitHub's private vulnerability reporting for this repo, not a public issue.

## Licence

Ruru's own open-source code is under the ISC licence (see
[LICENCE](LICENCE)). It is being written mostly with an AI model. It is
not settled whether copyright applies to such code. Where it does, these
are the terms, and where it does not, nothing restricts its use: the end
of LICENCE says so.
