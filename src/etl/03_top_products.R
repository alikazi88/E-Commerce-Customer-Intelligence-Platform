library(tibble)
library(readr)

top_products <- tibble(
  product_id = 1:10,
  product_name = paste("Product", 1:10),
  total_sales = sample(100:500, 10)
)

write_csv(top_products, "data/processed/top_products.csv")
message(" Dummy top_products.csv created")
