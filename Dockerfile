# Not built: it holds the images for Dependabot to bump. See AGENTS.md, Layout.
FROM node:24-trixie-slim@sha256:fc3d17e5f2086c620cceb5410af6a7b1e44e6e3079865fbd991101784c896fe6 AS scan
FROM registry.gitlab.com/gitlab-org/cli:v1.141.0@sha256:81ed73eacd1fd9d95a5d2e2b259f915beed16a5e8d9d7a5e13f63976ec696578 AS release
