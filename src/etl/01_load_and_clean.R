# src/etl/01_load_and_clean.R
library(tidyverse)
library(lubridate)
raw_dir <- "data/raw"
out_dir <- "data/processed"

customers <- read_csv(file.path(raw_dir, "olist_customers_dataset.csv"))
orders <- read_csv(file.path(raw_dir, "olist_orders_dataset.csv"))
items  <- read_csv(file.path(raw_dir, "olist_order_items_dataset.csv"))
products <- read_csv(file.path(raw_dir, "olist_products_dataset.csv"))
reviews <- read_csv(file.path(raw_dir, "olist_order_reviews_dataset.csv"))

# Simple cleaning examples
orders <- orders %>%
  mutate(
    order_purchase_timestamp = suppressWarnings(lubridate::ymd_hms(order_purchase_timestamp))
  )

# Check unparsed rows (NA after parsing)
bad_rows <- orders %>% filter(is.na(order_purchase_timestamp))

if (nrow(bad_rows) > 0) {
  message("  Found ", nrow(bad_rows), " rows with invalid timestamps.")
  # Option 1: drop them
  orders <- orders %>% filter(!is.na(order_purchase_timestamp))
  # Option 2: or impute with median/mean date if needed
}

# join minimal master order table
order_master <- orders %>%
  left_join(items, by = "order_id") %>%
  left_join(products, by = "product_id") %>%
  left_join(customers, by = "customer_id")

dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
write_csv(order_master, file.path(out_dir, "order_master.csv"))
