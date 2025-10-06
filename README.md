# 🛍️ E-Commerce Customer Intelligence Dashboard

An interactive R-Shiny + Tableau analytics project designed to uncover customer insights from e-commerce transactional data.  
It uses **RFM (Recency, Frequency, Monetary) segmentation**, **Customer Lifetime Value (CLV)** estimation, and **Churn Prediction** to identify valuable and at-risk customers.

---

## 📊 Key Features

### 🧠 Customer Segmentation (RFM + Clustering)
- Computes **Recency, Frequency, and Monetary** metrics for each customer.  
- Uses **K-Means clustering** to divide customers into meaningful segments (1–4).  
- Segment definitions:
  - **Segment 1:** High CLV, Loyal & Active (Top Priority)
  - **Segment 2:** Steady, Profitable Buyers
  - **Segment 3:** Moderate Engagement
  - **Segment 4:** At-Risk or Dormant Customers

---

### 💰 Customer Lifetime Value (CLV)
- CLV calculated using average purchase frequency and spend rate.  
- Visualizes CLV distribution, customer rankings, and key revenue contributors.

---

### ⚠️ Churn Prediction
- Predicts churn probability for each customer using logistic regression.  
- Identifies customers most likely to leave and quantifies potential revenue loss.  
- Integrates with CLV to highlight **valuable but at-risk customers**.

---

### 📦 Product Insights
- Displays top products and their performance by customer segment.  
- Useful for cross-sell and retention campaign design.

---

### 📈 Interactive R-Shiny Dashboard
- Built using **R Shiny** for real-time customer analytics.  
- Tabs include:
  - RFM Visualizations (Recency, Frequency, Monetary)
  - CLV Summary
  - Churn Risk Overview
  - Top Products by Segment
  - CLV vs Churn Scatterplot for priority targeting

---

### 📊 Tableau Dashboards
- Complementary **Tableau dashboards** provide visual storytelling.  
- Includes executive summaries, churn trends, and product performance visuals.  
- Details in the [TABLEAU.md](TABLEAU.md) file.
