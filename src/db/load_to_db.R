# src/db/load_to_db.R
library(DBI)
library(RPostgres)
con <- dbConnect(RPostgres::Postgres(), dbname = Sys.getenv("PG_DB"),
                 host = Sys.getenv("PG_HOST"), user = Sys.getenv("PG_USER"),
                 password = Sys.getenv("PG_PASS"), sslmode = "require")

dbWriteTable(con, "order_master", "data/processed/order_master.csv", overwrite = TRUE)
dbDisconnect(con)
