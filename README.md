# Solana DeFi Pulse — Dune Analytics Dashboard

A production-ready Dune Analytics dashboard tracking the full picture of Solana DeFi: DEX volume, TVL, top tokens, NFT marketplaces, and wallet growth. Built for the [Dune Wizard Request Program](https://dune.com/wizard-request-program).

## What you get

| # | Query | Purpose |
|---|---|---|
| 01 | `01_dex_volume_by_project.sql` | Daily DEX volume by project (Raydium / Jupiter / Orca / Phoenix / Lifinity / Meteora) |
| 02 | `02_dex_market_share.sql` | DEX market-share donut |
| 03 | `03_top_tokens_by_volume.sql` | Top N tokens by aggregate DEX volume |
| 04 | `04_solana_tvl_trends.sql` | TVL per protocol over time |
| 05 | `05_solana_tvl_total.sql` | Total Solana TVL (area chart) |
| 06 | `06_nft_marketplace_volume.sql` | Daily NFT marketplace volume |
| 07 | `07_nft_market_share.sql` | NFT marketplace share |
| 08 | `08_wallet_activity_daily.sql` | Daily active wallets / tx count / fee burn |
| 09 | `09_defi_active_wallets.sql` | DEX-active wallets with 7-day moving average |
| 10 | `10_new_wallets_cohort.sql` | New DEX traders per day (growth-of-userbase) |
| 11 | `11_kpi_headline_counters.sql` | Single-row 24h KPIs for the counter strip at the top |

The dashboard layout (rows, widget sizes, chart types) is in `dashboard_spec.json`.

---

## Deploying on Dune

### Option A — manual (UI)

1. **Sign in** at [dune.com](https://dune.com).
2. For each `.sql` file in `queries/`:
   - Click **New Query** → choose engine **DuneSQL**.
   - Paste the SQL. Set the dataset to **Solana**.
   - Click **Run** to verify it executes. Save with the filename's title (e.g. `Solana DEX Volume by Project`).
   - **Add parameters** as listed in the SQL header comment (e.g. `time_range` = Number, default `30`).
3. **Build visualizations** on each saved query per `dashboard_spec.json`:
   - On the query page, click **New Visualization** → choose the type (`area`, `bar`, `pie`, `counter`, `table`).
   - Bind the columns indicated in the spec (`x`, `y`, `group_by`, etc.).
4. **Create the dashboard**: click **New Dashboard** → "Solana DeFi Pulse" → drag each visualization in, matching the row/column layout in `dashboard_spec.json`. The Dune grid is 24 columns wide.
5. **Add dashboard-level parameters** (`time_range`, `top_n`) and wire them to each query's parameter input so the user can change the date range across the whole dashboard.
6. Mark the dashboard **Public** and tag it `solana`, `defi`, `dex`, `nft`, `tvl`.

### Option B — Dune API (scripted)

Dune's REST API lets you create queries programmatically. Get your API key from `dune.com/settings/api`. Then for each file:

```bash
curl -X POST https://api.dune.com/api/v1/query \
  -H "X-Dune-API-Key: $DUNE_API_KEY" \
  -H "Content-Type: application/json" \
  -d "$(jq -Rn --arg sql "$(cat queries/01_dex_volume_by_project.sql)" \
                --arg name "Solana DEX Volume by Project" \
                '{name:$name, query_sql:$sql, is_private:false, query_engine:"DuneSQL"}')"
```

The dashboard layout itself isn't part of the public API yet — use the UI for the final assembly.

---

## Tables & schemas used

| Table | Used in | Notes |
|---|---|---|
| `dex_solana.trades` | 01, 02, 03, 09, 10, 11 | Spellbook table normalizing all Solana DEX swaps. `amount_usd` is pre-priced via Dune's oracle. |
| `nft_solana.trades` | 06, 07, 11 | Spellbook table for NFT marketplace fills. `project` is normalized (`magiceden_v2`, `tensorswap`, etc.). |
| `dune.defillama.dataset_protocols_tvl` | 04, 05, 11 | Dune's mirror of the DefiLlama daily TVL snapshot. Filter `chain = 'Solana'`. |
| `solana.transactions` | 08 | Raw transactions. We filter `is_vote = false` and `success = true` to drop validator vote spam. |

Schema reference: <https://docs.dune.com/data-catalog/solana/overview>
Spellbook source: <https://github.com/duneanalytics/spellbook>

---

## Production considerations

- **Credit cost** — queries on `solana.transactions` (#08) are the most expensive. They use partition pruning on `block_time` so credit usage scales linearly with `{{time_range}}`. Default of 30 days is safe; if you raise it, expect proportional cost.
- **`amount_usd` NULLs** — every DEX query filters `amount_usd IS NOT NULL` and adds a `< 1e10` guard to drop occasional oracle blow-ups on illiquid pairs.
- **Refresh cadence** — set each query's refresh schedule to **every 1 hour** in Dune. The headline counter query (#11) can refresh every 15 minutes if you want a near-live feel.
- **Parameter defaults** — `{{time_range}}` defaults to 30 days in most queries, 7 days for market-share queries, 90 for cohort/TVL.
- **Fallback for TVL** — if `dune.defillama.dataset_protocols_tvl` isn't available in your access tier, swap it for `defillama.tvl` (community-maintained, identical schema).

---

## Submitting to the Wizard Request Program

1. Make sure all 11 queries are public and saved under your account.
2. Make sure the dashboard is public, well-titled, and tagged.
3. Submit the dashboard URL via the Wizard Request portal. Mention in your application:
   - Which request bounty this satisfies (or that it's a self-proposed dashboard).
   - The dashboard's unique angle: combined DEX + NFT + TVL + wallet-cohort view in one place, with normalized cross-protocol data and parametric controls.
4. Wizard payouts are **$500–$5,000** depending on bounty tier and dashboard quality.

---

## File layout

```
dune-solana-dashboard/
├── README.md                # this file
├── dashboard_spec.json      # widget layout / chart bindings
└── queries/
    ├── 01_dex_volume_by_project.sql
    ├── 02_dex_market_share.sql
    ├── 03_top_tokens_by_volume.sql
    ├── 04_solana_tvl_trends.sql
    ├── 05_solana_tvl_total.sql
    ├── 06_nft_marketplace_volume.sql
    ├── 07_nft_market_share.sql
    ├── 08_wallet_activity_daily.sql
    ├── 09_defi_active_wallets.sql
    ├── 10_new_wallets_cohort.sql
    └── 11_kpi_headline_counters.sql
```
