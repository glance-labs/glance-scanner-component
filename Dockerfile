# Not built: it holds the images for Dependabot to bump. See AGENTS.md, Layout.
# Use only Docker Hub images: Dependabot cannot reach registry.gitlab.com.
FROM node:26-trixie-slim@sha256:a74d637856659a6f5bb7e8e815a0c9c0be1901711ae0d0279c1e8a53e8d0c27e AS scan
FROM gitlab/glab:v1.141.0@sha256:81ed73eacd1fd9d95a5d2e2b259f915beed16a5e8d9d7a5e13f63976ec696578 AS release
