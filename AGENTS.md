# Instructions for agents working on Ruru

Read this first. Everything in this repo is public.

The [Strandkip conventions](https://github.com/strandkip/conventions) cover licensing, AI disclosure, languages, tests and writing across the organisation. Read them too; where this file is more specific, it wins.

## Start here

1. [README.md](README.md): what Ruru is, and what's in this repo.
2. This file.
3. The newest note in [docs/context/](docs/context/README.md): where things stand and what to do next.
4. [docs/plan.md](docs/plan.md): the milestone being worked on, and its success criteria.
5. In [docs/requirements/requirements.md](docs/requirements/requirements.md), How to read this document, then the sections the work touches. The records in [docs/decisions/](docs/decisions/README.md) give the reasons behind them.

## What governs the work

- [docs/requirements/requirements.md](docs/requirements/requirements.md) is the authoritative statement of what Ruru does. Cite requirement IDs, such as US-4.3 or AC-25, in specifications, code comments where they help, commit messages and pull requests.
- If the requirements are silent, decide, give the reason, and list the decision for the maintainer's review. If they conflict, flag the conflict rather than resolving it quietly (see How to read this document).
- Requirement IDs, story numbers, early-test numbers, decision-record numbers and milestone numbers are never renumbered or reused. A withdrawn item leaves a gap.
- Functional specifications go in docs/specs/, and each names the version of the requirements it was written against.
- A new decision gets a new record in [docs/decisions/](docs/decisions/README.md), with the next free number.
- The requirements are at version 1.0, which is the signed tag v1.0. A change to what they say is a pull request that edits requirements.md, raises the version in its header line, gives any new requirement the next free ID in its section, and adds or supersedes a decision record where the reason needs one. A fix to formatting alone keeps the version.
- Run [tools/check-ids](tools/check-ids) before opening a pull request that touches the requirements, the plan, a decision record or a specification. It checks that every cited ID exists and that the plan assigns every requirement once.

## How changes are made

- Work through pull requests. Only the maintainer merges.
- For anything the maintainer decides (Governance, in [project.md](docs/requirements/project.md)), including changes to the requirements and the plan, propose the change first and wait for the maintainer's agreement before writing it in.
- Never hold, ask for or commit signing or notarisation credentials, the Sparkle update key, or any other secret. Releases are signed tags, made by the maintainer.
- Never commit real mail. The maintainer's archive stays on the maintainer's own Mac (QA-2), and the committed corpus holds only messages from test accounts and messages made for the purpose (QA-3).
- Ruru writes no cryptography of its own (AC-25). Use Sequoia and the libraries it uses, and ask upstream when something is missing.
- Use only Apple's published interfaces (AC-23).
- Disclose AI assistance in any contribution to an upstream project, following that project's policy.

## Working with the maintainer

- When the maintainer has to do something on GitHub or on a Mac, give the exact steps: where to click, or the exact command to type.
- When troubleshooting by having the maintainer run commands and paste back the output, ask for one thing at a time.
- Ask a question or make an offer once. If the maintainer passes over it, don't keep repeating it.
- When an agent opens a pull request with the maintainer's own GitHub account, GitHub shows the maintainer no Approve button for it. Merging is the approval, and closing the pull request rejects it.

## Environment

- Cloud sessions run on Linux. They can work on documents and on Rust code that doesn't need macOS, but not on the Swift parts, the Xcode projects, or anything that needs the keychain or Mail. That work is built and tested on GitHub's macOS runners, and against Mail on the test Mac (milestone M1).
- If `gh pr create` fails because the GraphQL API is refused, use the REST API instead: `gh api repos/strandkip/ruru/pulls -f title='…' -f head=BRANCH -f base=main -F body=@FILE`.

## Scripts and tools

- Tools for working on the repo go in [tools/](tools/). They must run with macOS's own sh and awk.
- Write shell scripts for POSIX sh, with two-space indents, not tabs. Put `do` on a line of its own under `for`. In `case`, put each pattern on its own line with its commands indented below it, `;;` on a line of its own, and a blank line between arms.
- Use awk rather than perl, and keep to what POSIX awk accepts, with no gawk-only features. macOS's awk is the one true awk, so test with it, or with original-awk on Linux.
- Ruru has no regress suite and no `make test` yet, although strandkip/conventions decision 0007 asks for one: so far the repository is documents and one tool, check-ids, which is run by hand. The exemption ends with the first code of Ruru itself (the service, the key manager, the command-line tool or the keystore server), which comes with its tests and a `make test` that runs them (the maintainer, 12 December 2026; issue 6).

## Working context

- At the end of a session, leave a short note in [docs/context/](docs/context/README.md) for the next one: what changed, what's undecided, and what to do next.
- Notes are curated, never raw transcripts, and fit to publish: no secrets, no details of security problems that aren't fixed yet, nothing about the private Mail extension beyond what the requirements say, and nothing personal about the maintainer.
- Security reports go through GitHub's private vulnerability reporting, never into this repo.

## Writing

- Write in plain British English, as the requirements do.
- Use English plurals, not Latin ones: syllabuses, not syllabi.
- One space after a full stop.

## Review

`.github/workflows/review.yml` has Lumo review each pull request once,
when it is opened or marked ready, as strandkip/conventions decision
0011 describes. Check each finding against the code and answer it by
number before changing anything; add the label `review` to ask again.
Once every finding is answered, add the label `answered`: Lumo then
checks the answers against the code, once, and labels the pull
request `consensus` or `no-consensus` (decision 0012).
