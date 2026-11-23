// Tiny App Store Connect client shared by the scripts in this folder.
// Same key as ~/.claude/scripts/asc.mjs (claude-cli, App Manager).
import { createPrivateKey, sign } from "node:crypto";
import { readFileSync } from "node:fs";
import { homedir } from "node:os";

const keyId = process.env.ASC_KEY_ID ?? "2CC4BKD329";
const issuer = process.env.ASC_ISSUER_ID ?? "24d95b78-d7f6-4806-b90b-6b7d1202a848";
const keyPath = process.env.ASC_KEY_PATH ?? `${homedir()}/.appstoreconnect/private_keys/AuthKey_${keyId}.p8`;

function token() {
  const b64 = (v) => Buffer.from(typeof v === "string" ? v : JSON.stringify(v)).toString("base64url");
  const now = Math.floor(Date.now() / 1000);
  const unsigned = `${b64({ alg: "ES256", kid: keyId, typ: "JWT" })}.${b64({ iss: issuer, iat: now, exp: now + 1200, aud: "appstoreconnect-v1" })}`;
  const sig = sign("sha256", Buffer.from(unsigned), { key: createPrivateKey(readFileSync(keyPath)), dsaEncoding: "ieee-p1363" }).toString("base64url");
  return `${unsigned}.${sig}`;
}

export async function api(method, path, body) {
  for (let attempt = 0; attempt < 4; attempt++) {
    const res = await fetch(path.startsWith("http") ? path : `https://api.appstoreconnect.apple.com${path}`, {
      method,
      headers: { Authorization: `Bearer ${token()}`, "Content-Type": "application/json" },
      body: body ? JSON.stringify(body) : undefined,
    });
    if (res.status === 429 || res.status >= 500) { await new Promise((r) => setTimeout(r, 2000 * (attempt + 1))); continue; }
    const text = await res.text();
    const json = text ? JSON.parse(text) : {};
    if (!res.ok) { const e = new Error(`${method} ${path} -> ${res.status}: ${JSON.stringify(json.errors ?? json).slice(0, 600)}`); e.status = res.status; e.json = json; throw e; }
    return json;
  }
  throw new Error(`${method} ${path}: retries exhausted`);
}

export async function all(path) {
  let out = [], next = path;
  while (next) { const page = await api("GET", next); out = out.concat(page.data); next = page.links?.next; }
  return out;
}
