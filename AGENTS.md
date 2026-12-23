# glance-scanner-component

The GitLab CI/CD component that runs
[glance-scanner](https://github.com/glance-labs/glance-scanner). Public and MIT
licensed. This GitHub repository is the source.
[gitlab.com/glance-labs/glance-scanner-component](https://gitlab.com/glance-labs/glance-scanner-component)
is a push mirror that publishes to the CI/CD Catalog: never commit there.

## Layout

- `templates/scan.yml`: the component, with its inputs, job and script. GitLab
  ships this one file, so the script can't call another file in the repository.
- `.gitlab-ci.yml`: runs on the mirror. Tests the component on real GitLab, then
  releases a tag to the catalog.
- `tests/scan.test.mjs`: runs the component's script on GitHub, before a merge.
- `tests/fixtures/`: trees the tests scan. `.glance/baseline.yml` covers the
  findings planted in them, so the scan of this repository stays green.
- `.github/workflows/mirror.yml`: pushes `main` and release tags to GitLab.
- `package.json` and `Dockerfile`: the glance-scanner version and the image
  digests, for Dependabot to bump. The tests fail until `templates/scan.yml` and
  `.gitlab-ci.yml` match, so copy each bump there in the same pull request.
- `scripts/hooks/`: the repository's own pre-commit hooks. One runs shellcheck on
  the script inside `templates/scan.yml`.
- `docs/mirror-setup.md`: the settings on GitHub and GitLab that the mirror and
  the catalog need.

## Rules

- Write the component's script in POSIX sh: a user can swap in an image without
  bash.
- Pass inputs to the script through `variables:`, never as `$[[ ]]` inside
  `script:`, where the value would be shell code.
- Don't set a shell `trap` in the script. GitLab Runner sets its own on the
  Kubernetes executor.
- Use only job keywords in the component. A global keyword such as `default:`
  or `stages:` would change the user's other jobs.
- Read nothing from the scanned tree except through the scanner, and change nothing
  in it before the scan. Either can let a tree hide a finding.
- Add no `rules:` to the component's job. Without them it runs in whichever
  pipelines the user's other jobs do.
- Don't validate scanner flags in the script: the scanner rejects a bad one with
  exit 2. An input lists `options:` so that the catalog page shows them.
- Exit 1 only for findings. Give any command that can fail an `|| exit 2`.
- A new input needs a `description`, and a test when it changes behavior.
- Workflows reference actions by tag. After adding a workflow or changing a
  `uses:`, run `gh actions-lock` and commit `.github/workflows/actions.lock`.
  Never edit the lockfile by hand.
- Run `pre-commit install` once per clone. Run `npm test` and `pre-commit run
  --all-files` before committing, and never skip a hook with `--no-verify`. CI
  runs both.

## Git

Treat `main` as protected: changes reach it through pull requests that pass
CI, merged by squash. Pull request titles follow Conventional Commits.
