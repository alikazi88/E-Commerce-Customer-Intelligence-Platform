# src/etl/02_feature_engineering.R
library(tidyverse)
library(lubridate)

orders <- read_csv("data/processed/order_master.csv", show_col_types = FALSE)

# Remove rows without valid order or timestamp
orders <- orders %>%
  filter(!is.na(order_id), !is.na(order_purchase_timestamp))

snapshot_date <- max(orders$order_purchase_timestamp, na.rm = TRUE) + days(1)

rfm <- orders %>%
  group_by(customer_id) %>%
  summarise(
    recency_days = as.numeric(snapshot_date - max(order_purchase_timestamp, na.rm = TRUE)),
    frequency = n_distinct(order_id),
    monetary = sum(price, na.rm = TRUE)
  )

# Replace Inf / NaN / negative / missing values
rfm <- rfm %>%
  mutate(
    across(c(recency_days, frequency, monetary), ~ ifelse(!is.finite(.x) | .x < 0, NA, .x))
  ) %>%
  drop_na()

# Add scoring columns
rfm <- rfm %>%
  mutate(
    r_score = ntile(-recency_days, 5),
    f_score = ntile(frequency, 5),
    m_score = ntile(monetary, 5),
    rfm_segment = paste0(r_score, f_score, m_score)
  )

write_csv(rfm, "data/processed/rfm.csv")
message(" RFM features generated and cleaned successfully.")
