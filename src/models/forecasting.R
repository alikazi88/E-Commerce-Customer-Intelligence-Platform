# src/models/forecasting.R
library(prophet)
orders <- read_csv("data/processed/order_master.csv")
ts_df <- orders %>% 
  mutate(ds = as.Date(order_purchase_timestamp), y = price) %>%
  group_by(ds) %>% summarise(y = sum(y))
m <- prophet(ts_df)
future <- make_future_dataframe(m, periods = 365)
fcst <- predict(m, future)
write_csv(fcst, "data/processed/forecast_prophet.csv")
