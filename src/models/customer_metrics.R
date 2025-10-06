# src/models/customer_metrics.R (final fix)
library(tidyverse)
library(lubridate)

rfm_path <- "data/processed/rfm.csv"
rfm <- read_csv(rfm_path, show_col_types = FALSE)

# --- Clean and ensure numeric ---
rfm <- rfm %>%
  mutate(
    recency_days = as.numeric(recency_days),
    frequency = as.numeric(frequency),
    monetary = as.numeric(monetary)
  ) %>%
  filter(!is.na(recency_days), !is.na(frequency), !is.na(monetary))

# --- Real CLV Calculation ---
rfm <- rfm %>%
  mutate(
    avg_order_value = ifelse(frequency == 0, 0, monetary / frequency),
    purchase_frequency = frequency / max(frequency, na.rm = TRUE),
    retention_rate = 1 - (recency_days / max(recency_days, na.rm = TRUE)),
    clv = avg_order_value * purchase_frequency * retention_rate * 100
  )

# --- Safe normalization function ---
safe_norm <- function(x) {
  rng <- max(x, na.rm = TRUE) - min(x, na.rm = TRUE)
  if (is.na(rng) || rng == 0) return(rep(0.5, length(x))) # avoid division by 0
  return((x - min(x, na.rm = TRUE)) / rng)
}

# --- Real Churn Probability ---
rfm <- rfm %>%
  mutate(
    recency_norm = safe_norm(recency_days),
    freq_norm = safe_norm(frequency),
    monetary_norm = safe_norm(monetary),
    churn_score = recency_norm - 0.5 * freq_norm - 0.5 * monetary_norm,
    churn_prob = pmin(pmax(churn_score, 0), 1)
  )

# --- Save output ---
rfm <- rfm %>%
  select(customer_id, recency_days, frequency, monetary, avg_order_value,
         purchase_frequency, retention_rate, clv, churn_score, churn_prob)

write_csv(rfm, "data/processed/rfm_clv_churn.csv")

message(" CLV and churn metrics calculated and saved successfully.")
