// Uploads one App Review screenshot to each subscription (needed to leave
// MISSING_METADATA). node scripts/asc/review-screenshot.mjs <png>
import { api } from "./lib.mjs";
import { readFileSync } from "node:fs";
import { createHash } from "node:crypto";
import { basename } from "node:path";

const file = process.argv[2];
if (!file) { console.error("usage: review-screenshot.mjs <png>"); process.exit(2); }
const bytes = readFileSync(file);
const subs = (await api("GET", "/v1/subscriptionGroups/22601149/subscriptions")).data;
for (const sub of subs) {
  const have = await api("GET", `/v1/subscriptions/${sub.id}/appStoreReviewScreenshot`).catch(() => null);
  if (have?.data) { console.log(sub.attributes.productId, "already has one"); continue; }
  const r = (await api("POST", "/v1/subscriptionAppStoreReviewScreenshots", { data: { type: "subscriptionAppStoreReviewScreenshots",
    attributes: { fileName: basename(file), fileSize: bytes.length },
    relationships: { subscription: { data: { type: "subscriptions", id: sub.id } } } } })).data;
  for (const op of r.attributes.uploadOperations) {
    const res = await fetch(op.url, { method: op.method, headers: Object.fromEntries(op.requestHeaders.map((h) => [h.name, h.value])),
      body: bytes.subarray(op.offset, op.offset + op.length) });
    if (!res.ok) throw new Error(`upload ${res.status}`);
  }
  await api("PATCH", `/v1/subscriptionAppStoreReviewScreenshots/${r.id}`, { data: { type: "subscriptionAppStoreReviewScreenshots", id: r.id,
    attributes: { uploaded: true, sourceFileChecksum: createHash("md5").update(bytes).digest("hex") } } });
  console.log(sub.attributes.productId, "screenshot uploaded");
}
const after = (await api("GET", "/v1/subscriptionGroups/22601149/subscriptions")).data;
for (const s of after) console.log(s.attributes.productId, s.attributes.state);
