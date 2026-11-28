# How to run a fresh-reader review

A fresh-reader review asks one question: could the functional specifications be written from the requirements alone? The reader has no context beyond the documents, so whatever they have to guess at is something the documents don't say.

Run one before tagging a new version of the requirements, and after any change that adds a story or rewrites one.

## The reader

An agent that hasn't seen the work being reviewed: no access to the session that wrote the change, the pull request discussion, earlier reviews or the code. Give it only the files and the brief below.

## The brief

> You are reading the product requirements for Ruru, an OpenPGP extension for macOS Mail, for the first time. Read docs/requirements/requirements.md, docs/requirements/project.md, docs/requirements/cross-checks.md and the records in docs/decisions/ in full, and nothing else. Don't edit anything.
>
> Your question: could a team write the functional specifications from these documents alone? Report what stands in the way, in six numbered sections:
>
> 1. Guesses I had to make: places where you had to guess what was meant, and your guess.
> 2. Contradictions: places where two parts of the documents disagree.
> 3. Ambiguities: wording that supports more than one reading.
> 4. Missing requirements: things a specification would need that the documents don't cover.
> 5. Broken or wrong cross-references: references, requirement IDs and links that point to the wrong place or nowhere.
> 6. Verdict: whether the specifications could be written from these documents, and what would have to change first.
>
> Number each item within its section (1.1, 1.2 and so on). Start each with **Blocker** or **Spec can decide**, then a short title, then the section and requirement IDs it concerns. A blocker is something a specification writer can't reasonably decide alone, or where a wrong guess would be unsafe. Quote no more than you need. Begin the report with the number of items and blockers in each section, and say exactly what you read.

## Afterwards

1. Save the report as the next file in this directory, such as 06-sixth-review.md, and add it to the table in [README.md](README.md) with what it reviewed and its verdict.
2. Answer it with a round of proposed changes, by pull request, for the maintainer to agree before anything goes in.
3. List the items left for the specification writers in the current note in [docs/context/](../context/README.md).
