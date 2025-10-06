# src/shiny/app.R
library(shiny)
library(tidyverse)
library(plotly)
library(DT)

# --------------------------
# UI
# --------------------------
ui <- fluidPage(
  titlePanel("E-Commerce Customer Intelligence Dashboard"),
  
  sidebarLayout(
    sidebarPanel(
      selectInput("segment", "Select Customer Segment:", choices = c("All", 1, 2, 3, 4)),
      hr(),
      helpText("Visualize RFM distributions, CLV, churn, and top products for each segment.")
    ),
    
    mainPanel(
      tabsetPanel(
        tabPanel("Monetary", plotlyOutput("monetary_plot")),
        tabPanel("Frequency", plotlyOutput("frequency_plot")),
        tabPanel("Recency", plotlyOutput("recency_plot")),
        tabPanel("CLV Summary", DTOutput("clv_table")),
        tabPanel("Churn Risk", DTOutput("churn_table")),
        tabPanel("Top Products", DTOutput("top_products")),
        tabPanel("CLV vs Churn", plotlyOutput("clv_churn_plot")), 
      )
    )
  )
)

# --------------------------
# Server
# --------------------------
server <- function(input, output, session) {
  message("🔹 Shiny server started!")

  # --------------------------
  # Load RFM and cluster data
  # --------------------------
    rfm_path <- "../../data/processed/rfm_clv_churn.csv"
    clusters_path <- "../../data/processed/customer_clusters.csv"
    top_products_path <- "../../data/processed/top_products.csv"

  rfm <- if (file.exists(rfm_path)) {
  read_csv(rfm_path, show_col_types = FALSE)
} else {
  stop(" rfm_clv_churn.csv not found. Please run customer_metrics.R first.")
}

clusters <- if (file.exists(clusters_path)) {
  read_csv(clusters_path, show_col_types = FALSE)
} else {
  tibble(customer_id = rfm$customer_id, cluster = sample(1:4, nrow(rfm), replace = TRUE))
}

rfm_full <- left_join(rfm, clusters, by = "customer_id")

  top_products <- if (file.exists(top_products_path)) {
    read_csv(top_products_path, show_col_types = FALSE)
  } else {
    message("top_products.csv not found. Using dummy top products.")
    tibble(
      product_id = 1:10,
      product_name = paste("Product", 1:10),
      total_sales = sample(100:500, 10)
    )
  }

  # --------------------------
  # Reactive filtered dataset
  # --------------------------
  filtered_rfm <- reactive({
    if (input$segment == "All") {
      rfm_full
    } else {
      rfm_full %>% filter(cluster == as.numeric(input$segment))
    }
  })

  # --------------------------
  # Monetary histogram
  # --------------------------
  output$monetary_plot <- renderPlotly({
    data <- filtered_rfm()
    p <- ggplot(data, aes(x = monetary)) +
      geom_histogram(fill = "skyblue", color = "white", bins = 20) +
      labs(title = paste("Monetary Distribution - Segment", input$segment),
           x = "Monetary Value", y = "Count")
    ggplotly(p)
  })

  # --------------------------
  # Frequency histogram
  # --------------------------
  output$frequency_plot <- renderPlotly({
    data <- filtered_rfm()
    p <- ggplot(data, aes(x = frequency)) +
      geom_histogram(fill = "lightgreen", color = "white", bins = 10) +
      labs(title = paste("Frequency Distribution - Segment", input$segment),
           x = "Number of Orders", y = "Count")
    ggplotly(p)
  })

  # --------------------------
  # Recency histogram
  # --------------------------
  output$recency_plot <- renderPlotly({
    data <- filtered_rfm()
    p <- ggplot(data, aes(x = recency_days)) +
      geom_histogram(fill = "salmon", color = "white", bins = 20) +
      labs(title = paste("Recency Distribution - Segment", input$segment),
           x = "Recency (days)", y = "Count")
    ggplotly(p)
  })

  # --- CLV Summary ---
    output$clv_table <- renderDT({
    data <- filtered_rfm()
    clv_summary <- data %>%
        summarise(
        Segment = input$segment,
        Customers = n(),
        Avg_Monetary = round(mean(monetary, na.rm = TRUE), 2),
        Avg_Frequency = round(mean(frequency, na.rm = TRUE), 2),
        Avg_Recency = round(mean(recency_days, na.rm = TRUE), 2),
        Avg_CLV = round(mean(clv, na.rm = TRUE), 2)
        )
    datatable(clv_summary, options = list(dom = 't'))
    })

    # --- Real Churn ---
    output$churn_table <- renderDT({
    data <- filtered_rfm() %>%
        select(customer_id, churn_prob) %>%
        arrange(desc(churn_prob))
    datatable(data, options = list(pageLength = 10))
    })

  # --------------------------
  # Top products table
  # --------------------------
  output$top_products <- renderDT({
    datatable(top_products %>% arrange(desc(total_sales)), options = list(pageLength = 10))
  })

   # --- CLV vs Churn Plot ---
  output$clv_churn_plot <- renderPlotly({
    data <- filtered_rfm()
    p <- ggplot(data, aes(x = clv, y = churn_prob, color = as.factor(cluster))) +
      geom_point(alpha = 0.7, size = 3) +
      labs(
        title = paste("CLV vs Churn Risk - Segment", input$segment),
        x = "Customer Lifetime Value (CLV)",
        y = "Churn Probability",
        color = "Cluster"
      ) +
      theme_minimal()
    ggplotly(p)
  })

}


# --------------------------
# Launch Shiny app
# --------------------------
shinyApp(ui, server)
