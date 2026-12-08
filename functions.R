library(dplyr)

#' Delays carried over by consecutive trips in a run
#' 
#' @description summarizes every RIPTA bus trip and compares each trip with the previous trip in the
#' same run to determine if a delay carries over across the layover. runs are identified by data, driver ID,
#' run ID, and route
#' 
#' @param data data frame, on-time RIPTA performance data (one row per stop)
#' @param early numeric, delay (sec) below which an arrival is too early (ex. -60)
#' @param late numeric, delay (sec) above which an arrival is too late (ex. 300)
#' @param min_stops integer, minimum number of early/late stops in a trip for it to be
#' flagged for added buffer time (ex. 3)
#' 
#' @return data frame with one row per trip, ordered in chronological order within each run. each row contains info on
#' start/end delay, delay growth over trip, number of early/late stops, whether buffer should be added, 
#' trip start/end times, prev trip's end delay, next trip's start delay, change in delay over layover, scheduled
#' layover, how much delay is absorbed, and if lateness carried over

delays_carried_over <- function(data, early, late, min_stops) {

  #1. Summarize individual trip
  trip_summary <- data %>%
    arrange(Date, Driver.ID, RunId, Route, Trip, Stop.Sequence) %>%
    group_by(Date, Driver.ID, RunId, Route, Trip) %>%
    summarize(
      
      # identify delay at the first stop and last stop of the trip
      start_delay = first(Delay.Sec),
      end_delay = last(Delay.Sec),
      
      # determine how much delay grew or shrank over the trip
      trip_delay_growth = end_delay - start_delay,
      
      # sum number of stops that do not meet on-time threshold based on 
      # early and late parameters 
      # hannah: should we separate early and late? 
      n_fail = sum(Delay.Sec < early | Delay.Sec > late, na.rm = TRUE),
      
      # determine whether or not additional buffer time should be added
      allocate_buffer_time = ifelse(n_fail >=  min_stops, 
                                    "YES", 
                                    "NO"),
      
      #record the start and end times of the individual trip
      trip_start = first(Scheduled.Time),
      trip_end = last(Scheduled.Time),
      .groups = "drop"
    ) 
  
  # hannah: return a dataframe with the number of failed on-time performance 
  # points, boolean value for whether to allocate buffer time, and the start and
  # end time of the trip

  #2. Compare consecutive trips in the same run
  #Note: do not group by trip, since we want to look at different trips on the same run.
  trip_summary <- trip_summary %>%
    arrange(Date, Driver.ID, RunId, Route, trip_start) %>%
    group_by(Date, Driver.ID, RunId, Route) %>%
    mutate(
      #determine previous trip's ending delay and next trip's starting delay
      previous_trip_end_delay = lag(end_delay),
      next_trip_start_delay = lead(start_delay),
      #determine change in the delay across the layover (if negative, then the delay recovered)
      delay_change_at_start = start_delay - previous_trip_end_delay,
      # scheduled layover (in seconds) between previous trip's end and this trip's start
      buffer_scheduled = as.numeric(difftime(trip_start, lag(trip_end), units = "secs")),
      # determine share of the previous trip's late delay absorbed by the layover
      delay_absorbed = ifelse(previous_trip_end_delay > 0,
                              pmin(previous_trip_end_delay - start_delay,
                                   previous_trip_end_delay) /
                                previous_trip_end_delay,
                              NA),
      # does lateness carry over into this trip?
      carried_over = previous_trip_end_delay > late & start_delay > late
    ) %>%
    ungroup()

  trip_summary
  }

#' Delay at each stop within a trip (intra-trip delay)
#'
#' @description for every stop, determine how much delay was gained or recovered since the previous stop
#' in same trip. determine whether the arrival was not on time and which stop is most delayed.
#' 
#' @param data dataframe, on-time RIPTA performance data (one row per stop)
#' @param early numeric, delay (sec) below which an arrival is too early (ex. -60)
#' @param late numeric, delay (sec) above which an arrival is too late (ex. 300)
#'
#' @return data frame, one row per stop, with delay growth from stop to stop (positive means 
#' delay gained and negative means delay recovered) and info on the stop for which the delay is highest

intra_trip_delay <- function(data, early, late) {
  data %>%
    arrange(Date, Driver.ID, RunId, Route, Trip, Stop.Sequence) %>%
    group_by(Date, Driver.ID, RunId, Route, Trip) %>%
    mutate( 
      #delay change since the previous stop (delay gained would be positive; delay recovered would be negative)
      delay_change_from_prev_stop = Delay.Sec - lag(Delay.Sec),
      fail = (Delay.Sec < early | Delay.Sec > late),
      #determine the stop at which the trip is delayed most
      max_delay_stop = row_number() == which.max(Delay.Sec)
     ) %>%
    ungroup()
  }

#' Stop positions where the delay builds up the most
#' 
#' @description average the stop-level results across all trips to show (for each route and stop position) 
#' typical gains in delay, how late buses are, and how often arrivals are early/late
#' @param intra_data data frame, output of intra_trip_delay()
#' 
#' @return data frame, one row per route and stop position, with mean_delay_gain, mean_delay, 
#' prop_fail, and n_peak_here

#Summarize: on average, which stops gain the most delay? 
#We will use this information to determine at what points in a run additional buffer time would be most beneficial.
delay_hotspots <- function(intra_data) {
  intra_data %>%
    group_by(Route, Stop.Sequence) %>%
    summarize(
      mean_delay_gain = mean(delay_change_from_prev_stop, na.rm = TRUE),
      mean_delay = mean(Delay.Sec, na.rm = TRUE), 
      prop_fail = mean(fail, na.rm = TRUE), 
      n_peak_here = sum(max_delay_stop, na.rm = TRUE),
      .groups = "drop"
    ) %>%
    arrange(desc(mean_delay_gain))
  }
      
#' Simulation to determine appropriate buffer times to add to trips
#' 
#' @description for each tested buffer time, draw random samples of trip starting delays, 
#' subtract the buffer, and determine what share of trips would start on-time.
#'
#' @param trip_summary output of delays_carried_over()
#' @param n_sims integer, number of simulations per buffer amount
#' @param buffer_choices numeric vector, additional buffer times to test out (sec)
#' @param sample_size integer, number of trips sampled for each simulation
#' @param early numeric, delay (sec) below which an arrival is too early (ex. -60)
#' @param late numeric, delay (sec) above which an arrival is too late (ex. 300)
#' @param threshold numeric, required share of on-time trip starts (ex. 0.75)
#'
#' @return data frame with one row per buffer containing buffer_sec, mean_on_time, lower_95, 
#' upper_95, and meets_threshold

delays_sim <- function(trip_summary, n_sims, buffer_choices, sample_size, early, late, threshold) {
  #keep trips that follow another trip in the same run
  eligible <- trip_summary %>%
    filter(!is.na(previous_trip_end_delay))
  start_delays <- eligible$start_delay
	results <- lapply(buffer_choices, function(buffer) {
	  on_time_share <- replicate(n_sims, {
	    sampled <- sample(
	      start_delays,
	      size = sample_size, 
	      replace = TRUE)
	    #subtract the buffer time from the sampled starting delay
	    adjusted <- sampled - buffer
	    #determine share that are on time
	    mean(adjusted >= early & adjusted <= late)
	  })

		data.frame(
			buffer_sec = buffer,
			mean_on_time = mean(on_time_share), 
			lower_95 = quantile(on_time_share, 0.025),
			upper_95 = quantile(on_time_share, 0.975), 
			meets_threshold = mean(on_time_share) >= threshold
			)
		})
	bind_rows(results)
}
