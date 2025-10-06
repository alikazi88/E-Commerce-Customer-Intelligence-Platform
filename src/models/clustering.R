# src/models/clustering.R
library(tidyverse)
library(cluster)

message(" Loading cleaned RFM data...")
rfm <- read_csv("data/processed/rfm.csv", show_col_types = FALSE) %>%
  select(customer_id, recency_days, frequency, monetary)

# ---  Sanitize numeric values ---
message(" Checking for invalid numeric values...")
rfm <- rfm %>%
  mutate(across(c(recency_days, frequency, monetary),
                ~ ifelse(!is.finite(.x) | .x < 0, NA, .x))) %>%
  drop_na()

# -- Remove non-variable or invalid numeric columns ---
rfm <- rfm %>%
  select(where(function(col) {
    sd_val <- suppressWarnings(sd(col, na.rm = TRUE))
    is.numeric(col) && !is.na(sd_val) && sd_val > 0
  }))

if (ncol(rfm) < 2) stop(" Not enough valid numeric columns for clustering!")

# ---  Safe scaling ---
message(" Scaling numeric features...")

numeric_cols <- rfm %>% select(where(is.numeric))
if (ncol(numeric_cols) == 0) stop(" No numeric columns available for scaling!")

rfm_scaled <- tryCatch({
  scale(numeric_cols)
}, warning = function(w) {
  message(" Warning during scaling: ", conditionMessage(w))
  scale(numeric_cols, center = TRUE, scale = FALSE)
}, error = function(e) {
  stop(" Scaling failed: ", conditionMessage(e))
})

# ---  Check for non-finite values ---
if (any(!is.finite(rfm_scaled))) {
  bad <- sum(!is.finite(rfm_scaled))
  stop(" Still found ", bad, " non-finite values after scaling. Inspect your RFM data.")
}

# ---  Compute WSS (elbow method) ---
message(" Computing elbow curve...")
wss <- numeric()
for (k in 1:8) {
  km <- kmeans(rfm_scaled, centers = k, nstart = 10)
  wss[k] <- km$tot.withinss
}
message("Elbow computation done.")

# --- Fit final K-means ---
k_opt <- 4
km <- kmeans(rfm_scaled, centers = k_opt, nstart = 50)

rfm_original <- read_csv("data/processed/rfm.csv", show_col_types = FALSE)

if ("customer_id" %in% names(rfm_original)) {
  clusters <- tibble(
    customer_id = rfm_original$customer_id[1:nrow(rfm_scaled)],
    cluster = km$cluster
  )
} else {
  clusters <- tibble(
    row_id = 1:nrow(rfm_scaled),
    cluster = km$cluster
  )
}
write_csv(clusters, "data/processed/customer_clusters.csv")
message("K-means clustering completed successfully with k = ", k_opt)
