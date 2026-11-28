# Instructions for agents working on Ruru

Read this first, then start from [docs/](docs/). Everything in this repo is public.

## What governs the work

- [docs/requirements/requirements.md](docs/requirements/requirements.md) is the authoritative statement of what Ruru does. Cite requirement IDs, such as US-4.3 or AC-25, in specifications, code comments where they help, commit messages and pull requests.
- If the requirements are silent, decide, give the reason, and list the decision for the maintainer's review. If they conflict, flag the conflict rather than resolving it quietly (see How to read this document).
- Requirement IDs, story numbers, early-test numbers and decision-record numbers are never renumbered or reused. A withdrawn item leaves a gap.
- Functional specifications go in docs/specs/, and each names the version of the requirements it was written against.
- A new decision gets a new record in [docs/decisions/](docs/decisions/README.md), with the next free number.

## How changes are made

- Work through pull requests. Only the maintainer merges.
- Never hold, ask for or commit signing or notarisation credentials, the Sparkle update key, or any other secret. Releases are signed tags, made by the maintainer.
- Ruru writes no cryptography of its own (AC-25). Use Sequoia and the libraries it uses, and ask upstream when something is missing.
- Use only Apple's published interfaces (AC-23).
- Disclose AI assistance in any contribution to an upstream project, following that project's policy.

## Working context

- At the end of a session, leave a short note in [docs/context/](docs/context/README.md) for the next one: what changed, what's undecided, and what to do next.
- Notes are curated, never raw transcripts, and fit to publish: no secrets, no details of security problems that aren't fixed yet, nothing about the private Mail extension beyond what the requirements say, and nothing personal about the maintainer.
- Security reports go through GitHub's private vulnerability reporting, never into this repo.

## Writing

- Write in plain British English, as the requirements do.
- One space after a full stop.
