library(plumber)
library(tidymodels)
library(bundle)
library(dplyr)

bank_data <- readRDS("combined.bankdata.rds") |>
  mutate(across(c(job, marital, education), as.factor))

final_model <- unbundle(readRDS("final_balance_model.rds"))


get_mode <- function(x) {
  ux <- unique(na.omit(x))
  as.character(ux[which.max(tabulate(match(x, ux)))])
}

default_age       <- round(mean(bank_data$age, na.rm = TRUE), 1)
default_job       <- get_mode(bank_data$job)
default_marital   <- get_mode(bank_data$marital)
default_education <- get_mode(bank_data$education)

#* @apiTitle Bank Balance Prediction API
#* @apiDescription API for predicting customer account Balance from demographic predictors.

#* Predict customer account Balance
#* @param age:numeric Customer age in years
#* @param job:character Customer job category
#* @param marital:character Marital status
#* @param education:character Education level
#* @get /pred
function(age = default_age,
         job = default_job,
         marital = default_marital,
         education = default_education) {
  
  # Build a 1-row tibble
  new_obs <- tibble(
    age       = as.numeric(age),
    job       = factor(job, levels = levels(bank_data$job)),
    marital   = factor(marital, levels = levels(bank_data$marital)),
    education = factor(education, levels = levels(bank_data$education))
  )

# Generate prediction
pred <- predict(final_model, new_data = new_obs)

list(
  inputs_used = new_obs,
  predicted_Balance = round(pred$.pred, 2)
)
}

#* Return author and project site information
#* @get /info
function() {
  list(
    name = "Michael Mendoza",
    github_pages_url = "https://github.com/michaelmendoza1106/ST558_Final"
  )
}

# EXAMPLE CODE
# library(plumber)
# pr("plumber.R") %>% pr_run(port = 8000)

# Example 1: Using all default values
# httr::GET("http://127.0.0") %>% httr::content()

# Example 2: Passing custom values for all four predictors
# httr::GET(
#   "http://127.0.0",
#   query = list(age = 45, job = "management", marital = "married", education = "tertiary")
# ) %>% httr::content()

# Example 3: Passing partial inputs 
# httr::GET(
#   "http://127.0.0",
#   query = list(age = 29, job = "technician")
# ) %>% httr::content()