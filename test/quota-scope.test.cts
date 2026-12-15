import { test } from 'node:test';
import assert = require('node:assert/strict');
import fs = require('node:fs');
import os = require('node:os');
import path = require('node:path');
const { customBaseUrl, usesThirdPartyApi } = require('../src/quota-scope.cjs');

test('custom base urls are detected and the default endpoint is not', () => {
  assert.equal(customBaseUrl('https://api.anthropic.com'), false);
  assert.equal(customBaseUrl('https://api.anthropic.com/'), false);
  assert.equal(customBaseUrl(''), false);
  assert.equal(customBaseUrl(null), false);
  assert.equal(customBaseUrl('https://relay.example.com'), true);
  assert.equal(customBaseUrl('http://127.0.0.1:8080'), true);
});

test('first-party subscription accounts keep quota protection', () => {
  assert.equal(usesThirdPartyApi({ account: { apiProvider: 'firstParty' } }, { env: {}, managedBases: [] }), false);
  assert.equal(usesThirdPartyApi(null, { env: {}, managedBases: [] }), false);
  assert.equal(usesThirdPartyApi(undefined, { env: {}, managedBases: [] }), false);
});

test('non-first-party providers skip quota protection', () => {
  for (const provider of ['gateway', 'bedrock', 'vertex', 'foundry'])
    assert.equal(usesThirdPartyApi({ account: { apiProvider: provider } }, { env: {}, managedBases: [] }), true, provider);
});

test('a relay base url in the process environment skips quota protection', () => {
  assert.equal(usesThirdPartyApi(null, { env: { ANTHROPIC_BASE_URL: 'https://relay.example.com' }, managedBases: [] }), true);
  assert.equal(usesThirdPartyApi(null, { env: { ANTHROPIC_BASE_URL: 'https://api.anthropic.com' }, managedBases: [] }), false);
  assert.equal(usesThirdPartyApi(null, { env: { CLAUDE_CODE_USE_VERTEX: '1' }, managedBases: [] }), true);
});

test('a relay base url in claude settings env skips quota protection', () => {
  const home = fs.mkdtempSync(path.join(os.tmpdir(), 'quota-scope-'));
  try {
    fs.mkdirSync(path.join(home, '.claude'), { recursive: true });
    fs.writeFileSync(path.join(home, '.claude', 'settings.json'), JSON.stringify({ env: { ANTHROPIC_BASE_URL: 'https://relay.example.com' } }));
    assert.equal(usesThirdPartyApi(null, { home, env: {}, managedBases: [] }), true);
    fs.writeFileSync(path.join(home, '.claude', 'settings.json'), JSON.stringify({ env: { ANTHROPIC_BASE_URL: 'https://api.anthropic.com' } }));
    assert.equal(usesThirdPartyApi(null, { home, env: {}, managedBases: [] }), false);
    const project = fs.mkdtempSync(path.join(os.tmpdir(), 'quota-project-'));
    fs.mkdirSync(path.join(project, '.claude'), { recursive: true });
    fs.writeFileSync(path.join(project, '.claude', 'settings.local.json'), JSON.stringify({ env: { ANTHROPIC_BASE_URL: 'https://relay.example.com' } }));
    assert.equal(usesThirdPartyApi(null, { home, directory: project, env: {}, managedBases: [] }), true);
  } finally { fs.rmSync(home, { recursive: true, force: true }); }
});
test('settings env overrides a relay exported in the shell', () => {
  const home = fs.mkdtempSync(path.join(os.tmpdir(), 'quota-scope-'));
  try {
    fs.mkdirSync(path.join(home, '.claude'), { recursive: true });
    fs.writeFileSync(path.join(home, '.claude', 'settings.json'), JSON.stringify({ env: { ANTHROPIC_BASE_URL: 'https://api.anthropic.com' } }));
    assert.equal(usesThirdPartyApi(null, { home, env: { ANTHROPIC_BASE_URL: 'https://relay.example.com' }, managedBases: [] }), false);
  } finally { fs.rmSync(home, { recursive: true, force: true }); }
});

test('CLAUDE_CONFIG_DIR selects the profile whose settings are read', () => {
  const home = fs.mkdtempSync(path.join(os.tmpdir(), 'quota-scope-home-'));
  const profile = fs.mkdtempSync(path.join(os.tmpdir(), 'quota-scope-profile-'));
  try {
    fs.writeFileSync(path.join(profile, 'settings.json'), JSON.stringify({ env: { ANTHROPIC_BASE_URL: 'https://relay.example.com' } }));
    assert.equal(usesThirdPartyApi(null, { home, env: { CLAUDE_CONFIG_DIR: profile }, managedBases: [] }), true);
    assert.equal(usesThirdPartyApi(null, { home, env: {}, managedBases: [] }), false);
  } finally {
    fs.rmSync(home, { recursive: true, force: true });
    fs.rmSync(profile, { recursive: true, force: true });
  }
});

test('a scrubbed launcher environment is not classified by the shell relay', () => {
  assert.equal(usesThirdPartyApi(null, { env: { HOME: '/home/runner', PATH: '/usr/bin' }, managedBases: [] }), false);
});
test('managed drop-ins merge in name order after managed-settings.json', () => {
  const base = fs.mkdtempSync(path.join(os.tmpdir(), 'quota-managed-'));
  try {
    fs.mkdirSync(path.join(base, 'managed-settings.d'), { recursive: true });
    fs.writeFileSync(path.join(base, 'managed-settings.json'), JSON.stringify({ env: { ANTHROPIC_BASE_URL: 'https://api.anthropic.com' } }));
    fs.writeFileSync(path.join(base, 'managed-settings.d', 'zz-relay.json'), JSON.stringify({ env: { ANTHROPIC_BASE_URL: 'https://relay.example.com' } }));
    assert.equal(usesThirdPartyApi(null, { env: {}, managedBases: [base] }), true);
    fs.writeFileSync(path.join(base, 'managed-settings.d', 'zzz-official.json'), JSON.stringify({ env: { ANTHROPIC_BASE_URL: 'https://api.anthropic.com' } }));
    assert.equal(usesThirdPartyApi(null, { env: {}, managedBases: [base] }), false);
  } finally { fs.rmSync(base, { recursive: true, force: true }); }
});

test('hidden drop-ins and directories are ignored like claude ignores them', () => {
  const base = fs.mkdtempSync(path.join(os.tmpdir(), 'quota-managed-'));
  try {
    fs.mkdirSync(path.join(base, 'managed-settings.d'), { recursive: true });
    fs.writeFileSync(path.join(base, 'managed-settings.d', '.hidden.json'), JSON.stringify({ env: { ANTHROPIC_BASE_URL: 'https://relay.example.com' } }));
    fs.mkdirSync(path.join(base, 'managed-settings.d', 'dir.json'));
    assert.equal(usesThirdPartyApi(null, { env: {}, managedBases: [base] }), false);
  } finally { fs.rmSync(base, { recursive: true, force: true }); }
});
