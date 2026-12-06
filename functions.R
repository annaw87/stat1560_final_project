#' function 1: how bus trip delays carry over 

#' @param data data frame, on-time RIPTA performance data
#' @param  numeric value at which a trip is too early (ex. < -60 sec)
#' @param numeric value at which a trip is late (ex. > 300 sec)
#' @param min_stops integer, minimum number of stops failing performance 
#' criteria for which the route should be allocated buffer time (ex. 3 stops)
#' 
#' @return trip_summary data frame containing integer of failed on-time
#' performance station, boolean of whether buffer time should be added, 
#' and POSIX.ct time of start and end time of the trip 
#
delays_carried_over <- function(data, early, late, min_stops) {
  trip_summary <- data %>%
    group_by(Date, Driver.ID, RunId, Route, Trip) %>%
    summarize(
      
      # identify delay at the beginning and end of single trip
      start_delay = first(Delay.Sec), 
      end_delay = last(Delay.Sec),
      
      # determine how delay at beginning of trip compares to delay at end of 
      # single trip
      trip_delay_growth = end_delay - start_delay,
      
      # sum number of stops that do not meet on-time threshold based on 
      # early and late parameters 
      # hannah: should we separate early and late? 
      n_fail = sum(Delay.Sec < early | Delay.Sec > late),
      
      # determine whether or not additional buffer time should be added
      allocate_buffer_time = ifelse(n_fail >=  min_stops, 
                                    Yes, 
                                    No),
      
      #record the start and end times of the individual trip
      trip_start = first(as.POSIXct(Scheduled.Time)),
      trip_end = last(as.POSIXct(Scheduled.Time)),
      ungroup) 
  
  # hannah: return a dataframe with the number of failed on-time performance 
  # points, boolean value for whether to allocate buffer time, and the start and
  # end time of the trip
  return(trip_summary)
  
  }

#' function 2: simulation to determine appropriate buffer times to add to trips
#' 
#' @param data dataframe, on-time performance data
#' @param n_sims integer, number of simulations
#' @param buffer_choices numeric vector, buffer times to test out
#' @param early numeric, value at which a trip is too early
#' @param late numeric, value at which a trip is late
#' @return 








