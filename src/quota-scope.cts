import fs = require('node:fs');
import path = require('node:path');

// The 5% reserve protects first-party subscription windows. Relays, gateways and the
// cloud providers have no such windows, and their endpoints usually cannot answer the
// experimental usage query at all, so enforcing it there blocks every prompt forever.
function customBaseUrl(value) {
  if (typeof value !== 'string' || !value.trim()) return false;
  try { return new URL(value.trim()).hostname.toLowerCase() !== 'api.anthropic.com'; }
  catch { return true; }
}

// Same precedence as Claude's own settings: user, project, project local, then managed.
function settingsBaseUrl(home, directory) {
  const files = [path.join(home, '.claude', 'settings.json')];
  if (directory) files.push(path.join(directory, '.claude', 'settings.json'), path.join(directory, '.claude', 'settings.local.json'));
  files.push('/etc/claude-code/managed-settings.json');
  let result = '';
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
  if (customBaseUrl(env.ANTHROPIC_BASE_URL)) return true;
  return customBaseUrl(settingsBaseUrl(home || require('node:os').homedir(), directory));
}

export { customBaseUrl, usesThirdPartyApi };
