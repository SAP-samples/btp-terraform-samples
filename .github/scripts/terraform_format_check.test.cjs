// SPDX-FileCopyrightText: 2026 SAP SE or an SAP affiliate company and btp-terraform-samples contributors
// SPDX-License-Identifier: Apache-2.0

const assert = require('node:assert/strict');
const fs = require('node:fs/promises');
const os = require('node:os');
const path = require('node:path');
const { spawnSync } = require('node:child_process');
const { test } = require('node:test');

async function runWorkflow(t, changedFiles) {
  const root = await fs.mkdtemp(path.join(os.tmpdir(), 'terraform-format-'));
  t.after(() => fs.rm(root, { recursive: true, force: true }));
  const workflow = await fs.readFile(path.join(__dirname, '../workflows/terraform_format_check.yml'), 'utf8');
  for (const input of ['json: "true"', 'escape_json: "false"', 'safe_output: "false"']) {
    assert.ok(workflow.includes(input), 'Missing changed-files input: ' + input);
  }
  assert.ok(workflow.includes('shell: python3 {0}'));
  const script = workflow.split('        run: |\n')[1].replace(/^          /gm, '');
  // Exercise the workflow itself with a recording executable, without shell parsing.
  await fs.writeFile(path.join(root, 'terraform'), [
    '#!/usr/bin/env node',
    "const fs = require('node:fs');",
    'const args = process.argv.slice(2);',
    "fs.appendFileSync(process.env.CALL_LOG, JSON.stringify(args) + '\\n');",
    "process.exit(args.at(-1) === './bad' ? 3 : 0);",
  ].join('\n'), { mode: 0o755 });
  const log = path.join(root, 'calls.jsonl');
  const result = spawnSync('python3', ['-c', script], {
    cwd: root,
    env: { ...process.env, PATH: root + path.delimiter + process.env.PATH, CALL_LOG: log, ALL_CHANGED_FILES: changedFiles },
    encoding: 'utf8',
  });
  assert.ifError(result.error);
  const calls = await fs.readFile(log, 'utf8').catch((error) => {
    if (error.code === 'ENOENT') return '';
    throw error;
  });
  return { ...result, calls: calls.trim().split('\n').filter(Boolean).map(JSON.parse) };
}

test('passes unusual directories as literal paths and prevents option injection', async (t) => {
  const names = ['space dir', '[ab]', '*', '-check=false', 'tab\tdir', 'newline\ndir', "quote'dir", '$(touch PWNED)', '.'];
  const result = await runWorkflow(t, JSON.stringify(names));
  assert.equal(result.status, 0, result.stderr);
  assert.deepEqual(result.calls, names.map((name) => ['fmt', '-check', '-recursive', './' + name]));
});

test('continues checking directories while preserving a previous failure', async (t) => {
  const result = await runWorkflow(t, JSON.stringify(['bad', 'good']));
  assert.equal(result.status, 3, result.stderr);
  assert.deepEqual(result.calls.map((args) => args.at(-1)), ['./bad', './good']);
});

test('invalid JSON fails before invoking Terraform', async (t) => {
  const result = await runWorkflow(t, 'space dir');
  assert.notEqual(result.status, 0);
  assert.deepEqual(result.calls, []);
});
