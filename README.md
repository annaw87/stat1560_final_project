# STAT 1560 Final Project - How Do Delays Carry Over Between and Within Trips?



#MUST INCLUDE: A README file containing the purpose of the project, information about the structure of your files, and a short demo of how to use the code. Include instructions for running your checks and a brief explanation of what they verify. For group projects, also describe how you developed the overall design together and each student's contributions. include library dependencies

# STAT 1560 Final Project - How Do Delays Carry Over Between and Within Trips?

#MUST INCLUDE: A README file containing the purpose of the project, information about the structure of your files, and a short demo of how to use the code. Include instructions for running your checks and a brief explanation of what they verify. For group projects, also describe how you developed the overall design together and each student's contributions.

# Project Title
STAT 1560 Final Project - Rhode Island Public Transportation Authority (RIPTA) Bus Delays and Buffer Time
Purpose: Evaluate delay patterns within and between RIPTA trips. Simulate buffer time additions to bus schedules. 

## Research Question
How do delays carry over between consecutive Rhode Island Public Transportation Authority (RIPTA) bus trips within the same run? 
How much additional buffer time between trips, and at what points in a run, would be needed to absorb these delays and improve on-time performance? 

## Structure
data/ 
images/
R/ 
  functions.R
scripts/
  ripta_analysis.R
results/
tests/
  test_ripta.R

## Dependencies
dplyr, hms, testthat, ggplot2 

## Usage
```r
source("functions.R")
source("ripta_analysis.R")
```

## Data
Data are not included in this repository. Source: Rhode Island Public Transit Authority.
To run the code, put the the data in `data/`.

## Student Contributions
We worked together in developing our research question. We both contributed to debugging, creating the function flowchart, and the final presentation. 
Anna: Anna wrote many functions and the analysis script. 
Hannah: Hannah contributed to the max_min_delay_stops function and wrote the tests. 
