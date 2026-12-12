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

Load your on-time performance dataset into the data folder. Run functions.R in /R. If desired, run test_ripta.R in /tests to check functions work as intended. 

- delays_carried_over() tracks how delays are carried over between consecutive trips
- delays_sim() simulates different buffer time additions, determining how much time may improve on-time departures
- intra_trip_delay() identifies how delays change within a trip and flags early/late arrivals
- delay_hotspots() identifies stops on a particular route and direction where delays often build up
- simulate_stop_buffer() tests how much additional buffer time at specific stops affects delays 
- max_min_delayed_stops() identifies an adjustable amount of the most and least delayed stops 

When satisfied, run ripta_analysis.R to generate figures and tables. Figures and tables will populate in the /results folder. 
```r
source("R/functions.R")
source("scripts/ripta_analysis.R")
```


## Instructions for Checks
The test script is located in the /tests folder. The test script contains sample dataframes and parameters, but these can be edited. 

Tests verify the functions in functions.R: delays_carried_over, delays_sim, intra_trip_delay, max_min_delayed_stops, delay_hotspots. Furthermore, there are positive and negative tests. Positive tests check if the function is returning the intended output on a small toy dataset. Negative tests check for an intended error due to an incorrect input. For example, a character vector passed to a parameter expecting a numeric input should yield an error. 

## Student Contributions
We worked together in developing our research questions and understanding the datasets. We both contributed to writing code, documenting, debugging, making the function flowchart, and the final presentation. Anna wrote most of the functions and the analysis script. Hannah created the max_min_delay_stops function, wrote the test script, and contributed to the README.md. 
