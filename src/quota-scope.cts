import fs = require('node:fs');
import os = require('node:os');
import path = require('node:path');

// The 5% reserve protects first-party subscription windows. Relays, gateways and the
// cloud providers have no such windows, and their endpoints usually cannot answer the
// experimental usage query at all, so enforcing it there blocks every prompt forever.
function customBaseUrl(value) {
  if (typeof value !== 'string' || !value.trim()) return false;
  try { return new URL(value.trim()).hostname.toLowerCase() !== 'api.anthropic.com'; }
  catch { return true; }
}

// Claude applies settings env entries on top of the inherited environment. Later files
// win: user, project, project local, then managed. A managed restore of the official
// endpoint therefore undoes a relay exported in the shell.
function effectiveBaseUrl(env, configDir, directory) {
  let result = typeof env.ANTHROPIC_BASE_URL === 'string' ? env.ANTHROPIC_BASE_URL : '';
  const files = [path.join(configDir, 'settings.json')];
  if (directory) files.push(path.join(directory, '.claude', 'settings.json'), path.join(directory, '.claude', 'settings.local.json'));
  for (const base of ['/etc/claude-code', '/Library/Application Support/ClaudeCode']) {
    files.push(path.join(base, 'managed-settings.json'));
    try {
      for (const name of fs.readdirSync(path.join(base, 'managed-settings.d')).filter(n => n.endsWith('.json')).sort()) files.push(path.join(base, 'managed-settings.d', name));
    } catch { /* Without a drop-in directory there is nothing more to merge. */ }
  }
  for (const file of files) {
    try {
      if (!fs.statSync(file).isFile()) continue;
      const value = JSON.parse(fs.readFileSync(file, 'utf8'))?.env?.ANTHROPIC_BASE_URL;
      if (typeof value === 'string') result = value;
    } catch { /* An unreadable settings file simply leaves the previous winner in place. */ }
  }
  return result;
}

function usesThirdPartyApi(init, { home, directory, env = process.env }: { home?: string; directory?: string; env?: NodeJS.ProcessEnv } = {}) {
  const provider = init?.account?.apiProvider;
  if (typeof provider === 'string' && provider && provider !== 'firstParty') return true;
  if (['CLAUDE_CODE_USE_BEDROCK', 'CLAUDE_CODE_USE_VERTEX', 'CLAUDE_CODE_USE_FOUNDRY'].some(name => env[name] && env[name] !== '0' && env[name] !== 'false')) return true;
  const configDir = typeof env.CLAUDE_CONFIG_DIR === 'string' && env.CLAUDE_CONFIG_DIR ? env.CLAUDE_CONFIG_DIR : path.join(home || os.homedir(), '.claude');
  return customBaseUrl(effectiveBaseUrl(env, configDir, directory));
}

export { customBaseUrl, usesThirdPartyApi };
