# Not built: it holds the images for Dependabot to bump. See AGENTS.md, Layout.
FROM node:25-trixie-slim@sha256:aabbe39553d15ede8a97cc60c9e1a97034ff772afcf696ea42b94e7f5f2ec71b AS scan
FROM registry.gitlab.com/gitlab-org/cli:v1.141.0@sha256:81ed73eacd1fd9d95a5d2e2b259f915beed16a5e8d9d7a5e13f63976ec696578 AS release
