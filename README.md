# 🚀 SF Org Booster

Turn a bare **scratch org** or **developer org** into something that looks like a real customer org — in one command. Deploys a small **custom data model** (Projects, Tasks, Subscriptions on top of standard Accounts/Contacts/Opportunities) and bulk-loads **realistic, related data** so you can build and test against a populated org instead of an empty one.

Built the Salesforce-native way: metadata in source (SFDX) + an **anonymous Apex** data generator that runs on **any** org — scratch *or* dev.

> Why this exists: scratch and dev orgs start empty and simple, which makes them poor stand-ins for a customer's environment. This gives you a repeatable, version-controlled way to spin up a richer org — custom objects, relationships, and enough volume to actually test list views, reports, roll-ups, and integrations.

---

## What you get

**Custom objects** (layered on standard CRM):

| Object | Key fields | Relationship |
|--------|-----------|--------------|
| `Project__c` | Status, Health, Start/Target dates, Budget | Lookup → Account |
| `Project_Task__c` | Status, Due Date, Effort (hrs) | **Master-detail** → Project |
| `Subscription__c` | Plan, Seats, ARR, Status, Renewal Date | Lookup → Account |

Plus tabs for all three and an `Org_Booster_Access` permission set.

**Generated data** (defaults — tweak the constants in the Apex):
25 Accounts · 100 Contacts · 75 Opportunities · 50 Projects · 25 Subscriptions · 250 Project Tasks — all related.

---

## Quick start

**Prereqs:** [Salesforce CLI](https://developer.salesforce.com/tools/salesforcecli) (`sf`), and Dev Hub enabled for scratch orgs.

### Option A — fresh scratch org (one command)

```bash
git clone https://github.com/srathish/sf-org-booster
cd sf-org-booster
./scripts/setup-scratch.sh                 # creates org, deploys, seeds, opens
# or name it:  ./scripts/setup-scratch.sh my-demo 30
```

### Option B — your existing Developer org / sandbox

```bash
sf org login web --alias my-dev-org        # one-time auth
./scripts/setup-org.sh my-dev-org          # deploys + seeds into it
```

### Generate more data (run as many times as you like)

```bash
sf apex run --file scripts/apex/generate-data.apex --target-org my-dev-org
```

### Clean up

```bash
sf apex run --file scripts/apex/cleanup.apex --target-org my-dev-org
```

Cleanup only removes records tied to the `OB-` tagged Accounts it created — your other data is untouched.

---

## Need a *complex* org? Generate many custom objects

A real customer org has dozens-to-hundreds of custom objects. You don't hand-write
those — you generate the metadata. [`scripts/generate-schema.js`](scripts/generate-schema.js)
stamps out N custom objects (each with a Text/Number/Currency/Date/Checkbox/Picklist
mix plus a lookup that chains the objects into a relationship web) and a permission
set covering them all:

```bash
node scripts/generate-schema.js --count 100     # writes 100 Gen_NNN__c objects
./scripts/setup-org.sh my-dev-org               # deploys curated + generated, seeds data
node scripts/generate-schema.js --count 100 --clean   # remove a previous batch first
```

Generated objects use the `Gen_` prefix (gitignored, so the repo stays clean — they're
reproducible on demand). Flags: `--count`, `--prefix`, `--clean`. Deploying 100+ objects
takes a few minutes and counts against your org's custom-object limit — start smaller to
sanity-check, then scale up.

> Heads-up: synthetic objects give you *breadth* (great for testing list views, deploy
> times, packaging, governor limits) but they're generic — not a specific customer's
> semantics. To mirror a real customer, install representative managed packages or
> `sf project retrieve` metadata from an org you have access to.

## Customize

- **Volume / shape of data** — edit the constants at the top of [`scripts/apex/generate-data.apex`](scripts/apex/generate-data.apex) (`ACCOUNTS`, `CONTACTS_PER_ACCT`, `TASKS_PER_PROJECT`, …).
- **The curated data model** — add fields under [`force-app/main/default/objects/`](force-app/main/default/objects/) (then add them to the permission set), or swap the domain (Projects/Subscriptions) for the industry you're modeling.
- **Bigger data loads** — anonymous Apex handles thousands of rows fine; for tens of thousands, switch to a Batch Apex class or the Bulk API.

## Layout

```
force-app/main/default/
  objects/        Project__c, Project_Task__c, Subscription__c (+ fields)
  tabs/           one tab per object
  permissionsets/ Org_Booster_Access
scripts/
  apex/generate-data.apex   bulk data generator (scratch or dev org)
  apex/cleanup.apex         removes generated data
  setup-scratch.sh          create + deploy + seed a scratch org
  setup-org.sh              deploy + seed an existing org
config/
  project-scratch-def.json  scratch org definition
```

> ℹ️ The metadata targets API 60.0 and standard objects only — no managed-package or licensed-feature dependencies, so it deploys to a stock Developer edition. Validate a deploy in your own org before relying on it; tweak `sourceApiVersion` in `sfdx-project.json` if your org is on a different release.

## License

MIT
