# Security policy

This component runs a security scanner in your pipeline, often on merge requests
from people you don't know. Thank you for helping keep it, and the projects that
run it, safe.

## Supported versions

We fix security issues in the latest release only. If you pin a version or a
commit SHA, update the pin to get the fix.

A vulnerability in glance-scanner itself goes to
[glance-scanner's security policy](https://github.com/glance-labs/glance-scanner/security/policy).
If you can't tell which project it belongs to, report it here.

## Reporting a vulnerability

**Don't report security vulnerabilities through public issues or pull requests,
on GitHub or GitLab.**

Report it privately through GitHub instead:
**[Report a vulnerability](https://github.com/glance-labs/glance-scanner-component/security/advisories/new)**.
That is the only channel.

A good report includes the component version or commit SHA, the `include:` with
its inputs, the files in the scanned project that trigger the issue, and what you
expected to happen. Use test data, and redact tokens from any log you paste.

## What happens next

We are a small team, so these are targets, not guarantees:

- **3 business days:** we acknowledge your report.
- **10 business days:** we tell you whether we accept it, and our plan.
- **90 days:** the longest we aim to take to ship a fix for an accepted issue.

We credit you in the advisory unless you ask us not to. Give us the chance to ship
a fix before you disclose publicly.

## Scope

In scope: anything where a scanned project, or a merge request to it, harms the
pipeline that runs the component, or breaks a promise the README makes. For
example:

- code from the scanned project runs, or changes which glance-scanner gets
  installed (a planted `node_modules`, `.npmrc` or `package.json`)
- the component writes the report through a symlink the scanned project commits
- an input value runs as shell code
- an incomplete scan passes, or its report is imported
- a vulnerability in our mirror, our release path or our own CI

Out of scope, but please open a normal issue:

- **Missed detections and false positives:** report those to
  [glance-scanner](https://github.com/glance-labs/glance-scanner/issues).
- a finding that a merge request hides by editing `.glance/baseline.yml` or
  `.glance/allow.yml`, when the pipeline doesn't set `ignore-tree-config: true`
- issues that need an attacker who can already edit `.gitlab-ci.yml`, the
  project's CI/CD variables or the runner

## Safe harbor

If you act in good faith, test only against your own projects and runners, and
follow this policy, we will not pursue legal action against you.
