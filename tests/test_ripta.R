# tests for functions.R

# load testthat package 
library(testthat)

#' test 1 for delays_carried_over function: empty dataframe should return error

# create mini empty on-time performance dataframe
empty_df <- data.frame(Driver.ID = numeric(), 
                       RunID = numeric(),
                       Route = character(), 
                       Trip = numeric(),
                       Stop.Sequence = numeric(),
                       Delay.Sec = numeric())

# delays_carried_over parametedate()# delays_carried_over parameters: dataframe, early threshold in seconds, late
# threshold in seconds, and threshold of number of stations affected 
# expect warning message to be outputted with empty dataframe
expect_equal("Cannot calculate delays carried over - input dataframe is empty", 
             delays_carried_over(empty_df, 60, 120, 5))
