# App Privacy answers for 1.1 (draft, not published)

Jakub publishes these in App Store Connect > Sleep Like CEO > App Privacy before submitting 1.1 (each data type
needs its own pass through the wizard, then Publish). They match `App/PrivacyInfo.xcprivacy`,
`PRIVACY_POLICY.md` and `docs/analytics.md`. The app sets `disableGeoIp = true`, so PostHog does no location lookup; "Discard client IP data" in the
PostHog project keeps the IP out of storage. If either is ever off, add Location > Coarse Location.

**Do you or your third-party partners collect data from this app?** Yes.

| Data type | Collected | Linked to the user | Used for tracking | Purpose |
|---|---|---|---|---|
| Usage Data > Product Interaction | Yes | No | No | Analytics |
| Purchases > Purchase History | Yes | No | No | Analytics |
| Identifiers > Device ID | Yes (random install id made by the analytics SDK, no IDFA) | No | No | Analytics |
| Usage Data > Other Usage Data | Yes (PostHog's own privacy manifest declares it: app/OS version, device model, network type) | No | No | Analytics |

Everything else: not collected (contact info, health, financial info, location, contacts, user content, browsing
and search history, diagnostics, sensitive info, other data).

Result on the product page: "Data Not Linked to You: Purchases, Identifiers, Usage Data". No "Data Used to Track
You" section.
