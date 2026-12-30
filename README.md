# glance-scanner for GitLab CI/CD

A [CI/CD component](https://docs.gitlab.com/ci/components/) that runs
[glance-scanner](https://github.com/glance-labs/glance-scanner) in a GitLab
pipeline. It scans a project's agent surfaces, such as skills, MCP configs,
hooks and instruction files. It does not scan source code or dependencies: run
[code scanners](https://github.com/glance-labs/glance-scanner#code-scanners) for
those.

## Components

### scan

Add this to `.gitlab-ci.yml`:

```yaml
include:
  - component: gitlab.com/glance-labs/glance-scanner-component/scan@~latest
```

This adds a `glance-scan` job to the `test` stage. It prints the report to the
job log and keeps it as a SARIF artifact, `glance-scanner.sarif`. A high or
critical finding fails the job.

`~latest` picks up every release, including major ones. For a pipeline that
changes only when you change it, use a
[full version or a commit SHA](https://docs.gitlab.com/ci/components/#component-versions)
instead. By default, each component release installs one glance-scanner
version. That version's own npm dependencies resolve within their ranges at install time.

The inputs and their defaults are on the component's page in the
[CI/CD Catalog](https://gitlab.com/explore/catalog/glance-labs/glance-scanner-component), and in
[`templates/scan.yml`](https://github.com/glance-labs/glance-scanner-component/blob/main/templates/scan.yml).

#### Merge requests

The job has no `rules`, so it runs in the same pipelines as your other jobs
without `rules`. To run it in merge request pipelines, set
[`workflow: rules`](https://docs.gitlab.com/ci/yaml/workflow/) for the whole
pipeline, or add rules to this job:

```yaml
glance-scan:
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH
```

A merge request can edit `.glance/baseline.yml` or `.glance/allow.yml` and hide
its own finding. `ignore-tree-config: true` leaves both files unread. Findings
you baselined or allowed then count again:

```yaml
include:
  - component: gitlab.com/glance-labs/glance-scanner-component/scan@~latest
    inputs:
      ignore-tree-config: true
```

#### Several directories

Give each scan its own `job-name`. Two jobs with one name merge into one, and
only the last directory is scanned.

```yaml
include:
  - component: gitlab.com/glance-labs/glance-scanner-component/scan@~latest
    inputs:
      job-name: glance-api
      dir: services/api
  - component: gitlab.com/glance-labs/glance-scanner-component/scan@~latest
    inputs:
      job-name: glance-web
      dir: services/web
```

#### Import findings on GitLab Ultimate

`import-findings: true` adds the findings to the merge request security widget
and the vulnerability report. It needs GitLab Ultimate 19.2 or later. An older
GitLab rejects the pipeline.

```yaml
include:
  - component: gitlab.com/glance-labs/glance-scanner-component/scan@~latest
    inputs:
      import-findings: true
```

GitLab imports a report only from a job that succeeds, so findings don't fail
this job. An incomplete scan still does, and is not imported. For what GitLab
does with the report, see
[the GitLab guide's known limits](https://github.com/glance-labs/glance-scanner/blob/main/docs/integrations/gitlab.md#known-limits).

#### Change the job

To set anything the inputs don't cover, add a job with the same name. GitLab
merges the two. This lets the pipeline pass on findings, but not on an incomplete
scan:

```yaml
glance-scan:
  allow_failure:
    exit_codes: 1
  tags: [my-runner]
```

The job takes `interruptible`, `retry` and `tags` from your pipeline's
`default:`, and nothing else. It also ignores your pipeline's global `variables:`,
except `GIT_SUBMODULE_*`, so it scans the submodules your pipeline fetches.
Either could run the scanned project's code in this job, such as through a
`before_script` or an npm cache inside the project. If the job needs a variable,
such as an npm registry, set it on the job or in the project's CI/CD settings.
Don't point `npm_config_userconfig` at a file in the repository: a merge request
could then choose where the scanner is installed from. If you set another `image`, it needs Node 22.12 or
later, npm and a shell.

#### Exit codes

| Code | Meaning | Job |
| --- | --- | --- |
| 0 | Scan complete, nothing at or above `fail-on` | Passes |
| 1 | Findings at or above `fail-on` | Fails, or passes with `import-findings` |
| 2 | Scan incomplete, bad input, or tool error | Fails |

The job also exits 2 if the project has its own `glance-scanner.sarif` in the
root, because the report goes there.

#### Upgrade from glance-scanner 4

The component installs glance-scanner 5. Its
[changelog](https://github.com/glance-labs/glance-scanner/blob/main/CHANGELOG.md)
lists every change. These can fail a job that passed before:

- **`.glance/baseline.yml`:** an entry with `category` fails the job with exit
  code 2. Write the `rule` and `id` that
  `npx glance-scanner@latest scan --ignore-tree-config --json` prints for each
  finding, because some rules and many ids are new.
- **A link or `@path` import that leads out of `dir`:** the scan is incomplete
  and exits 2. Set `dir` to a folder that holds both ends, or remove the link. A
  link to a session file or a credential file, such as `.env`, always has to go.
- **New rules:** a scan can report findings that it did not before, such as text
  that tells the agent to change its own config.

To stay on glance-scanner 4 for now, set the `version` input to a 4.x release and
keep the old baseline entries.

## Self-managed GitLab

A pipeline can only include components from its own GitLab instance. To use this
one on a self-managed instance,
[mirror the project](https://docs.gitlab.com/ci/components/#use-a-gitlabcom-component-on-gitlab-self-managed).
Or copy the job from the
[GitLab guide](https://github.com/glance-labs/glance-scanner/blob/main/docs/integrations/gitlab.md),
which needs no component.

## Contribute

Open issues and pull requests on
[GitHub](https://github.com/glance-labs/glance-scanner-component). The GitLab
project is a mirror. To report a vulnerability, see
[SECURITY.md](https://github.com/glance-labs/glance-scanner-component/blob/main/SECURITY.md).

```bash
npm ci
npm test
pre-commit run --all-files
```

`npm test` runs the component's script against the trees in `tests/fixtures`. It
needs Node 22.12 or later and network access to npm. After a merge, the pipeline
on GitLab runs the component itself.

For how code reaches GitLab, see
[The GitLab mirror](https://github.com/glance-labs/glance-scanner-component/blob/main/docs/mirror.md).

### Releasing

The tag is a semantic version with no `v`, unlike in our other repositories. In
the catalog, a full version must match the tag exactly, but a partial version
never has a `v`. With a `v` in the tag, users would write `@v<major>.<minor>.<patch>`
but `@<major>.<minor>`. Most components in the catalog leave it out too. The
mirror ignores a tag that starts with `v`, so it never reaches GitLab.

When the pipeline for `main` is green
[on GitLab](https://gitlab.com/glance-labs/glance-scanner-component/-/pipelines), publish a
GitHub release:

```bash
gh release create <version> --target main --generate-notes
```

The tag goes to GitLab, where the pipeline tests it again and publishes it to the
catalog.

## License

Apache-2.0. See [LICENSE](https://github.com/glance-labs/glance-scanner-component/blob/main/LICENSE)
and [NOTICE](https://github.com/glance-labs/glance-scanner-component/blob/main/NOTICE). A copy you share keeps both.
