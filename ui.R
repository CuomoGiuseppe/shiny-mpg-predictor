# ui.R - MPG Predictor (Developing Data Products course project)
library(shiny)

shinyUI(fluidPage(

  titlePanel("MPG Predictor: how many miles per gallon will your car do?"),

  sidebarLayout(
    sidebarPanel(
      h4("1. Describe your car"),
      sliderInput("wt", "Weight (in 1000 lbs):",
                  min = 1.5, max = 5.5, value = 3.0, step = 0.1),
      sliderInput("hp", "Gross horsepower:",
                  min = 50, max = 340, value = 120, step = 5),
      radioButtons("am", "Transmission:",
                   choices = c("Automatic" = 0, "Manual" = 1),
                   selected = 0, inline = TRUE),
      h4("2. Plot options"),
      checkboxInput("showFit",
                    "Draw the model line for your horsepower and transmission",
                    value = TRUE),
      helpText("Move the sliders: the prediction updates instantly.",
               "See the 'Documentation' tab for details.")
    ),

    mainPanel(
      tabsetPanel(
        tabPanel("Prediction",
                 h3("Predicted fuel economy"),
                 h2(textOutput("prediction")),
                 h4(textOutput("metric")),
                 p(textOutput("verdict")),
                 plotOutput("plot", height = "380px")
        ),
        tabPanel("Model details",
                 h3("Linear model: mpg ~ wt + hp + transmission"),
                 textOutput("r2"),
                 tableOutput("coefs")
        ),
        tabPanel("Documentation",
                 h3("How to use this app"),
                 p("This app predicts the fuel economy (miles per US gallon, mpg)",
                   "of a car from its weight, power and transmission type."),
                 tags$ol(
                   tags$li("Use the 'Weight' slider to set the car weight in thousands of pounds (e.g. 3.0 = 3,000 lbs)."),
                   tags$li("Use the 'Gross horsepower' slider to set the engine power."),
                   tags$li("Choose Automatic or Manual transmission."),
                   tags$li("Read the predicted mpg, its 95% prediction interval and the equivalent litres per 100 km in the 'Prediction' tab."),
                   tags$li("In the plot, the red diamond is your car; the dots are the 32 real cars of the dataset. Tick or untick the checkbox to show or hide the model line.")
                 ),
                 h4("How it works"),
                 p("A multiple linear regression mpg ~ wt + hp + transmission is fitted on the",
                   "built-in R dataset mtcars (Motor Trend, 1974, 32 cars).",
                   "Your inputs are passed to predict() on the server and the result is shown",
                   "with a 95% prediction interval. The 'Model details' tab shows R-squared and coefficients."),
                 h4("Notes"),
                 p("Results are descriptive and only valid for cars similar to those of 1973-74;",
                   "sliders are limited to the range observed in the data.")
        )
      )
    )
  )
))
