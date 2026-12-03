library(plumber)
library(tidymodels)
library(bundle)
library(dplyr)

#Load data and model
bank_data <- readRDS("combined.bankdata.rds") |>
  mutate(across(c(job, marital, education), as.factor))

final_model <- unbundle(readRDS("final_balance_model.rds"))
