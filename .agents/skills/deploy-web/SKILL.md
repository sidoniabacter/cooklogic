---
name: deploy-web
description: "Commit and push the intended changes to main, build the Flutter web release, and check the live site only if a deployment is actually configured. Use only when the user explicitly invokes /deploy-web."
argument-hint: "[optional deployment target or live URL]"
user-invocable: true
disable-model-invocation: true
---

# Deploy Web

Commit and push the intended changes to `main`, confirm the Flutter web
release builds, and verify the deployed site when a deployment pipeline is
configured. This skill is intentionally slash-only: do not start this workflow
for a plain-text request, mention, or suggestion to deploy.

## Procedure

1. Read `AGENTS.md`, `docs/state.md`, `docs/hard-rules.md`,
   `docs/workflow.md`, `docs/testing.md`, and `docs/conventions.md`. Inspect
   the Git status and diff, the current branch and remote, and the
   repository's deployment configuration (for example a GitHub Actions
   workflow or GitHub Pages settings). Do not expose credentials or put
   secrets in commands, output, or files.
2. Establish the deployment target and published URL from repository
   configuration, GitHub deployment information, or a URL provided by the
   user. Do not guess the URL or assume a deployment pipeline exists. If there
   is no usable remote or identifiable target, stop before committing or
   pushing and explain what is missing.
3. Identify exactly which changes belong to this deployment. Never include
   unrelated or pre-existing work in the commit. If the intended changes
   cannot be separated safely, or overlap with uncommitted work, stop and ask
   the user how to proceed. Do not discard or overwrite anyone's changes.
4. Confirm the current branch is `main`. If it is not, stop and ask before
   switching branches or moving commits. Never force-push, bypass branch
   protections, or change repository settings.
5. Run the checks required by `docs/testing.md`, confirm `flutter analyze`
   reports no issues when it is part of the documented checks, and build the
   web release with `flutter build web` to confirm it compiles. Inspect the
   final diff. If anything fails, stop without committing or pushing and
   report the failures.
6. Stage only the intended files, create a commit following
   `docs/conventions.md`, and push `main` to the configured remote. Do not
   amend existing commits.
7. If a deployment pipeline is configured, wait for it to complete using the
   repository's available deployment status. If deployment fails, report the
   failure and do not claim the site is live. If no pipeline exists, stop
   after the push and say so plainly; do not present a web build as a
   deployment.
8. When a deployment completed, open the confirmed live URL in a browser (or
   run the latest web build locally) and check that the page loads and the
   relevant visible behavior works. Follow the feature spec when one applies;
   do not submit real credentials or perform destructive actions. Report any
   failure explicitly.

## Completion

Report the commit and push result, the `flutter build web` result, deployment
status, the URL checked, and what was verified in the app or browser. Clearly
distinguish completed steps from anything blocked or unverified. Never report
success based only on a successful push.
