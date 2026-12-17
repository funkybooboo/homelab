# Security Policy

## Reporting a Vulnerability

**Do not report security vulnerabilities through public GitHub issues.**

This repo is public documentation of a private fleet; a defect in
its configurations may affect systems that are running right now.
Report privately, either way works:

- **GitHub private vulnerability reporting** (preferred):
  [Report a vulnerability](https://github.com/funkybooboo/homelab/security/advisories/new)
- **Email**: nate.stott@pm.me

You should receive an acknowledgment within 48 hours; this fleet is
operated by one person in their spare time, so timelines beyond that
are best-effort and will be communicated honestly rather than
promised.

## What to Include

- What the defect is and where it lives (file and line)
- What it exposes or breaks in a fleet built from this repo
- Step-by-step reproduction or proof of concept, if you have it
- Your assessment of impact

## Response Process

| Step | Timeline |
|------|----------|
| Acknowledgment | within 48 hours |
| Validation and triage | within 5 days, best-effort |
| Fix timeline communicated | with the validation reply |
| Fix committed | as soon as the window allows -- fleet changes ride the operator's maintenance windows, and a fix that touches the live fleet is not rushed blindly |

Disclosure after the fix ships is fine; credit in the history
record is offered if you want it.

## How this repo handles secrets

- No live secret is ever committed: credentials live in a private
  vault and materialize as untracked `local/*.env` files, each
  documented by a `.example` sibling.
- Every commit is scanned (pre-commit hook and CI); the one
  historical finding was rotated out within a day and is allowlisted
  with its reason in `.gitleaks.toml`.
- The registry of enforced rules and their proofs is
  [RULEBOOK.md](./RULEBOOK.md).
