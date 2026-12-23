// Runs in .gitlab-ci.yml after the component's jobs, and checks how each ended.
import assert from 'node:assert/strict';

const { CI_API_V4_URL, CI_PROJECT_ID, CI_PIPELINE_ID, CI_JOB_TOKEN } = process.env;
const url = `${CI_API_V4_URL}/projects/${CI_PROJECT_ID}/pipelines/${CI_PIPELINE_ID}/jobs?per_page=100`;
const response = await fetch(url, { headers: { 'JOB-TOKEN': CI_JOB_TOKEN } });
assert.ok(response.ok, `GET ${url}: ${response.status}`);

const jobs = (await response.json()).filter((job) => job.stage === 'test');
assert.deepEqual(Object.fromEntries(jobs.map((job) => [job.name, job.status])), {
  'glance-scan': 'success',
  'test-ignore-tree-config': 'failed',
  'test-clean': 'success',
  'test-findings': 'failed',
  'test-import-findings': 'success',
  'test-incomplete': 'failed',
});
