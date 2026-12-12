# load packages
library(dplyr)

#' Delays carried over by consecutive trips in a run
#' 
#' @description summarizes every RIPTA bus trip and compares each trip with the 
#' previous trip in the same run to determine if a delay carries over across the 
#' layover. runs are identified by date, driver ID, run ID, and route
#' 
#' @param data data frame, on-time RIPTA performance data (one row per stop)
#' @param early numeric, delay (sec) below which an arrival is too early (ex. -60)
#' @param late numeric, delay (sec) above which an arrival is too late (ex. 300)
#' @param min_stops integer, minimum number of late stops in a trip for it 
#' to be flagged for added buffer time (ex. 3)
#' 
#' @return data frame with one row per trip, ordered in chronological order within 
#' each run. each row contains info on start/end delay, delay growth over trip, 
#' number of early/late stops, whether buffer should be added, trip start/end times, 
#' prev trip's end delay, next trip's start delay, change in delay over layover, 
#' scheduled layover, how much delay is absorbed, if lateness carried over, and where
#' added time should go (buffer_location: "layover" or "running time" or "none")
delays_carried_over <- function(data, early, late, min_stops) {
  
  #0. check the input parameters are appropriate for downstream
  # computations: data, early, late, and min_stops 
  
  # check if dataframe is empty 
  if (nrow(data) == 0) {
    stop("Cannot calculate delays carried over - input dataframe is empty")
  }
  
  # check input columns are present 
  needed <- c("Date", "Driver.ID", "RunId", "Route", "Trip", "Stop.Sequence",
              "Delay.Sec", "Scheduled.Time")
  if (!all(needed %in% names(data))) {
    stop("Data missing required columns")
  }
  
  # check Delay.Sec is numeric
  if (!is.numeric(data$Delay.Sec)) {
    stop("Delay.Sec must be numeric")
  }
  
  # check Scheduled.Time is in POSIXct format
  if (!inherits(data$Scheduled.Time, "POSIXct")){
    stop("Scheduled.Time must be a date-time (use as.POSIXct first)")
  }
  
  # check early and late thresholds are numeric
  if (!is.numeric(early) || !is.numeric(late)) {
    stop("Early and late must be numbers")
  }
  
  # check that the minimum number of stops is numeric and must be at least 1 
  if (!is.numeric(min_stops) || min_stops < 1) {
    stop ("Minimum number of stops must be positive number")
  }

  #1. Summarize individual trip
  # goal: calculate how delayed the bus was at beginning and end of each trip
  # how much delay changed, and whether additional buffer time is needed
  
  trip_summary <- data %>%
    # sort data set by date, driver id, run id, route, trip #, and stop sequence
    arrange(Date, Driver.ID, RunId, Route, Trip, Stop.Sequence) %>%
    # group data by individual trips
    group_by(Date, Driver.ID, RunId, Route, Trip) %>%
    summarize(
      
      # identify delay at the first stop and last stop of the trip
      start_delay = first(Delay.Sec),
      end_delay = last(Delay.Sec),
      
      # determine how much delay grew or shrank over the trip
      # negative means bus recovered time and positive means bus became more 
      # delayed
      trip_delay_growth = end_delay - start_delay,
      
      # count number of stops that arrive too early
      n_early = sum(Delay.Sec < early, na.rm = TRUE),
      
      #count number of stops that arrive too late
      n_late = sum(Delay.Sec > late, na.rm = TRUE),
      
      # flag trips that have at least min_stops number of early stops
      # create new variable consider_timetable_change 
      consider_timetable_change = ifelse(n_early >= min_stops,
                                         "YES",
                                         "NO"),
      
      # flag trips that have at least min_stops number of late stops
      # note: see buffer_location for whether the fix is layover or running time
      allocate_buffer_time = ifelse(n_late >=  min_stops, 
                                    "YES", 
                                    "NO"),
      
      # record the start and end times of the individual trip
      trip_start = first(Scheduled.Time),
      trip_end = last(Scheduled.Time),
      .groups = "drop"
    ) 

  #2. Compare consecutive trips in the same run
  # goal: determine if a bus that finishes one trip late starts the next trip
  # late
  
  trip_summary <- trip_summary %>%
    # sort trips in chronological order within each run
    arrange(Date, Driver.ID, RunId, trip_start) %>%
    # group trips by date, driver id, and run id
    # note: do not group by trip or route, since we want to look at different 
    # trips on the same run, even when the run switches routes
    group_by(Date, Driver.ID, RunId) %>%
    mutate(
      # determine previous trip's ending delay
      previous_trip_end_delay = lag(end_delay),
      # determine next trip's starting delay 
      next_trip_start_delay = lead(start_delay),
      # determine change in the delay across the layover (if negative, then the
      # delay recovered)
      delay_change_at_start = start_delay - previous_trip_end_delay,
      # scheduled layover (in seconds) between previous trip's end and current
      # trip's start
        # trip_start finds current trip's scheduled starting time
        # lag(trip_end) finds previous trip's scheduled ending time
      buffer_scheduled = as.numeric(difftime(trip_start, lag(trip_end), 
                                             units = "secs")),
      # determine share of the previous trip's late delay absorbed by the layover
        # check that previous trip ended late
      delay_absorbed = ifelse(previous_trip_end_delay > late,
                              # determine how much delay recovered
                              # compare the amount recovered to original delay
                              # and choose smaller value 
                              # this prevents an early start from making it 
                              # appear 
                              # that the bus recovered more delay than it had in
                              # the first place
                              pmin(previous_trip_end_delay - start_delay,
                                   previous_trip_end_delay) /
                                #divide by original delay to determine how much 
                                # of delay is recovered
                                previous_trip_end_delay,
                              NA),
      # determine if lateness carries over into this trip
      # creates true/false variable
      carried_over = ifelse(is.na(previous_trip_end_delay), NA, 
                            previous_trip_end_delay > late & start_delay > late),
    
      #determine where extra time should go for trips that are flagged
      buffer_location = case_when(
        allocate_buffer_time == "NO" ~ "none",
        is.na(start_delay) ~ NA,
        start_delay > late & row_number() == 1 ~ "departure",
        start_delay > late ~ "layover",
        TRUE ~ "running time"
      )
    ) %>%
    ungroup()

  return(trip_summary)
}

#' Most delayed and least delayed stops within a trip
#' 
#' @description slice the most and least delayed stops within a bus trip based 
#' on Delay.Sec, can adjust the number of stops in each max or min slice
#' 
#' @param data dataframe, on-time RIPTA performance data (one row per stop)
#' @param n_stops_max numeric, number of most delayed stops to slice 
#' @param n_stops_min numeric, number of least delayed stops to slice 

max_min_delayed_stops <- function(data, n_stops_max, n_stops_min) {
  
  # check that the dataframe is empty 
  if (nrow(data) == 0) {
    stop("Cannot calculate delay within trip - input dataframe is empty")
  }
  
  # check that n_stops_max and n_stops_min are non-negative and numeric
  if (!is.numeric(n_stops_max) || !is.numeric(n_stops_min) 
      || n_stops_min < 0 || n_stops_max < 0) {
    stop ("n_stops_max and n_stops_min must be numeric and non-negative")
  }
  
  arranged_data <- data %>%
    # group data by individual trips to identify most and least delayed stops 
    # in a single trip 
    group_by(Date, Driver.ID, RunId, Route, Trip)
  
  most_delayed_stops <- arranged_data %>%
    # slice n_stops_max number of most delayed stops in every trip
    slice_max(order_by = Delay.Sec, n = n_stops_max) 
  
  least_delayed_stops <- arranged_data %>%
    # slice n_stops_min number of least delayed stops in every trip
    slice_min(order_by = Delay.Sec, n = n_stops_min)
  
  # combine the most and least delayed stops 
  highlighted_stops <- rbind(most_delayed_stops, least_delayed_stops) %>%
    #remove grouping so that next steps treat this data as one table
    ungroup() %>%
    #drop stops that are picked by both slices
    distinct() %>%
    # arrange output dataframe by data, driver id, runid, route, trip, delay sec 
    #(within a trip, go from least delayed to most delayed stops)
    arrange(Date, Driver.ID, RunId, Route, Trip, Delay.Sec)
  
  # return the most and least delayed stops 
  return(highlighted_stops)
}

#' Delay at each stop within a trip (intra-trip delay)
#'
#' @description for every stop, determine how much delay was gained or recovered
#' since the previous stop
#' in same trip. determine whether the arrival was not on time and which stop 
#' is most delayed.
#' 
#' @param data dataframe, on-time RIPTA performance data (one row per stop)
#' @param early numeric, delay (sec) below which an arrival is too early 
#' (ex. -60)
#' @param late numeric, delay (sec) above which an arrival is too late 
#' (ex. 300)
#' data, early, and late are the same params as delays_carried_over function
#'
#' @return data frame, one row per stop, with delay growth from stop to stop 
#' (positive means delay gained and negative means delay recovered) 
#' and info on the stop for which the delay is highest

intra_trip_delay <- function(data, early, late) {
  
  # check that input dataframe and numeric parameters meet function criteria
  
  # check if dataframe is empty 
  if (nrow(data) == 0) {
    stop("Cannot calculate delay within trip - input dataframe is empty")
  }
  
  # check input columns are present 
  needed <- c("Date", "Driver.ID", "RunId", "Route", "Trip", "Stop.Sequence",
              "Delay.Sec")
  if (!all(needed %in% names(data))) {
    stop("Data missing required columns")
  }
  
  # check Delay.Sec is numeric
  if (!is.numeric(data$Delay.Sec)) {
    stop("Delay.Sec must be numeric")
  }
  
  # check early and late thresholds are numeric
  if (!is.numeric(early) || !is.numeric(late)) {
    stop("Early and late must be numbers")
  }
    
    intra_data <- data %>%
      # sort data in chronological order
      arrange(Date, Driver.ID, RunId, Route, Trip, Stop.Sequence) %>%
      # group data by individual trips because we want to compare each stop with 
      # previous stop in same trip
      group_by(Date, Driver.ID, RunId, Route, Trip) %>%
      mutate( 
      # calculate delay change between previous stop and current stop
      # delay gained would be positive; delay recovered would be negative
      delay_change_from_prev_stop = Delay.Sec - lag(Delay.Sec),
      # create true/false variable as an indicator of whether bus too early/late
      fail = (Delay.Sec < early | Delay.Sec > late),
      # determine the single stop where there is the largest delay during the trip
      max_delay_stop = row_number() %in% which.max(Delay.Sec),
     ) %>%
    ungroup()
  
  return(intra_data)
}
  
#' Stop positions where the delay builds up the most
#' 
#' @description average the stop-level results across all trips/drivers/dates
#' to show typical gains in delay, how late buses are, and how often arrivals 
#' are early/late (for each route, direction, and stop position) 
#' @param intra_data data frame, output of intra_trip_delay()
#' 
#' @return data frame, one row per route and stop position, with n_obs,
#' mean_delay_gain, mean_delay, prop_fail, and n_peak_here

# Summarize: on average, which stops gain the most delay? 
# We will use this information to determine at what points in a run additional 
# buffer time would be most beneficial.

delay_hotspots <- function(intra_data) {
  
  # check dataframe is non-empty
  if (nrow(intra_data) == 0) {
    stop("Cannot find delay hotspots - input dataframe is empty")
  }
  
  # check input columns are present
  needed <- c("Route", "Direction", "Stop.Sequence", "Delay.Sec", 
              "delay_change_from_prev_stop","fail","max_delay_stop")
  if (!all(needed %in% names(intra_data))) {
    stop("Data missing required columns")
  }
  
  intra_data %>%
    # group by route, direction (outbound stop #3 and inbound stop #3 are 
    # different), and stop
    group_by(Route, Direction, Stop.Sequence) %>%
    summarize(
      #calculate number of observations behind each average
      n_obs = n(),
      #calculate average change in delay from previous to current stop
      mean_delay_gain = mean(delay_change_from_prev_stop, na.rm = TRUE),
      #calculate average delay at each stop
      mean_delay = mean(Delay.Sec, na.rm = TRUE), 
      #calculate proportion of stops that fail on-time threshold
      prop_fail = mean(fail, na.rm = TRUE), 
      # count how many times the stop had the highest delay within an individual 
      # trip
      # max_delay_stop is either TRUE (1) or FALSE (0)
      n_peak_here = sum(max_delay_stop, na.rm = TRUE),
      .groups = "drop"
    ) %>%
    #sort from highest to lowest average gain in delays
    arrange(desc(mean_delay_gain))
  }
      
#' Simulation to determine appropriate buffer times to add to trips
#' 
#' @description for each tested buffer time, draw random samples of trip 
#' starting delays, subtract the buffer, and determine what share of trips 
#' would start on-time.
#'
#' @param trip_summary output of delays_carried_over()
#' @param n_sims integer, number of simulations per buffer amount
#' @param buffer_choices numeric vector, additional buffer times to test out 
#' (sec)
#' @param sample_size integer, number of trips sampled for each simulation
#' @param early numeric, delay (sec) below which an arrival is too early 
#' (ex. -60)
#' @param late numeric, delay (sec) above which an arrival is too late 
#' (ex. 300)
#' @param threshold numeric, required share of on-time trip starts (ex. 0.75)
#'
#' @return data frame with one row per buffer containing buffer_sec, 
#' mean_on_time, lower_95, upper_95, and meets_threshold

delays_sim <- function(trip_summary, n_sims, buffer_choices, sample_size, early,
                       late, threshold) {
  
  #keep trips that follow another trip in the same run
  eligible <- trip_summary %>%
    filter(!is.na(previous_trip_end_delay))
  
  # identify starting delays of eligible trips
  start_delays <- eligible$start_delay
  
  if (length(start_delays) < 2) {
    stop("Need at least two trips to sample from")
  }
  
  #for each additional buffer time being tested, repeat the simulation
	results <- lapply(buffer_choices, function(buffer) {
	  
	  #repeat the simulation n_sims times for the buffer amount
	  on_time_share <- replicate(n_sims, {
	    
	    #take random sample of starting delays
	    sampled <- sample(
	      start_delays,
	      size = sample_size, 
	      replace = TRUE)
	    
	    #subtract the additional buffer time from each sampled starting delay
	    #a positive buffer would reduce the delay at start of trip
	    #extra buffer time removes lateness, but should not make a late trip start too early
	      #sampled - buffer is delay after additional buffer
	      #pmin(sampled,0) is the floor for each trip (0 if trip late)
	      #take maximum value of the two (ensures that a late trip falls to at most 0)
	    adjusted <- pmax(sampled - buffer, pmin(sampled, 0))
	    
	    #determine share of sampled trips that are on time
	    mean(adjusted >= early & adjusted <= late)
	  })
	  
	  #summarize results for the buffer amount
		buffer_summary <- data.frame(
		  #record additional buffer time tested
			buffer_sec = buffer,
			#calculate average proportion of on-time starts
			mean_on_time = mean(on_time_share), 
			#calculate lower and upper bounds of 95% simulation interval
			lower_95 = quantile(on_time_share, 0.025),
			upper_95 = quantile(on_time_share, 0.975), 
			#determine if the average on-time share meets the threshold
			meets_threshold = mean(on_time_share) >= threshold
			)
		})
	#combine results for all of the buffer times
	bind_rows(results)
}

#' Simulate adding buffer time at specific stops
#' 
#' @description adds buffer time to specific stop positions; each addition will lowed delay
#' at that stop and every subsequent stop in the same trip.
#' 
#' @param intra_data data frame, output of intra_trip_delay()
#' @param target_stops data frame containing columns route, direction, stop sequence, 
#' with one row per stop
#' @param buffer_sec numeric, how much time to add to each stop (in sec)
#' @param early numeric, delay (sec) below which an arrival is too early (ex. -60)
#' @param late numeric, delay (sec) above which an arrival is too late (ex. 300)
#' 
#' @return data frame with one row per stop, with buffer_added (total time added up to this stop), 
#' adjusted_delay, on_time_before, on_time_after

simulate_stop_buffer <- function(intra_data, target_stops, buffer_sec, early, late) {
  
  #check buffer_sec is single, non-negative number
  if (!is.numeric(buffer_sec) || length(buffer_sec) != 1 || 
      is.na(buffer_sec) || buffer_sec < 0) {
    stop("buffer_sec must be single, non-negative number")
  }
  
  targets <- target_stops %>%
    #keep one row for each route, direction, and stop position
    distinct(Route, Direction, Stop.Sequence) %>%
    #add column that has the amount of time to add to each stop
    mutate(added = buffer_sec)
  
  intra_data %>%
    #match the intra_data with route, direction, and stop
    left_join(targets, by = c("Route", "Direction", "Stop.Sequence")) %>%
    #arrange in time chronological order
    arrange(Date, Driver.ID, RunId, Route, Trip, Stop.Sequence) %>%
    #group each trip separately
    group_by(Date, Driver.ID, RunId, Route, Trip) %>%
    mutate(
      #added is missing for every stop that is not a target
      #keep a running total of added buffer time
      buffer_added = cumsum(ifelse(is.na(added), 0, added)),
      #Delay.Sec - buffer_added is the new delay
      #pmin(Delay.Sec, early) is the lowest value allowed (the early cutoff or the 
        #original delay if bus was earlier than that)
      #pmax takes larger of these two values so that the result does not go below 
        #the lowest value
      adjusted_delay = pmax(Delay.Sec - buffer_added, pmin(Delay.Sec, early)), 
      on_time_before = Delay.Sec >= early & Delay.Sec <= late, 
      on_time_after = adjusted_delay >= early & adjusted_delay <= late) %>%
    ungroup() %>%
    select(-added)
}
