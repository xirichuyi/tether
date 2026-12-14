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
  assert.equal(usesThirdPartyApi({ account: { apiProvider: 'firstParty' } }, { env: {} }), false);
  assert.equal(usesThirdPartyApi(null, { env: {} }), false);
  assert.equal(usesThirdPartyApi(undefined, { env: {} }), false);
});

test('non-first-party providers skip quota protection', () => {
  for (const provider of ['gateway', 'bedrock', 'vertex', 'foundry'])
    assert.equal(usesThirdPartyApi({ account: { apiProvider: provider } }, { env: {} }), true, provider);
});

test('a relay base url in the process environment skips quota protection', () => {
  assert.equal(usesThirdPartyApi(null, { env: { ANTHROPIC_BASE_URL: 'https://relay.example.com' } }), true);
  assert.equal(usesThirdPartyApi(null, { env: { ANTHROPIC_BASE_URL: 'https://api.anthropic.com' } }), false);
  assert.equal(usesThirdPartyApi(null, { env: { CLAUDE_CODE_USE_VERTEX: '1' } }), true);
});

test('a relay base url in claude settings env skips quota protection', () => {
  const home = fs.mkdtempSync(path.join(os.tmpdir(), 'quota-scope-'));
  try {
    fs.mkdirSync(path.join(home, '.claude'), { recursive: true });
    fs.writeFileSync(path.join(home, '.claude', 'settings.json'), JSON.stringify({ env: { ANTHROPIC_BASE_URL: 'https://relay.example.com' } }));
    assert.equal(usesThirdPartyApi(null, { home, env: {} }), true);
    fs.writeFileSync(path.join(home, '.claude', 'settings.json'), JSON.stringify({ env: { ANTHROPIC_BASE_URL: 'https://api.anthropic.com' } }));
    assert.equal(usesThirdPartyApi(null, { home, env: {} }), false);
    const project = fs.mkdtempSync(path.join(os.tmpdir(), 'quota-project-'));
    fs.mkdirSync(path.join(project, '.claude'), { recursive: true });
    fs.writeFileSync(path.join(project, '.claude', 'settings.local.json'), JSON.stringify({ env: { ANTHROPIC_BASE_URL: 'https://relay.example.com' } }));
    assert.equal(usesThirdPartyApi(null, { home, directory: project, env: {} }), true);
  } finally { fs.rmSync(home, { recursive: true, force: true }); }
});
