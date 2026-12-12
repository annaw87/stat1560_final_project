# STAT 1560 Final Project - How Do Delays Carry Over Between and Within Trips?

#MUST INCLUDE: A README file containing the purpose of the project, information about the structure of your files, and a short demo of how to use the code. Include instructions for running your checks and a brief explanation of what they verify. For group projects, also describe how you developed the overall design together and each student's contributions.

# Project Title
STAT 1560 Final Project - Rhode Island Public Transportation Authority (RIPTA) Bus Delays and Buffer Time

# Purpose
Evaluate delay patterns within and between RIPTA trips. Simulate buffer time additions to bus schedules. 

## Research Question
How do delays carry over between consecutive Rhode Island Public Transportation Authority (RIPTA) bus trips within the same run? 
How much additional buffer time between trips, and at what points in a run, would be needed to absorb these delays and improve on-time performance? 

## Structure

```
project/
├── data/
├── .gitignore
├── images/
├── R/
│   ├── functions.R
├── scripts/
│   └── ripta_analysis.R
├── tests/
│   └── test_ripta.R
└── README.md
└── code_review.qmd
```

## Dependencies

- dplyr
- ggplot2
- hms
- testthat (for tests)

This project uses `renv`. Install the recorded versions with:

```r
renv::restore()
```

## Usage
Load your on-time performance dataset into the data folder. Run functions.R in /R. If desired, run test_ripta.R in /tests to check functions work as intended. When satisfied, run ripta_analysis.R to generate figures and tables. Images and results will populate in the /images and /results folders. 

```r
source("functions.R")
source("ripta_analysis.R")
```

## Instructions for Checks
The test script is located in the /tests folder. The test script contains sample dataframes and parameters, but these can be edited. 

Tests verify the functions: delays_carried_over, delays_sim, intra_trip_delay, max_min_delayed_stops, delay_hotspots. Furthermore, there are positive and negative tests. Positive tests check if the function is returning the intended output on a small toy dataset. Negative tests check for an intended error due to an incorrect input. For example, a character vector passed to a parameter expecting a numeric input should yield an error. 

## Data
Data are not included in this repository. Source: Rhode Island Public Transit Authority.
To run the code, put the the data in `data/`.

## Student Contributions
We worked together in developing our research questions and understanding the datasets. We both contributed to writing code, documenting, debugging, making the function flowchart, and the final presentation. Anna wrote most of the functions and the analysis script. Hannah created the max_min_delay_stops function, wrote the test script, and contributed to the README.md. 
