
---

## 📊 `TABLEAU.md`

```markdown
# 📈 Tableau Dashboard Guide

This document explains how to connect the **E-Commerce Customer Intelligence** processed data to Tableau and recreate the executive dashboards for CLV, churn, and product insights.

---

## 🔗 Data Connection

### Files Required
Use the following CSVs from `data/processed/`:

| File | Description |
|------|--------------|
| `rfm_clv_churn.csv` | Contains customer_id, RFM metrics, CLV, churn probability |
| `customer_clusters.csv` | Segment assignments (1–4) |
| `top_products.csv` | Top-selling products per cluster |

### Steps
1. Open **Tableau Desktop**.
2. Choose **Connect → To a File → Text File (CSV)**.
3. Load all three processed datasets.
4. Create relationships using `customer_id` (and `cluster` where needed).

---

## 📊 Dashboard 1 — RFM & CLV Overview

**Purpose:** Identify which customer segments bring the most lifetime value.

### Recommended Charts
- **Histogram:** CLV distribution by segment.  
- **Bar Chart:** Average Monetary, Frequency, and Recency per cluster.  
- **KPI Cards:**  
  - Total customers  
  - Average CLV  
  - High-value customer %  
- **Donut Chart:** Segment share of total revenue.

**Filters:**  
- Segment (1–4)  
- Time period (optional, if purchase dates exist)

---

## 📉 Dashboard 2 — Churn Risk Insights

**Purpose:** Highlight at-risk customers and segment-level churn trends.

### Recommended Charts
- **Scatter Plot:** CLV vs. Churn Probability  
  - X = CLV  
  - Y = Churn Probability  
  - Color = Segment  
  - Size = Frequency  
- **Bar Chart:** Average churn probability per segment.  
- **Table:** Top 20 high-CLV customers with churn_prob > 0.6.

**KPI Cards:**
- Mean churn probability  
- Count of high-risk (churn > 0.5) customers  
- Potential revenue loss estimate

---

## 💎 Dashboard 3 — Product Affinity Analysis

**Purpose:** Discover best-selling and segment-specific product preferences.

### Recommended Charts
- **Bar Chart:** Top 10 products by revenue.  
- **Heatmap:** Segment vs. Product popularity.  
- **Treemap:** Contribution of product categories to total CLV.

**KPIs:**
- Top product by revenue  
- Product retention index (top 10 SKUs)  

---

## 🧠 Executive Dashboard (Optional Combine)

If you want to combine all insights into one executive view:
- Place **CLV distribution**, **Churn scatter**, and **Top product chart** on a single canvas.
- Add summary cards:  
  - “Total Revenue at Risk” = SUM(CLV * Churn Prob)  
  - “Top Segment” = Cluster with highest avg CLV.

---

## 🎨 Formatting Tips

- Use **brand colors** for segments (e.g., green for loyal, red for churn-risk).  
- Set CLV axis in log scale if heavily skewed.  
- Add dynamic filters: Segment, Product Category, Date.

---

## 💾 Export & Sharing

Once complete:
- Save workbook as `tableau/clv_churn_dashboard.twbx`.
- Publish to Tableau Server or Tableau Public for stakeholder access.

---

## ✅ End Result

Your Tableau dashboards will provide:
- Visual RFM segmentation overview  
- Churn vs. CLV scatter to prioritize retention  
- Product-level affinity analysis  

These dashboards complement the R-Shiny app by providing a **presentation-ready analytics layer** for leadership and marketing.

---

**Developed by:** CurateNeo Data Intelligence  
**License:** MIT
