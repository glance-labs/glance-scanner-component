# The GitLab mirror

`.github/workflows/mirror.yml` pushes `main` and release tags to GitLab, where
`.gitlab-ci.yml` tests the component and publishes each tag to the CI/CD Catalog.

- **Only the mirror should write to GitLab.** `main` and all tags are protected
  there, and only the mirror's deploy key and the person who added it can push
  them.
- **The push is never forced.** If GitLab rejects it, either someone changed the
  mirror by hand, or the key no longer has access. Find out which before you run
  it again.
- **The private key** is the secret `GITLAB_DEPLOY_KEY` in the GitHub environment
  `gitlab`, which only `main` and release tags can use.
- **Releases depend on the person who added the key.** GitLab runs the pipelines
  as that person, so it refuses another maintainer's retry of the release job. If
  they leave the GitLab project, pushes and releases stop.

## Run it by hand

To push `main` without a new commit:

```bash
gh workflow run mirror.yml --repo glance-labs/glance-scanner-component
```

## Replace the deploy key

Do this before the key's owner leaves, or if the key leaks. If it leaked, disable
it on GitLab first. The new owner needs at least the Maintainer role on GitLab.

1. Create a key pair with no passphrase:

   ```bash
   ssh-keygen -t ed25519 -N '' -C 'glance-scanner-component mirror' -f mirror-key
   ```

2. In the GitLab project, under **Settings > Repository**, add `mirror-key.pub` to
   **Deploy keys** with write permissions. Then allow it, in place of the old key,
   under **Protected branches** and **Protected tags**.
3. Replace the secret, then delete both files:

   ```bash
   gh secret set GITLAB_DEPLOY_KEY --repo glance-labs/glance-scanner-component --env gitlab < mirror-key
   rm mirror-key mirror-key.pub
   ```

4. Run the mirror by hand, then disable the old key on GitLab. With nothing new to
   push, the run checks the key but not the protection rules, so watch the next
   merge too.
