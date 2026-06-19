# Dentite Weekly MER Dashboard — Build & Data Record

**Reporting week:** Jun 8–14, 2026 · **Baseline:** Jun 1–7, 2026 (for WoW trend)
**Built:** 2026-06-19

## Files

| File | What it is |
|------|------------|
| `dentite-mer-dashboard.html` | The dashboard (self-contained HTML — all CSS/SVG inline, no external assets) |
| `Dentite-MER-Dashboard-Jun8-14.pdf` | Print-optimized PDF export |
| `build-pdf.sh` | Regenerates the PDF from the HTML via headless Chrome |
| `client-dentite-site/index.html` | Copy of the dashboard for GitHub Pages (identical file) |
| `client-dentite-site/.nojekyll` | Tells GitHub Pages to serve the HTML as-is |
| `DATA-SOURCES.md` | This file |

## How it was built
1. Pulled data live via MCP tools (no CSV/exports — see queries below).
2. Hand-authored `dentite-mer-dashboard.html`.
3. Rendered the PDF with `build-pdf.sh`.

There is **no data-fetch script** — the data came from MCP tool calls. The exact
calls are documented below so the numbers are reproducible.

---

## Data pulls (tool + parameters)

### 1. Meta Ads — GoMarble `facebook_get_adaccount_insights`
Account `act_834839459305344`. Two calls:

- **Daily, both weeks:** `level=account`, `time_increment=1`,
  `time_range={"since":"2026-06-01","until":"2026-06-14"}`,
  `fields=["spend","actions","action_values"]`
- **New vs returning (current week):** `level=account`,
  `time_range={"since":"2026-06-08","until":"2026-06-14"}`,
  `breakdowns=["user_segment_key"]`, same fields.

**Revenue rule:** only the **"Completed Order"** custom conversion is used —
action type `offsite_conversion.custom.1406480477793873` (value) and
`offsite_conversion.fb_pixel_custom.Completed_Order` (count).
Page View / Cart / Checkout custom events are excluded.

Week totals: spend **$3,451.03**, Completed Order value **$2,745.07**,
Completed Orders **29** → Meta ROAS **0.80×**.

### 2. Google Ads — GoMarble `google_ads_run_gaql`
Customer `2627376338`:
```sql
SELECT segments.date, metrics.cost_micros, metrics.conversions, metrics.conversions_value
FROM customer
WHERE segments.date BETWEEN '2026-06-01' AND '2026-06-14'
ORDER BY segments.date
```
Week totals: cost **$2,687.74**, conv value **$4,450.92**, conversions **37.9**
→ Google ROAS **1.66×**.

### 3. Shopify (DTC store) — GoMarble `shopify_run_analytics_query`
Account `1db37c-48.myshopify.com`, `dataset=sales`, `timeseries=day`,
`start_date=2026-06-01`, `end_date=2026-06-14`,
`metrics=["total_sales","net_sales","orders","average_order_value","returning_customer_rate"]`.

Week totals: total sales **$7,746.03**, net sales **$7,464.31**, orders **66**,
AOV (total÷orders) **$117.36**, returning-customer rate **24.2%**.

### 4. TikTok Shop — Cruva NCP `get_shop_stats`
Shop "Medicinal Foods" (`shop_id=68103c5facad1703f15294db`).
Weekly call + 7 single-day calls, `stats=["total_gmv","ad_spend","ad_roi", ...]`.

Week totals: Total GMV **$20,119.16**, GMV Max ad spend **$9,073.04**,
**Total GMV Ad ROI 2.31×**, units 407, affiliate GMV $13,789.60.
Marked as **TikTok Shop** (all Cruva data is TikTok Shop).

---

## Metric definitions
- **Blended MER** = Total Revenue ÷ Total Ad Spend
  - Total Revenue = Shopify total sales ($7,746) + TikTok Shop GMV ($20,119) = **$27,865**
  - Total Ad Spend = Meta ($3,451) + Google ($2,688) + TikTok ($9,073) = **$15,212**
  - → **1.83×**
- **DTC MER** = Shopify total sales ÷ (Meta + Google spend) = 7,746 ÷ 6,139 = **1.26×**
- **New-Customer ROAS (DTC, estimated)** = new-customer share of Shopify orders
  (1 − returning rate) × DTC sales ÷ (Meta + Google spend) ≈ **0.96×**.
  *Estimate only* — Dentite's custom-conversion setup does not pass new/returning
  status to the ad platforms.
- Meta & Google platform values are self-reported and overlap with store sales,
  so they are **not** added into total revenue.
