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

# delays_carried_over parametedate()# delays_carried_over parameters: dataframe, 
# early threshold in seconds, late threshold in seconds, and threshold of number
# of stations affected 

# expect warning message to be outputted with empty dataframe
expect_equal("Cannot calculate delays carried over - input dataframe is empty", 
             delays_carried_over(empty_df, 60, 120, 5))

# test 2 for delays_carried_over function: incorrect data type should yield 
# error 
# example: Delay.Sec should be numeric for computation/comparison

# create dataframe where Delay.Sec is incorrectly stored as character type, not
# numeric
delay_char_df <- data.frame(Driver.ID = c(121000, 653211, 988494), 
                       RunID = c(1, 2, 3),
                       Route = c(66, 69, "R"), 
                       Trip = c(1, 2, 3),
                       Stop.Sequence = c(1, 1, 2),
                       Delay.Sec = c("Five", "Nineteen", "Eighty"))

# expect error in delays_carried_over function when data type is not compatible
expect_error(delays_carried_over(delay_char_df))
