# STAT 1560 Final Project - How Do Delays Carry Over Between and Within Trips?

# Project Title
STAT 1560 Final Project - Rhode Island Public Transit Authority (RIPTA) Bus Delays and Buffer Time

# Purpose
Evaluate delay patterns within and between RIPTA trips. Simulate buffer time additions to bus schedules. 

## Research Questions
How do delays carry over between consecutive Rhode Island Public Transit Authority (RIPTA) bus trips within the same run? 
How much additional buffer time between trips, and at what points in a run, would be needed to absorb these delays and improve on-time performance? 

## Structure

```
project/
├── data/
├── .gitignore.R/
├── images/
├── R/
│   └── functions.R
├── scripts/
│   └── ripta_analysis.R
├── tests/
│   └── test_ripta.R
└── README.md
└── code_review.qmd
```

## Dependencies

The project uses the following R packages: tidyverse (dplyr, ggplot2), hms, testthat. 

Install the packages once: 

```r
install.packages(c("tidyverse", "hms", "testthat"))
```

## Data
Data are not included in this repository. Source: Rhode Island Public Transit Authority.
To run the code, put the the data in `data/`.

| Column | Description |
| :--- | ---: | 
| `Date` | Date in YYYY-MM-DD format |
| `Driver.ID` | Driver ID |
| `Route` | Route | 
| `Trip` | Trip | 
| `RunId` | Numeric identifier of run | 
| `Direction` | Inbound or outbound |
| `Stop` | Four-letter stop abbreviation | 
| `Stop.Sequence` | Numeric stop sequence | 
| `Scheduled.Time` | Expected arrival time | 
| `Actual.Arrival.Time` | Observed arrival time | 
| `Delay.Sec` | Difference between expected and observed time in seconds | 
| `Stop.Lat` | Latitude of stop | 
| `Stop.Lng` | Longitude of stop | 

## Usage: Running the Tests

Load your on-time performance dataset into the data folder. 

Open the project's main folder in R, then run: 

```r
source("R/functions.R")
```

- delays_carried_over() tracks how delays are carried over between consecutive trips
- delays_sim() simulates different buffer time additions, determining how much time may improve on-time departures
- intra_trip_delay() identifies how delays change within a trip and flags early/late arrivals
- delay_hotspots() identifies stops on a particular route and direction where delays often build up
- simulate_stop_buffer() tests how much additional buffer time at specific stops affects delays 
- max_min_delayed_stops() identifies an adjustable amount of the most and least delayed stops 

## Usage: Running the Analysis

Run the following: 

```r
source("scripts/ripta_analysis.R")
```
1. The script begins with setting the seed, loading the packages/CSV file, data cleaning, and setting the parameters (i.e. early, late, min_stops).
2. Write CSV to determine trips analyzed, trips flagged for additional buffer time, and median change in delay across the layover.
3. Write CSV to determine if increasing a scheduled layover helps late buses recover.
4. Create plot to compare delay at the end of one trip to the start of the next trip.
5. Write CSV to understand mean delay gained, proportion of failed on-time perforamnce trips, and delayed stops across multiple runs.
6. Create plot of average delay by stop position within a trip.
7. Write CSV identifying the most and least delayed stops within each trip.
8. Write CSV containing simulation results for varying buffer times.
9. Create plot of simulation results for varying buffer times.
10. Write CSV for simulation results for buffer times applied to specific stops.
11. Create plot of simulation results for buffer times applied to specific stops.

## Output Files
ripta_analysis.R writes the following to /results: 

| File | Description |
| :--- | ---: | 
| `buffer_location_summary.csv` | CSV summarizing buffer locations |
| `buffer_simulation.png` | Plot of on-time share of trip starts vs. additional buffer time | 
| `buffer_simulation_results.csv` | CSV containing columns buffer_sec, mean_on_time, lower_95, upper_95, and meets_threshold |
| `carryover_scatter.csv` | Plot of next trip starting delay vs. previous trip end delay | 
| `carryover_summary.csv` | CSV with rows total trips analyzed, trips flagged for additional buffer, trips following another in same run, share where previous end and current start are delayed, median scheduled layover, and median change in delay across layover | 
| `check_buffer.csv` | CSV containing columns layover_length, n_trips, avg_share_delay_absorbed, median_share_delay_absorbed, share_carried_over |
| `delay_hotspots.csv` | Orders stops on a route and direction with highest mean delay gained | 
| `highlighted_stops.csv` | Identifies X most delayed and Y least delayed stops | 
| `intra_trip_delay.png` | Plot of average delay by stop position in a trip | 
| `stop_buffer_results.csv` | CSV with columns buffer_time and share_on_time | 
| `stop_buffer_simulation.png` | Plot of proportion of on-time arrivals vs. buffer time added at target stop | 
| `top_hotspots.csv` | CSV containing columns Route, Direction, Stop.Sequence, n_obs, avg_delay_gained_sec, avg_delay_sec, share_early_or_late | 
| `trip_summary.csv` | CSV containing information on how delays carry over consecutive trips | 

## Instructions for Tests and Checks
The functions.R code contains stopif() checks. If an empty dataframe or an incompatible data type is passed through as a parameter, the function will output an error message. 

The test script is located in the /tests folder. The test script contains sample dataframes and parameters, but these can be edited. 

Tests verify the functions in functions.R: delays_carried_over, delays_sim, intra_trip_delay, max_min_delayed_stops, delay_hotspots. Furthermore, there are positive and negative tests. Positive tests check if the function is returning the intended output on a small toy dataset. Negative tests check for an intended error due to an incorrect input. For example, a character vector passed to a parameter expecting a numeric input should yield an error. 

## Results and Recommendation

We analyzed 337153 total trips. The median scheduled layover was 1080 seconds. The median change in delay across the layover was 11 seconds.

Of these 337153 trips, 77683 (23%) were flagged as candidates for additional buffer time. We define candidacy for additional buffer time as 3 or more delayed stops. 299683 trips followed another trip in the same run.

As observed in stop_buffer_simulation.png, there is a positive association between increased buffer time at hotspot stops and increased proportion of on-time arrivals.

However, it is unreasonable to continuously add buffer time in the real world. Our goal is to select the minimum buffer time addition that allows the simulation to meet the on-time performance threshold. Per buffer_simulation.png, 75% of simulated trips began on time if approximately 30 seconds of buffer time are added. 

The greatest delay hotspots include Route 68 Outbound Stop 2 (average gain in delay of 1253 seconds, n = 1791), Route 24 Inbound Stop 11 (average gain in delay of 625 seconds, n = 52), and Route 24 Inbound Stop 5 (average gain in delay of 520 seconds, n = 530). 

## Student Contributions
We worked together in developing our research questions and understanding the datasets. We both contributed to writing code, documenting, debugging, making the function flowchart, and the final presentation. Anna wrote most of the functions and the analysis script. Hannah created the max_min_delay_stops function, wrote the test script, and contributed to the README.md. 
