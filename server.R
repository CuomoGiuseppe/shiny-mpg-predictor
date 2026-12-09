# server.R - MPG Predictor (Developing Data Products course project)
library(shiny)

shinyServer(function(input, output, session) {

  # --- Data and model (fitted once when the app starts) ---------------------
  mtc <- mtcars
  mtc$am <- factor(mtc$am, levels = c(0, 1), labels = c("Automatic", "Manual"))
  fit <- lm(mpg ~ wt + hp + am, data = mtc)

  # --- Reactive computations on the UI inputs -------------------------------
  newcar <- reactive({
    data.frame(wt = input$wt,
               hp = input$hp,
               am = factor(as.integer(input$am), levels = c(0, 1),
                           labels = c("Automatic", "Manual")))
  })

  pred <- reactive({
    predict(fit, newdata = newcar(), interval = "prediction", level = 0.95)
  })

  # --- Outputs ---------------------------------------------------------------
  output$prediction <- renderText({
    p <- pred()
    sprintf("%.1f mpg  (95%% interval: %.1f to %.1f)", p[1, "fit"], p[1, "lwr"], p[1, "upr"])
  })

  output$metric <- renderText({
    sprintf("Equivalent to %.1f litres per 100 km", 235.215 / pred()[1, "fit"])
  })

  output$verdict <- renderText({
    m <- pred()[1, "fit"]
    avg <- mean(mtc$mpg)
    if (m >= avg) {
      sprintf("This car is more efficient than the average car in the data (%.1f mpg).", avg)
    } else {
      sprintf("This car is less efficient than the average car in the data (%.1f mpg).", avg)
    }
  })

  output$plot <- renderPlot({
    p <- pred()[1, "fit"]
    cols <- c(Automatic = "steelblue", Manual = "darkorange")
    plot(mtc$wt, mtc$mpg, pch = 19, col = cols[as.character(mtc$am)],
         xlab = "Weight (1000 lbs)", ylab = "Miles per gallon",
         main = "Your car versus the 32 cars of mtcars")
    legend("topright", legend = names(cols), col = cols, pch = 19, title = "Transmission")
    if (input$showFit) {
      grid <- data.frame(wt = seq(1.5, 5.5, length.out = 50), hp = input$hp,
                         am = newcar()$am)
      lines(grid$wt, predict(fit, grid), lwd = 2)
    }
    points(input$wt, p, pch = 18, cex = 3, col = "red")
  })

  output$r2 <- renderText({
    sprintf("R-squared = %.3f (share of the variance in mpg explained by the model)",
            summary(fit)$r.squared)
  })

  output$coefs <- renderTable({
    cf <- as.data.frame(summary(fit)$coefficients)
    cf <- cbind(Term = rownames(cf), cf)
    rownames(cf) <- NULL
    cf
  }, digits = 3)
})
