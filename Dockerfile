# start from the rstudio/plumber image
FROM rstudio/plumber:latest

# install the linux libraries needed for plumber
RUN apt-get update -qq && apt-get install -y libssl-dev libcurl4-gnutls-dev libpng-dev libpng-dev pandoc
    
# install plumber, GGally
RUN R -e "install.packages(c('tidymodels', 'bundle', 'dplyr', 'ranger', 'rpart'))"

# Install required R packages from CRAN
RUN R -e "install.packages(c('tidymodels', 'bundle', 'dplyr', 'ranger', 'rpart'))"

# Copy your API script, dataset, and bundled model into the container
COPY plumber.R plumber.R
COPY combined.bankdata.rds combined.bankdata.rds
COPY final_balance_model.rds final_balance_model.rds
# open port to traffic
EXPOSE 8000

# when the container starts, start the myAPI.R script
ENTRYPOINT ["R", "-e", \
    "pr <- plumber::plumb('myAPI.R'); pr$run(host='0.0.0.0', port=8000)"]
