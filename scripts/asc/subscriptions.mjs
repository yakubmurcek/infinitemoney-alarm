// Creates (idempotently) the Sleep Like CEO Pro subscription group and its two
// plans in App Store Connect: group + localization, subscriptions +
// localizations, a USD price equalized to every territory, availability
// everywhere, and the 3-day free trial on the yearly plan. Safe to rerun.
// Needs the Paid Apps agreement: without it Apple answers 409
// SUBSCRIPTION_CREATION_NOT_ALLOWED.
//   node scripts/asc/subscriptions.mjs
import { api, all } from "./lib.mjs";

const APP = "6817108927";
const plans = [
  { productId: "com.infinitemoney.sleeplikeceo.pro.annual", name: "Pro Yearly", period: "ONE_YEAR", level: 1, usd: "29.99", trial: "THREE_DAYS",
    display: "Sleep Like CEO Pro, yearly", desc: "Alarms at every routine's hour, bedtimes, new people." },
  { productId: "com.infinitemoney.sleeplikeceo.pro.monthly", name: "Pro Monthly", period: "ONE_MONTH", level: 2, usd: "9.99",
    display: "Sleep Like CEO Pro, monthly", desc: "Alarms at every routine's hour, bedtimes, new people." },
];

let group = (await all(`/v1/apps/${APP}/subscriptionGroups`)).find((g) => g.attributes.referenceName === "Sleep Like CEO Pro");
if (!group) {
  group = (await api("POST", "/v1/subscriptionGroups", { data: { type: "subscriptionGroups", attributes: { referenceName: "Sleep Like CEO Pro" },
    relationships: { app: { data: { type: "apps", id: APP } } } } })).data;
  console.log("created group", group.id);
}
const gl = await all(`/v1/subscriptionGroups/${group.id}/subscriptionGroupLocalizations`);
if (!gl.find((l) => l.attributes.locale === "en-US")) {
  await api("POST", "/v1/subscriptionGroupLocalizations", { data: { type: "subscriptionGroupLocalizations",
    attributes: { name: "Sleep Like CEO Pro", locale: "en-US" },
    relationships: { subscriptionGroup: { data: { type: "subscriptionGroups", id: group.id } } } } });
  console.log("group localization en-US");
}
const existing = await all(`/v1/subscriptionGroups/${group.id}/subscriptions`);
for (const p of plans) {
  let sub = existing.find((s) => s.attributes.productId === p.productId);
  if (!sub) {
    sub = (await api("POST", "/v1/subscriptions", { data: { type: "subscriptions",
      attributes: { name: p.name, productId: p.productId, subscriptionPeriod: p.period, groupLevel: p.level, familySharable: false,
        reviewNote: "Unlocks setting alarms for every person in the app. The paywall appears at the end of onboarding and when tapping 'Wake at' on a person without a subscription." },
      relationships: { group: { data: { type: "subscriptionGroups", id: group.id } } } } })).data;
    console.log("created", p.productId, sub.id);
  }
  const locs = await all(`/v1/subscriptions/${sub.id}/subscriptionLocalizations`);
  if (!locs.find((l) => l.attributes.locale === "en-US")) {
    await api("POST", "/v1/subscriptionLocalizations", { data: { type: "subscriptionLocalizations",
      attributes: { name: p.display, description: p.desc, locale: "en-US" },
      relationships: { subscription: { data: { type: "subscriptions", id: sub.id } } } } });
    console.log("localization", p.productId);
  }
  await price(sub, p.usd);
  await availability(sub);
  if (p.trial) await trial(sub, p.trial);
  console.log(p.productId, sub.id, sub.attributes.state ?? "");
}

async function price(sub, usd) {
  const have = await all(`/v1/subscriptions/${sub.id}/prices?limit=200`);
  if (have.length > 100) { console.log("prices already set:", have.length); return; }
  const points = await all(`/v1/subscriptions/${sub.id}/pricePoints?filter[territory]=USA&limit=200`);
  const base = points.find((pt) => pt.attributes.customerPrice === usd);
  if (!base) throw new Error(`no USA price point ${usd}`);
  const equal = await all(`/v1/subscriptionPricePoints/${base.id}/equalizations?limit=200`);
  let ok = 0;
  for (const pt of [base, ...equal]) {
    try {
      await api("POST", "/v1/subscriptionPrices", { data: { type: "subscriptionPrices",
        attributes: { startDate: null, preserveCurrentPrice: false },
        relationships: { subscription: { data: { type: "subscriptions", id: sub.id } },
          subscriptionPricePoint: { data: { type: "subscriptionPricePoints", id: pt.id } } } } });
      ok++;
    } catch (e) { if (e.status !== 409) console.log("price", e.message.slice(0, 160)); }
  }
  console.log(`prices ${usd}: ${ok} territories`);
}

async function availability(sub) {
  try {
    const territories = (await all("/v1/territories?limit=200")).map((t) => ({ type: "territories", id: t.id }));
    await api("POST", "/v1/subscriptionAvailabilities", { data: { type: "subscriptionAvailabilities",
      attributes: { availableInNewTerritories: true },
      relationships: { subscription: { data: { type: "subscriptions", id: sub.id } },
        availableTerritories: { data: territories } } } });
    console.log("availability:", territories.length);
  } catch (e) { console.log("availability", e.message.slice(0, 200)); }
}

async function trial(sub, duration) {
  const have = await all(`/v1/subscriptions/${sub.id}/introductoryOffers?limit=200`);
  if (have.length > 100) { console.log("trial already set:", have.length); return; }
  const territories = await all("/v1/territories?limit=200");
  let ok = 0;
  for (const t of territories) {
    try {
      await api("POST", "/v1/subscriptionIntroductoryOffers", { data: { type: "subscriptionIntroductoryOffers",
        attributes: { duration, offerMode: "FREE_TRIAL", numberOfPeriods: 1 },
        relationships: { subscription: { data: { type: "subscriptions", id: sub.id } },
          territory: { data: { type: "territories", id: t.id } } } } });
      ok++;
    } catch (e) { if (e.status !== 409) console.log("trial", t.id, e.message.slice(0, 160)); }
  }
  console.log(`trial ${duration}: ${ok} territories`);
}
console.log("group", group.id);
