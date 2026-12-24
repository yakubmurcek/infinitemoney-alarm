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
| Contact Info > Name | Yes, only in a wake-up challenge (first name they type) | Yes | No | App Functionality |
| Identifiers > User ID | Yes, only in a wake-up challenge (iCloud's per-app id) | Yes | No | App Functionality |
| User Content > Other User Content | Yes, only in a wake-up challenge (wake-up taps, the stake text) | Yes | No | App Functionality |

The last three apply from the first build with the wake-up challenge (`docs/wake-challenge.md`); leave them out of a build without it.

Everything else: not collected (other contact info, health, financial info, location, contacts, browsing
and search history, diagnostics, sensitive info, other data).

Result on the product page: "Data Not Linked to You: Purchases, Identifiers, Usage Data", plus "Data Linked to You: Contact Info, Identifiers, User Content" with the challenge. No "Data Used to Track
You" section.
