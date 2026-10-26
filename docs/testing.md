# Testing

How to check that something works. Read this before saying that it does.

## The quick check

```
bin/check          macOS, Linux, Git Bash
bin\check.cmd      Windows (cmd or PowerShell)
```

Out of the box, bin/check verifies the agent configuration: AGENTS.md is
complete and stays short, every document in docs/ has its line in AGENTS.md
and every line points to a file that exists, CLAUDE.md and
.github/copilot-instructions.md point to AGENTS.md instead of copying it.

The login and home-page browser tests run with `npm test` and are included in
`bin/check`, so one command still answers "is it green?".

## Rules

- "Done" is said only after bin/check is green and the behaviour was tried by hand.
- A failing test is reported, not removed or rewritten to pass.

The credentials are public demo values checked in client-side JavaScript, not
real authentication.

Run `npm test` to test login validation, credential handling, field-error
clearing, demo-account disclosure, password visibility, navigation, and
browser/page errors. The tests open `login.html` directly; no server is
required.

The credentials are public demo values checked in client-side JavaScript, not
real authentication. The tests do not represent production authentication.
