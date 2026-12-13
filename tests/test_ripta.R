# tests for functions.R

# load packages 
library(testthat)
library(hms)
library(dplyr)

# create test dataframes

# create small_df
small_df <- data.frame(Date = as.POSIXct(c("1/18/26", "1/18/26", "1/18/26",
                                           "1/19/26", "1/19/26", "1/19/26",
                                           "1/20/26", "1/20/26", "1/20/26"),
                                         format = "%m/%d/%y",
                                         tz = "America/New_York"), 
                       Driver.ID = c("DRV-000001", "DRV-000001", "DRV-000001",
                                     "DRV-098002", "DRV-098002", "DRV-098002",
                                     "DRV-098004", "DRV-098004", "DRV-098004"), 
                       RunId = c(4020, 4020, 4020, 
                                 4030, 4030, 4030,
                                 4040, 4040, 4040),
                       Route = c("R", "R", "R", 
                                 1, 1, 1,
                                 33, 33, 33), 
                       Trip = c(1, 1, 1,
                                2, 2, 2,
                                3, 3, 3),
                       Stop.Sequence = c(1, 2, 3,
                                         1, 2, 3,
                                         1, 2, 3),
                       Delay.Sec = c(40, 350, 480,
                                     3, 410, 980,
                                     -40, 180, 180),
                       Scheduled.Time = as.POSIXct(
                         c("1/18/26 7:36:00 AM",
                           "1/18/26 7:49:00 AM",
                           "1/18/26 7:53:00 AM",
                           "1/19/26 10:32:00 AM",
                           "1/19/26 10:35:00 AM",
                           "1/19/26 10:39:00 AM",
                           "1/20/26 10:40:00 AM",
                           "1/20/26 10:55:00 AM",
                           "1/20/26 10:59:00 AM"),
                         format = "%m/%d/%y %H:%M:%S %p",
                         tz = "America/New_York"))

# create test_4_df
test_4_df <- data.frame(Date = as.POSIXct(c("1/18/26", "1/18/26", "1/18/26",
                                            "1/19/26", "1/19/26", "1/19/26",
                                            "1/20/26", "1/20/26", "1/20/26"),
                                          format = "%m/%d/%y",
                                          tz = "America/New_York"), 
                        Driver.ID = c("DRV-000001",
                                      "DRV-000001",
                                      "DRV-000001",
                                      "DRV-098002",
                                      "DRV-098002",
                                      "DRV-098002",
                                      "DRV-098004",
                                      "DRV-098004",
                                      "DRV-098004"), 
                        RunId = c(4020, 4020, 4020, 
                                  4030, 4030, 4030,
                                  4040, 4040, 4040),
                        Route = c("R", "R", "R", 
                                  1, 1, 1,
                                  33, 33, 33), 
                        Trip = c(1, 1, 1,
                                 2, 2, 2,
                                 3, 3, 3),
                        Stop.Sequence = c(1, 2, 3,
                                          1, 2, 3,
                                          1, 2, 3),
                        Delay.Sec = c(24, 280, 90,
                                      38, 55, 40,
                                      69, 140, 179),
                        Scheduled.Time = as.POSIXct(
                          c("1/18/26 7:36:00 AM",
                            "1/18/26 7:49:00 AM",
                            "1/18/26 7:53:00 AM",
                            "1/19/26 10:32:00 AM",
                            "1/19/26 10:35:00 AM",
                            "1/19/26 10:39:00 AM",
                            "1/20/26 10:40:00 AM",
                            "1/20/26 10:55:00 AM",
                            "1/20/26 10:59:00 AM"),
                          format = "%m/%d/%y %H:%M:%S %p",
                          tz = "America/New_York"))

# create test_9_df
# create larger dataframe to identify trends in delays and with direction 
test_9_df <- data.frame(Date = as.POSIXct(c("1/18/26", "1/18/26", "1/18/26",
                                            "1/18/26", "1/18/26", "1/18/26",
                                            "1/19/26", "1/19/26", "1/19/26",
                                            "1/19/26", "1/19/26", "1/19/26",
                                            "1/20/26", "1/20/26", "1/20/26",
                                            "1/20/26", "1/20/26", "1/20/26"),
                                          format = "%m/%d/%y",
                                          tz = "America/New_York"), 
                        Driver.ID = c("DRV-000001",
                                      "DRV-000001",
                                      "DRV-000001",
                                      "DRV-000001",
                                      "DRV-000001",
                                      "DRV-000001",
                                      "DRV-098002",
                                      "DRV-098002",
                                      "DRV-098002",
                                      "DRV-098002",
                                      "DRV-098002",
                                      "DRV-098002",
                                      "DRV-098004",
                                      "DRV-098004",
                                      "DRV-098004",
                                      "DRV-098004",
                                      "DRV-098004",
                                      "DRV-098004"), 
                        RunId = c(4020, 4020, 4020, 
                                  4020, 4020, 4020,
                                  4030, 4030, 4030,
                                  4030, 4030, 4030,
                                  4040, 4040, 4040, 
                                  4040, 4040, 4040),
                        Route = c(rep("R", 18)),
                        Direction = c(rep("Inbound", 18)),
                        Trip = c(1, 1, 1,
                                 2, 2, 2,
                                 3, 3, 3,
                                 4, 4, 4,
                                 5, 5, 5,
                                 6, 6, 6),
                        Stop.Sequence = c(1, 2, 3,
                                          4, 5, 6,
                                          1, 2, 3,
                                          4, 5, 6,
                                          1, 2, 3,
                                          4, 5, 6),
                        Delay.Sec = c(24, 280, 90,
                                      124, 149, 300,
                                      38, 55, 40,
                                      600, 780, 800,
                                      69, 140, 179,
                                      240, 530, 350),
                        Scheduled.Time = as.POSIXct(
                          c("1/18/26 7:36:00 AM",
                            "1/18/26 7:49:00 AM",
                            "1/18/26 7:53:00 AM",
                            "1/18/26 7:58:00 AM",
                            "1/18/26 8:19:00 AM",
                            "1/18/26 8:40:00 AM",
                            "1/19/26 10:32:00 AM",
                            "1/19/26 10:35:00 AM",
                            "1/19/26 10:39:00 AM",
                            "1/19/26 10:41:00 AM",
                            "1/19/26 10:45:00 AM",
                            "1/19/26 10:49:00 AM",
                            "1/20/26 10:40:00 AM",
                            "1/20/26 10:55:00 AM",
                            "1/20/26 10:59:00 AM",
                            "1/20/26 11:02:00 AM",
                            "1/20/26 11:10:00 AM",
                            "1/20/26 11:12:00 AM"),
                          format = "%m/%d/%y %H:%M:%S %p",
                          tz = "America/New_York"))


#' test 1 for delays_carried_over function: empty dataframe should return error

# delays_carried_over parameters: dataframe, early threshold in seconds, 
# late threshold in seconds, and threshold of number
# of stations affected 

test_that("empty input dataframe outputs correct error message", {
  
  # create mini empty on-time performance dataframe
  empty_tibble <- tibble(Date = as.POSIXct(character()), 
                         Driver.ID = character(), 
                         RunID = numeric(),
                         Route = character(), 
                         Trip = numeric(),
                         Stop.Sequence = numeric(),
                         Delay.Sec = numeric(),
                         Scheduled.Time = as.POSIXct(character()))
  
  # passes if the stop message is empty input dataframe 
  expect_error(delays_carried_over(empty_tibble, 60, 120, 5), 
               "Cannot calculate delays carried over - input dataframe is empty")
  })

# test 2 for delays_carried_over function: incorrect data type should yield 
# error 
# example: Delay.Sec should be numeric for computation/comparison

test_that("incorrect data type outputs error", {
  
  # create dataframe where Delay.Sec is incorrectly stored as character type, 
  delay_char_tibble <- tibble(Driver.ID = c("DRV-000095",
                                            "DRV-000098",
                                            "DRV-000129"), 
                              RunID = c(6023, 4001, 4030),
                              Route = c(66, 69, "R"), 
                              Trip = c(1, 2, 3),
                              Stop.Sequence = c(1, 1, 2),
                              Delay.Sec = c("Five", "Nineteen", "Eighty"))
  
  # expect error in delays_carried_over with incompatible data type
  expect_error(delays_carried_over(delay_char_tibble))
}) 

# test 3 for delays_carried_over function: 
# evaluate expected output on a small dataset with known predicted values
# positive result: additional buffer time SHOULD be allocated 

# test that function returns expected outputs for n_early, n_late, and 
# allocate_buffer_time boolean value 
test_that("function returns expected outputs for n_early, n_late, and 
          allocate_buffer_time", {
            
            # create tibble where no trips have any stops earlier than designated threshold
            # trips 1 and 2 have 2 stops later than designated threshold 
            # buffer time should be allocated to the first 2 stops 
            
            expected_df <- tibble(n_early = as.integer(c(0, 0, 0)),
                                  n_late = as.integer(c(2, 2, 0)),
                                  allocate_buffer_time = c("YES", "YES", "NO"))


            # isolate subset of columns from output tibble: n_early, n_late,
            # allocate_buffer_time 
            small_df_subset <- c("n_early", "n_late", "allocate_buffer_time")
            
            # run function
            small_df_test <- delays_carried_over(data = small_df,
                                                 early = -60, 
                                                 late = 300,
                                                 min_stops = 2)
            
            # expect that expected tibble is equal to the output tibble from the
            # delays_carried_over function 
            expect_equal(small_df_test[, small_df_subset],
                         expected_df[, small_df_subset]) 
            }
          )

# test 4: delays_carried_over function
# negative result: no trips qualify for extra buffer time

# test that function returns expected outputs for n_early, n_late, and 
# allocate_buffer_time boolean value 
test_that("function returns expected outputs for n_early, n_late, and 
          allocate_buffer_time", {
            
            # run function 
            negative_df_test <- delays_carried_over(data = test_4_df,
                                                 early = -60, 
                                                 late = 300,
                                                 min_stops = 1)
            
            # create tibble where no trips have any stops earlier than designated threshold
            # and no trips have any stops later than designated threshold
            # and no buffer time should be allocated to any trip
            
            test_4_expected_df <- tibble(n_early = as.integer(c(0, 0, 0)),
                                         n_late = as.integer(c(0, 0, 0)),
                                         allocate_buffer_time = c("NO", "NO", "NO"))
            
            # isolate subset of columns from output tibble: n_early, n_late,
            # allocate_buffer_time 
            test_4_df_subset <- c("n_early", "n_late", "allocate_buffer_time")
            
            # expect that expected tibble is equal to the output tibble from the
            # delays_carried_over function 
            expect_equal(negative_df_test[, test_4_df_subset],
                         test_4_expected_df[, test_4_df_subset]) 
          }
)

# test 5: intra_trip_delay function 
# params data, numeric early threshold, numeric late threshold 
# return dataframe with numeric delay_change_from_prev_stop and logical fail 

# test that the expected boolean vector and the function output boolean column
# are equal to each other 
test_that("expected and actual fail booleans are equal", {
  
  # positive test - certain stops exceed the threshold and fail to meet 
  # on-time performance standards
  
  test_5_result <- intra_trip_delay(data = small_df,
                                    early = -60,
                                    late = 300)
  
  # create boolean vector of expected outcomes for fail column
  # stops 2 and 3 of trips 1 and 2 should fail the timeliness criterion 
  # fail should be TRUE
  
  # all other stops (1, 4, 7, 8, 9) meet the timeliness criterion and fail 
  # should be FALSE 
  expected_fail <- c(FALSE, TRUE, TRUE,
                     FALSE, TRUE, TRUE,
                     FALSE, FALSE, FALSE)

  expect_equal(test_5_result$fail, expected_fail)
  })

# test 6: intra_trip_delay function
# params data, numeric early threshold, numeric late threshold 
# return dataframe with numeric delay_change_from_prev_stop and logical fail 

# test that the expected logical vector matches the function logical 
test_that("expected and actual fail booleans are equal", {
  
  test_6_result <- intra_trip_delay(data = test_4_df,
                                    early = -60,
                                    late = 300)
  
  # negative test - no stops exceed the threshold and all meet 
  # on-time performance standards 
  all_pass <- rep(FALSE, nrow(test_4_df))
  
  expect_equal(test_6_result$fail, all_pass)
})

# test 7: max_min_delayed_stops()
# n_stops_max and n_stops_min do not accept negative inputs
# given that n_stops_max and n_stops_min are negative, an error is expected 

test_that("negative n_stops_max and n_stops_min params yield error", {
  expect_error(max_min_delayed_stops(data = test_4_df, 
                                     n_stops_max = -3,
                                     n_stops_min = -2)) 
})


# test 8: max_min_delayed stops 
# extract 1 most delayed and 1 least delayed stop from each trip 
# return dataframe is arranged by Trip and increasing Delay.Sec

test_that("max_min_delayed_stops output same as expected tibble", {
  
  # create expected tibble
  # test_4_df is the input dataset
  
  # in trip 1, 1st stop least delayed (24 secs); 
  # 2nd stop most delayed (280 secs)
  # in trip 2, 1st stop least delayed (38 secs); 
  # 2nd stop most delayed (55 secs)
  # in trip 3, 1st stop least delayed (69 secs);
  # 3rd stop most delayed (179 secs)
  expected_8_tibble <- tibble(Date = as.POSIXct(c("2026-01-18", "2026-01-18",
                                              "2026-01-19", "2026-01-19",
                                              "2026-01-20", "2026-01-20"),
                                            format = "%Y-%m-%d",
                                            tz = "America/New_York"),
                          Driver.ID = c("DRV-000001", "DRV-000001",
                                        "DRV-098002", "DRV-098002",
                                        "DRV-098004", "DRV-098004"),
                          RunId = c(4020, 4020, 4030, 4030, 4040, 4040),
                          Route = c("R", "R", 1, 1, 33, 33),
                          Trip = c(1, 1, 2, 2, 3, 3),
                          Stop.Sequence = c(1, 2, 1, 2, 1, 3),
                          Delay.Sec = c(24, 280, 38, 55, 69, 179),
                          Scheduled.Time = as.POSIXct(
                            c("2026-01-18 7:36:00 AM",
                              "2026-01-18 7:49:00 AM",
                              "2026-01-19 10:32:00 AM",
                              "2026-01-19 10:35:00 AM",
                              "2026-01-20 10:40:00 AM",
                              "2026-01-20 10:59:00 AM"),
                            format = "%Y-%m-%d %H:%M:%S %p",
                            tz = "America/New_York"))
  
  test_8_output <- max_min_delayed_stops(data = test_4_df, 
                                     n_stops_max = 1, 
                                     n_stops_min = 1)
  
  # expect that expected tibble is equal to the output tibble from the
  # max_min_delayed_stops function 
  expect_equal(test_8_output,
              expected_8_tibble) 
  
})

# test 9: delay_hotspots 

test_that("output tibble from delay_hotspots and written tibble are equal", {
  
  # param of delay_hotspots is output dataframe from intra_trip_delay function
  
  # save dataframe from intra_trip_delay function because this is the input
  # df to the delay_hotspots function 
  test_9_input <- intra_trip_delay(data = test_9_df, early = -60, late = 300)
  
  # run delay_hotspots function to identify delayed stops across all trips 
  hotspots <- delay_hotspots(intra_data = test_9_input)
  
  # subset columns of interest in hotspots 
  subset_hotspots <- c("Route", "Direction", "Stop.Sequence", "n_obs",
                       "mean_delay_gain", "prop_fail")
  
  # create expected tibble 
  expected_9_tibble <- tibble(Route = c(rep("R", 6)),
                              Direction = c(rep("Inbound", 6)),
                              Stop.Sequence = c(5, 2, 6, 3, 1, 4),
                              n_obs = c(rep(3, 6)),
                              mean_delay_gain = c(165, 115, -3, 
                                                  -55.3, NaN, NaN),
                              prop_fail = c(0.667, 0, 0.667, 0, 0, 0.333))
  
  # expect that columns of interest of both tibbles are equal 
  expect_equal(hotspots[, subset_hotspots],
               expected_9_tibble,
               # adding tolerance to tolerate minor mean differences in rounding
      
               # without tolerance added, difference of 0.002 and 6e-04 in
               # mean_delay_gain and prop_fail, respectively
               tolerance = 0.01)
}) 

# test 10: delays_sim
# params include dataframe, n_sims number of simulations, buffer_choices vector, 
# sample_size, early, late, and threshold proportion 

test_that("number of rows returned equals length of buffer_choices vector", {
  
  # run function 
  test_10_df <- delays_carried_over(data = test_9_df,
                                    early = -60, 
                                    late = 300,
                                    min_stops = 2)
  
  # store output of delays_sim function for 4 buffer choices 
  test_10_output <- delays_sim(test_10_df, n_sims = 6, 
                               buffer_choices = c(300, 600, 1000, 1500),
                               sample_size = 10, early = -60, late = 300, 
                               threshold = 0.75)
  
  # number of output rows from delays_sim should be equal to 4
  # length of the buffer_choices vector 
  expect_equal(nrow(test_10_output), 4) 
  
}) 

# test 11: simulate_stop_buffer negative test

# params include intra_Data, target_stops, buffer_sec, early, late
# return data frame with one row per stop, with buffer_added, adjusted_delay
# on_time_before, on_time_after

# param buffer_sec expects input >= 1
# function should fail if buffer_sec is less than 1

test_that("simulate_stop_buffer fails when buffer_sec is less than 1", {
  
  target_stops_test <- tibble(Route = c("R", "R"),
                              Direction = c("Inbound", "Inbound"),
                              Stop.Sequence = c(1, 2) )
  
  expect_error(simulate_stop_buffer(intra_data = test_6_result, 
                                    target_stops = target_stops_test, 
                                    buffer_sec = 0, early = -60, late = 300))
})

