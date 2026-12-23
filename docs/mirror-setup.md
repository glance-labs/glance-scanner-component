# Mirror setup

What a maintainer sets up once, so that `.github/workflows/mirror.yml` can push
to GitLab and GitLab can publish to the CI/CD Catalog.

## The deploy key

GitHub pushes over SSH with a deploy key that can write to one GitLab project.

1. Create a key pair with no passphrase:

   ```bash
   ssh-keygen -t ed25519 -N '' -C 'glance-scanner-component mirror' -f mirror-key
   ```

2. In the GitLab project, go to **Settings > Repository > Deploy keys** and add
   `mirror-key.pub` with **Grant write permissions to this key**. Pipelines run as
   the person who adds it, who needs at least the Maintainer role.
3. Store the private key in the GitHub environment, then delete both files:

   ```bash
   gh secret set GITLAB_DEPLOY_KEY --repo glance-labs/glance-scanner-component --env gitlab < mirror-key
   rm mirror-key mirror-key.pub
   ```

Releases depend on the person who added the key. GitLab runs the mirror's
pipelines as that person, and only that key may create tags, so GitLab refuses
another maintainer's retry of the release job. If that person leaves the GitLab
project, pushes and releases stop. Before they leave, have another maintainer add
a new key, allow it in place of the old one under **Protected branches** and
**Protected tags**, and replace the GitHub secret.

## The GitHub environment

The key is in the `gitlab` environment. Under **Settings > Environments >
gitlab**, allow deployments only from the branch `main` and from tags that match
`*.*.*`. Without that rule, a workflow on any branch can read the key.

## The GitHub repository

Under **Settings > Advanced Security**, turn on **Private vulnerability
reporting**. `SECURITY.md` names it as the only channel.

Under **Settings > Rules > Rulesets**, keep two rulesets:

- **`default`, on `main`:** changes need a pull request with one approval (two if
  Copilot opens it without a person), a squash merge, no CodeQL errors or
  security alerts rated high or critical, and passing `lint`, `test`, `verify`,
  `trufflehog` and `Analyze (actions)` checks. It requires linear history, and
  blocks force pushes and deleting the branch. Organization and repository admins
  can bypass it.
- **`release tags`, on all tags:** only the maintainers team can create, move or
  delete one, because the team is the only one that can bypass it. A tag publishes
  to users, who pin it.

## The GitLab project

- **Settings > General:** set a project description. The catalog requires one.
- **Settings > General > Visibility, project features, permissions:** turn on
  **CI/CD Catalog project**. This needs the Owner role.
- **Settings > Repository > Protected branches:** protect `main`. Allow only the
  deploy key to push, allow no one to merge, and leave force push off.
- **Settings > Repository > Protected tags:** protect `*`, and allow only the
  deploy key to create tags.
- **Settings > General > Visibility, project features, permissions:** turn off
  issues and merge requests, which belong on GitHub.

To push `main` without a new commit, run the workflow by hand:

```bash
gh workflow run mirror.yml --repo glance-labs/glance-scanner-component
```
