# Customer-Segmentation-RFM-Analysis-SQL-Server-Power-BI
Segmenting 5,852 online-retail customers by Recency, Frequency and Monetary value, and turning £19.6M of sales into a 3-page interactive Power BI dashboard.
## Introduction

Not every customer is worth the same. A small group of loyal buyers usually brings in most of a retailer's revenue, while others have quietly stopped buying.

This project uses **RFM analysis** to find out who is who. Each customer is scored on:

- **Recency:** how recently they bought
- **Frequency:** how often they buy
- **Monetary:** how much they spend

Customers are then grouped into six segments: **Champions, Loyal, New / Promising, Needs Attention, At Risk and Lost**.

## Project Overview


| Item | Detail |
|---|---|
| **Business question** | Which customers drive revenue, and which are slipping away? |
| **Data** | Online Retail II, a UK online gift retailer, Dec 2009 to Dec 2011 |
| **Phase 1: SQL Server** | Load raw data, clean it with SQL views, build RFM scores and segments, expose one flat view for reporting |
| **Phase 2: Power BI** | DAX measures, 3-page dashboard with bookmarks and a drillthrough page |
| **Output** | Interactive dashboard: Overview, Detailed (2 bookmarks, 16 visuals), Segment Detail drillthrough |

## Dataset

- **Source:** [Online Retail II, UCI Machine Learning Repository](https://archive.ics.uci.edu/dataset/502/online+retail+ii) (https://www.kaggle.com/datasets/mashlyn/online-retail-ii-uci)
- **Period:** 1 Dec 2009 to 9 Dec 2011

### Summary (after cleaning)

| Metric | Value |
|---|---|
| Raw rows loaded | 1,067,371 |
| Clean rows used | 1,003,214 |
| Total revenue | £19.64M |
| Total orders | 39,516 |
| Total customers (registered) | 5,852 |
| Average order value | £497.08 |
| Repeat customers | 4,234 (72.4%) |
| Revenue from the UK | £16.80M (85.5%) |
| Guest-checkout revenue | £2.57M (no customer ID, kept for revenue, excluded from RFM) |

> **Limitation:** Revenue is gross sales, before £0.73M (3.7%) of cancellations.

## Tools Used

| Tool | Purpose |
|---|---|
| **SQL Server (SSMS)** | Loading, cleaning, RFM scoring and segmentation with views |
| **Power BI Desktop** | Data model, DAX measures and dashboard |
| **DAX** | KPIs, calculated columns, date table, ranking measures |

## Data Cleaning Steps (SQL)

Raw data was loaded into a staging table (`stg_online_retail`) and cleaned in the view `v_sales_clean`. Cleaning removed:

1. **Cancelled invoices:** invoice numbers starting with "C"
2. **Invalid quantities:** quantity of 0 or below
3. **Invalid prices:** unit price of 0 or below
4. **Non-product codes:** stock codes such as postage, fees and adjustments (valid product codes start with 5 digits)
5. **Exact duplicate rows**

Guest transactions (no customer ID) were kept for revenue totals and excluded from RFM scoring.

### SQL views built

| View | Purpose |
|---|---|
| `v_sales_clean` | Cleaned transaction rows |
| `v_rfm_base` | Recency, frequency and monetary value per customer |
| `v_rfm_scores` | 1 to 5 scores (R and M with `NTILE(5)`, F with fixed bands: 1, 2, 3-4, 5-7, 8+ orders) |
| `v_rfm_segments` | Segment labels from the RFM scores |
| `v_retail_flat` | One flat view for Power BI |

## Dashboard Overview

The dashboard has 3 pages with the same header, KPI cards and slicers. Pages are switched with navigation buttons and bookmarks.

**KPI cards:** Revenue, Orders, Customers, Avg Order Value, Repeat Customer %, Champions Revenue %, At Risk Revenue

**Slicers:** Year, Month, Segment, Customer Type, Country Group, Country, Product Name

### Page 1: Overview (9 visuals)
Monthly revenue and orders trend, UK vs other countries, top 10 products, revenue and customers by segment, revenue by country map, registered vs guest revenue, 2010 vs 2011 by month.


### Page 2: Detailed (16 visuals in 2 bookmarks)
- **Customers & Time:** Recency vs Spend, AOV by segment, RFM grid, revenue by hour and weekday, purchase frequency, revenue concentration (Pareto), segment mix UK vs others
- **Products & Drivers:** segment revenue by quarter, order size bands, basket size trend, volume vs revenue by product, month-over-month change, revenue breakdown (decomposition tree), spend drivers, revenue by price band


### Page 3: Segment Detail (drillthrough)
Right-click a segment on any page and drill through. Shows customer table (ID, RFM code, country group, orders, revenue, last purchase, recency) with monthly revenue, top products and order-frequency visuals.

## Key Insights

1. **A few customers drive most of the revenue.** The 1,390 Champions are 24% of customers but bring in **£11.68M, 59.5% of total revenue**. The top 10% of registered customers alone generate about 64% of customer revenue, and the top 20% about 77%.

2. **Frequent buyers spend far more.** Customers with 8+ orders average **£9,660** each, against **£344** for one-order customers and an overall average of **£2,917**.

3. **Recent buyers are worth more.** Customers who bought in the last 30 days average £6,633, while those who last bought 180+ days ago average £964.

4. **Revenue is at risk in the middle.** **711 At Risk customers** (frequent buyers who have gone quiet) hold **£1.53M** in past revenue. The 1,631 Lost customers are the largest group by headcount but only about 3.5% of revenue.

5. **The UK dominates.** The UK brings in **£16.80M (85.5%)** of revenue. Other countries add £2.84M.

6. **Strong seasonality.** Revenue and orders peak every **November** (about £1.4M a month and 2,700+ orders in both 2010 and 2011), then drop sharply in December. (Dec 2011 is a partial month, 9 days only.)

7. **Clear weekly and daily pattern.** Thursday is the strongest day (£4.0M), Saturday has almost no sales (the shop is closed), and revenue peaks around **12:00**.

8. **Low-priced items carry the volume.** Products priced £1 to £3 produce 45.8% of revenue, and top sellers include the Regency Cakestand (£331K) and White Hanging Heart T-Light Holder (£261K).

9. **Guest checkouts are a blind spot.** £2.57M (13%) of revenue comes from buyers with no customer ID, so they cannot be segmented or followed up.

## Recommendations

1. **Protect the Champions.** They bring in about 60% of revenue. Offer early access to new products, loyalty rewards and priority service, and watch for any drop in their purchase frequency.

2. **Run a win-back campaign for At Risk customers.** The 711 customers in this group have bought often before. A personalised reminder or a time-limited offer could recover part of the £1.53M they represent. Start with the highest-spend customers, using the Segment Detail page.

3. **Move one-time buyers to a second purchase.** Customers with one order average £344, while repeat buyers spend far more. A follow-up offer shortly after the first order could help.

4. **Prepare for the November peak.** Build stock, staffing and marketing around October and November, when revenue peaks every year. Plan a December push to soften the sharp drop.

5. **Use the quiet periods.** Schedule promotions for slower days such as Sunday, and for the hours outside the midday peak.

6. **Reduce guest checkouts.** Encourage account creation (a small discount on the first account order, for example) so that £2.57M of revenue can be tracked and segmented.

7. **Look beyond the UK carefully.** Other countries contribute only 14.5% of revenue, but their average spend per customer (£5,366) is higher than the UK's (£2,679), so targeted international offers are worth testing.

> These recommendations are based on 2 years of transaction data. They should be tested with small campaigns before scaling.



## Skills Demonstrated

**SQL (SQL Server)**
- Loading and cleaning a 1M+ row dataset with a staging table
- Building layered views for clean data, RFM base, scores and segments
- Window functions (`NTILE`), CTEs, aggregations, `CASE` logic
- Creating one flat reporting view for Power BI

**Power BI and DAX**
- Data modelling, with a date table and a customer ranking table
- Calculated columns and measures, including KEEPFILTERS, ranking and Pareto (cumulative %)
- 25+ visuals: matrix, decomposition tree, waterfall, scatter, map and KPI cards
- Slicers, bookmarks, page navigation and a drillthrough page
- Consistent colour theme and dashboard layout

**Analytics**
- RFM segmentation (customer value analysis)
- Data validation, with results checked between SQL, Power BI and an independent calculation
- Business insights and recommendations from the data
- Stating limitations clearly (gross revenue, partial final month)

## Author

**Rildon Koren** — Data Analyst | Power BI  
🔗 [LinkedIn](https://www.linkedin.com/in/rildon-koren-b11911342/) | ✉️ rildonrk6@gmail.com
