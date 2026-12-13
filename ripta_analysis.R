# RIPTA Run Analysis

# Disclaimer: We used AI (Claude) to make our visualizations more appealing. 
# Here is the prompt: "Make the visualization more visually appealing, 
# but don't modify the labels/baseline R code. 
# Output a single script like the input script."

# load packages
library(dplyr)
library(ggplot2)

# call source for functions script
source("functions.R")

# set seed
set.seed(1560) 

#plot styling (shared by all figures)
navy <- "#1F3A5F"
blue <- "#2C7FB8"
orange <- "#D55E00"
direction_colors <- c("#D55E00", "#009E73", "#CC79A7", "#E69F00", "#7B4FA3",
                     "#8C510A")

theme_ripta <- theme_minimal(base_size = 13) +
  theme(
    plot.title = element_text(face = "bold", size = 16, color = navy),
    plot.subtitle = element_text(color = "grey40", margin = margin(b = 12)),
    plot.title.position = "plot",
    axis.title = element_text(color = "grey25"),
    axis.title.x = element_text(margin = margin(t = 10)),
    axis.title.y = element_text(margin = margin(r = 10)),
    axis.text = element_text(color = "grey40"),
    panel.grid.minor = element_blank(),
    panel.grid.major = element_line(color = "grey90", linewidth = 0.4),
    strip.text = element_text(face = "bold", color = "white", margin = margin(4, 4, 4, 4)),
    strip.background = element_rect(fill = navy, color = NA),
    legend.position = "top",
    legend.justification = "left",
    plot.margin = margin(16, 20, 12, 16)
  )

#1. LOAD DATA
otp <- read.csv("data/otp_simulated.csv", stringsAsFactors = FALSE)

#cleaning
otp <- otp %>% 
  #convert scheduled and arrival times into date-time objects
  mutate(Scheduled.Time = as.POSIXct(Scheduled.Time, tz = "America/New_York"),
         Actual.Arrival.Time = as.POSIXct(Actual.Arrival.Time, tz = "America/New_York"))%>%
  #only keep observations where delay is not missing
  filter(!is.na(Delay.Sec))

#assign early/late values, min_stops
early <- -60
late <- 300
min_stops <- 3

#2. delays_carried_over function

#determine if delays carry over between consecutive trips
trip_summary <- delays_carried_over(otp, early = early, late = late, min_stops = min_stops)

write.csv(trip_summary, "results/trip_summary.csv", row.names = FALSE)

#determine where flagged trips need additional time
buffer_location_summary <- trip_summary %>%
  count(buffer_location) %>%
  #show what fraction of the trips falls into each category
  mutate(share = round(n/sum(n),3))

write.csv(buffer_location_summary, "results/buffer_location_summary.csv", 
          row.names = FALSE)

#only keep trips that follow another trip in the same run
following <- trip_summary %>%
  filter(!is.na(previous_trip_end_delay))

carryover_summary <- tibble(
  Description = c(
    "Total Trips Analyzed",
    paste("Trips Flagged For Additional Buffer (>=", min_stops, "late stops)"),
    "Trips That Follow Another Trip in Same Run",
    "Of These, Share Where Both Previous Trip Ended and This Trip Began Late", 
    "Median Scheduled Layover (Sec)",
    "Median Change in Delay Across the Layover (Sec)"
  ),
  Value = c(
    #count number of trips
    nrow(trip_summary), 
    #sum of how many trips are flagged
    paste(sum(trip_summary$allocate_buffer_time == "YES"),
          #trips flagged turned into a percentage
          "(", round(100 * mean(trip_summary$allocate_buffer_time == "YES"),1),"%)"),
    #count how many trips follow another trip
    nrow(following), 
    #determine share of trips where previous trip ended late and this one started late
    #convert to a percentage
    paste(round(100 * mean(following$carried_over, na.rm = TRUE),1),"%"),
    #determine median scheduled layover (in sec, rounded)
    round(median(following$buffer_scheduled, na.rm = TRUE)), 
    #determine median change in delay across layover (- means layover recovers delay)
    round(median(following$delay_change_at_start, na.rm = TRUE))
  )
)

print(carryover_summary)
write.csv(carryover_summary, "results/carryover_summary.csv", row.names = FALSE)

#determine if a longer scheduled layover would help a late bus recover

#only keep trips whose previous trip ended late according to RIPTA
late_previous <- following %>%
  filter(previous_trip_end_delay > late)

#group the layovers by their scheduled length
late_previous <- late_previous %>%
  mutate(layover_length = case_when(
    is.na(buffer_scheduled) | buffer_scheduled < 0 ~ NA,
    buffer_scheduled <= 120 ~ "0-120 sec",
    buffer_scheduled <= 300 ~ "121-300 sec",
    buffer_scheduled <= 600 ~ "301-600 sec",
    TRUE ~ "Over 600 sec"
  ))

#for each layover grouping, determine number of trips, how much delay was recovered,
#and how frequently lateness carried into next trip
check_buffer <- late_previous %>%
  group_by(layover_length) %>%
  summarize(
    n_trips = n(),
    avg_share_delay_absorbed = round(mean(delay_absorbed, na.rm = TRUE), 2),
    median_share_delay_absorbed = round(median(delay_absorbed, na.rm = TRUE), 2),
    share_carried_over = round(mean(carried_over, na.rm = TRUE), 2),
    .groups = "drop"
  )
print(check_buffer)
write.csv(check_buffer, "results/check_buffer.csv", row.names = FALSE)

#create plot to show delay at end of one trip compared to start of the next trip
p1 <- ggplot(following, aes(x = previous_trip_end_delay, y = start_delay)) + 
  geom_point(alpha = 0.15, color = navy, size = 1.4, stroke = 0) + 
  #line to show if there is no change across the layover
  geom_abline(slope = 1, intercept = 0, linetype = "dashed",
              color = "grey30", linewidth = 0.7) +
  geom_hline(yintercept = late, color = "#56B4E9", linewidth = 1) + 
  labs(title = "Delay at End of Previous Trip vs. Start of Next Trip",
       subtitle = "Dashed Line - No Delay Recovered, Blue Line - Late Cutoff (300 sec)",
       x = "Previous Trip End Delay (Sec)",
       y = "Next Trip Start Delay (Sec)") +
  theme_ripta

ggsave("results/carryover_scatter.png", p1, width = 9, height = 7, dpi = 300, bg = "white")

#3. intra_trip_delay function and max_min_delayed_stops function

#want to determine how delays change between stops within each trip
intra <- intra_trip_delay(otp, early = early, late = late)
#take the output from intra_trip_delay() and run the delay_hotspots function
#returns data frame with one row per route, direction, and stop position, with n_obs, 
#mean_delay_gain, mean_delay, prop_fail, and n_peak_here
hotspots <- delay_hotspots(intra)

write.csv(hotspots, "results/delay_hotspots.csv", row.names = FALSE)

#want to determine at which stops delays build up the most
#find the top 10 route-direction-stop combinations
top_hotspots <- hotspots %>%
  filter(n_obs >= 30) %>%
  #sort from largest delay gain to smallest
  arrange(desc(mean_delay_gain)) %>%
  #select top 10 rows
  head(n = 10) %>%
  mutate(avg_delay_gained_sec = round(mean_delay_gain), 
         avg_delay_sec = round(mean_delay), 
         #round to 2 decimal places
         share_early_or_late = round(prop_fail, 2)) %>%
  select(Route, Direction, Stop.Sequence, n_obs, avg_delay_gained_sec, 
         avg_delay_sec, share_early_or_late)

write.csv(top_hotspots, "results/top_hotspots.csv", row.names = FALSE)

p2 <- hotspots %>%
  ggplot(aes(x = Stop.Sequence, y = mean_delay, color = factor(Direction))) + 
  #late cutoff (drawn first so the data sits on top)
  geom_hline(yintercept = late, color = blue, linetype = "dashed", linewidth = 0.6) +
  geom_line(linewidth = 0.9, lineend = "round") + 
  scale_color_manual(values = direction_colors) +
  #create a separate graph for each route
  facet_wrap(~ Route) +
  labs(title = "Average Delay By Stop Position Within a Trip",
       subtitle = "Blue Dashed Line - RIPTA's Late Cutoff (300 Sec)",
       x = "Stop Position in Trip", y = "Average Delay (Sec)",
       color = "Direction") +
  theme_ripta +
  theme(panel.border = element_rect(color = "grey85", fill = NA),
        panel.spacing = unit(0.9, "lines"))

ggsave("results/intra_trip_delay.png", p2, width = 14, height = 10, dpi = 300, bg = "white")

# filter to on time performance data for a single route: route 1 
# the max_min_data function is able to run on full dataset as well,
# the output csv file is just very large and overwhelms the push 
max_min_data <- otp %>%
  filter(Route == 1)

#identify the 2 most delayed and 2 least delayed stops within each trip
highlighted_stops <- max_min_delayed_stops(max_min_data, n_stops_max = 2, n_stops_min = 2)

write.csv(highlighted_stops, "results/highlighted_stops.csv", row.names = FALSE)


#4. delays_sim function

#establish required share of on-time trip starts
threshold <- 0.75
buffer_choices <- seq(0,600,by=60)

sim_results <- delays_sim(trip_summary, 
                          n_sims = 1000,
                          #test these buffer amounts
                          buffer_choices = buffer_choices,
                          #randomly sample this many trip starting delays
                          sample_size = 1000,
                          early = early, 
                          late = late, 
                          threshold = threshold)

write.csv(sim_results, "results/buffer_simulation_results.csv", row.names = FALSE)

#identify the smallest buffer amounts that meet the on-time threshold
#sim_results$buffer_sec accesses the column with the buffer amounts
#sim_results$meets_threshold accesses the variable that says whether each
#buffer meets the threshold (true/false)
buffers_that_work <- sim_results$buffer_sec[sim_results$meets_threshold]

if (length(buffers_that_work) == 0) {
  cat("No tested buffer reaches the", threshold*100, "% on-time threshold\n")
} else {
  #find the smallest buffer amount that meets the threshold
  recommended_buffer <- min(buffers_that_work) 
  cat("Smallest buffer that reaches the", threshold*100, "% threshold\n",
      recommended_buffer, "seconds\n")
}

#create graph of sim results
p3 <- ggplot(sim_results, aes(x = buffer_sec, y = mean_on_time)) +
  #adds shaded area around the avg on-time share
  geom_ribbon(aes(ymin = lower_95, ymax = upper_95), fill = orange, alpha = 0.18) + 
  #adds horizontal line at the threshold amount
  geom_hline(yintercept = threshold, linetype = "dashed", color = blue, linewidth = 0.8) +
  geom_line(color = orange, linewidth = 1.1) +
  geom_point(shape = 21, fill = "white", color = orange, size = 3, stroke = 1.2) +
  scale_x_continuous(breaks = buffer_choices) +
  labs(title = "On-Time Share of Trip Starts vs. Additional Buffer Time",
       subtitle = "Dashed Line - Required On-Time Share",
       x = "Additional Buffer Time (in Seconds)",
       y = "Share of Trips That Start On Time") +
  theme_ripta

ggsave("results/buffer_simulation.png", p3, width = 9, height = 6, dpi = 300, bg = "white")

#5. simulate_stop_buffer function

#looking at adding time to the top 3 hotspot stops with the most delay gained
stop_targets <- top_hotspots %>%
  filter(avg_delay_gained_sec > 0) %>%
  head(n = 3)

#keep only rows in intra whose route and direction are also in stop_targets
affected <- intra %>%
  semi_join(stop_targets, by = c("Route", "Direction")) 

#run code inside for each amount of added time
stop_results <- lapply(c(0,30,60,90,120), function (buffer_sec) {
  simulate_stop_buffer(affected, stop_targets, buffer_sec, early, late) %>%
    summarize(buffer_sec = buffer_sec, 
              share_on_time = mean(on_time_after))
}) %>%
  bind_rows()

write.csv(stop_results, "results/stop_buffer_results.csv", row.names = FALSE)

#create graph to display stop simulation results
p4 <- ggplot(stop_results, aes(x = buffer_sec, y = share_on_time)) + 
  geom_line(color = navy, linewidth = 1.1) + 
  geom_point(shape = 21, fill = "white", color = navy, size = 4, stroke = 1.4) + 
  scale_x_continuous(breaks = stop_results$buffer_sec) +
  labs(title = "On-Time Share of Arrivals vs. Time Added at Hotspot Stops", 
       x = "Time Added at Target Stop (Sec)",
       y = "Share of On-Time Arrivals") +
  theme_ripta

ggsave("results/stop_buffer_simulation.png", p4, width = 9, height = 6, dpi = 300, bg = "white")