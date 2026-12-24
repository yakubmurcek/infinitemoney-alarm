# Wake-up challenge: design

Written 2026-12-23. Jakub's idea: bet a friend on the wake-up time, tap that you woke up, otherwise you're NGMI, and
everyone who joined sees it.

## Does it make sense?

Yes, small, for one reason: **every challenge has to invite someone who doesn't have the app**. The app's problem is
installs, not features. It is not a moat: dawnflight has a friends' roster with a 6-digit code, Snooze Squad and
LetsRise tell friends about a snooze (App Store listings, read 2026-12-23). What they don't have is the CEO's hour, so
the bet is always on one person's wake time ("Wake at 5:30 like Satya Nadella").

The June research skipped a "friend pact" because it needs accounts. CloudKit removes that: the phone's iCloud is the
account, Apple hosts the data for free, and there is no server to run.

What would prove it wrong: `challenge_created` happens, but `challenge_joined` stays near zero.

## Rules

| Question | Decision | Why |
|---|---|---|
| How long | 7 mornings, starting at the next wake time | Long enough to hurt, short enough to say yes to |
| When a tap counts | 30 min before the alarm to 10 min after | Early risers count; 10 min is up, not a snooze |
| What counts | "I'm up" in the app. The alarm's own Stop doesn't | People stop alarms asleep, and AlarmKit doesn't reliably report a stop |
| Who decides NGMI | Each phone, from a tap that isn't there | Works when the sleeper's phone is off; nothing has to run at 5:40 |
| Time zones | Each friend at their own local time, fixed on joining | "5:30" means 5:30 where you live; alarms are fixed the same way |
| Joining late | Counts from the next alarm; earlier mornings aren't held against you | Invites get answered late |
| Offline tap | Kept, sent when back online; friends see NGMI until then | Honest: they can't know yet |
| The stake | Free text ("Buys breakfast"). The app never touches money | Real-money bets are gambling: App Review 5.3 and the law |
| The loser | Whoever missed the most, once the last window has shut in every zone; ties share it | |
| Own alarm at the same minute | The challenge adds no second one that morning | Two alarms at once ring twice |
| How many | One challenge at a time | Two alarms and two boards is a different app |
| Price | Starting needs Pro, joining is free with its 7 alarms, and skips the quiz and paywall | A price in front of an invite kills the invite |

A changed phone clock beats it. It's a bet between friends, so that is theirs to settle.

## Data

CloudKit public database, container `iCloud.com.infinitemoney.sleeplikeceo`, schema in `cloudkit/schema.ckdb`.

- `WakeChallenge` (record name = the code): person, time, first day, stake.
- `ChallengeMember` (one per friend): first name, time zone, first day, taps.
- Only `challengeCode` is queryable, so nothing can be listed without a code. Only a record's creator can write it, so
  nobody can tap for a friend or delete them.
- Leaving stops the alarms at once and deletes the member record, now or on the next open with a connection.
- A finished challenge keeps the record 14 days, so the loser can't wipe the result by tapping Done.
- Leaving mid-challenge, then rejoining, does wipe earlier misses. Accepted: the deletion promise is worth more, and
  friends notice.

Rejected: Supabase (a server and sign-in to own, for the same result); CKShare (private, but an invite opens only as an
iCloud link, no code to read out, and anyone with write access can edit everyone).

## Before it can ship

1. ~~Create the container~~ Done 2026-12-24: `iCloud.com.infinitemoney.sleeplikeceo` exists (permanent). The dev App ID (`.dev`) uses it, with the profile "CEO Dev iPhone". The store App ID does not have iCloud yet: turn it on, assign the container, then regenerate the "Sleep Like CEO App Store" profile, because the change invalidates it.
2. Deploy the schema to Production in the CloudKit Console. `cloudkit/schema.ckdb` is imported into Development (2026-12-24).
3. Two iPhones on two Apple Accounts: create, join, tap, miss one morning, leave.
4. One real ring: "Check in" on the alarm opens the board, also from a cold start, and "I'm up" silences it.
5. App Privacy answers in App Store Connect (`docs/app-privacy-labels-1.1.md`).

Tests and screenshots without iCloud: `-StubChallenges`, plus `-ChallengeDemo open|missed|done` for a running one.

## Not in this version

Push notifications ("Eva is up"), a tappable invite link, removing someone, history, public groups.
