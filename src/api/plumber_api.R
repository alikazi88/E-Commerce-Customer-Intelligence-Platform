library(plumber)
r <- plumber$new()

# Health check
r$handle("GET", "/health", function() list(status="ok"))

# Example POST endpoint
r$handle("POST", "/predict/churn", function(req){
  body <- jsonlite::fromJSON(req$postBody)
  list(churn_prob = 0.12)
})

r$run(port = 8000)
