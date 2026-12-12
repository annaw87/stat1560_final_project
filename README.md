# STAT 1560 Final Project - How Do Delays Carry Over Between and Within Trips?



#MUST INCLUDE: A README file containing the purpose of the project, information about the structure of your files, and a short demo of how to use the code. Include instructions for running your checks and a brief explanation of what they verify. For group projects, also describe how you developed the overall design together and each student's contributions. include library dependencies



## Research Question
How do delays carry over between consecutive Rhode Island Public Transportation Authority (RIPTA) bus trips within the same run? How much additional buffer time between trips, and at what points in a run, would be needed to absorb these delays and improve on-time performance? 
We want to understand whether delays accumulate within individual trips and carry over between consecutive trips within the same run, affecting the on-time arrival of subsequent trips. We also seek to evaluate how much of these delays are already absorbed by existing scheduled buffer times and identify specific points within a run where additional buffer time would be most helpful. 

## Data Set
Our team is using the Rhode Island Public Transportation Authority (RIPTA) simulated datasets for 2024, which contain information about on-time performance and ridership. Common variables between the datasets include date of service, route, trip, direction of travel, driver ID, and run ID. The ridership dataset contains information about time, day of the week, source number, stop number, type of customer, type of pass, and off peak time. The on-time performance dataset contains information about the stop (incompatible merge with ridership stop number), sequence of stops, scheduled arrival time, actual arrival time, delay in seconds, timepoint latitude, and timepoint longitude. We will mainly be using the on-time performance dataset since it provides the information needed to measure delays at stops (but could potentially utilize the ridership data to strengthen our analyses).

## Functions and Structure
Both the ridership and the on-time performance datasets contain information about the driver ID, run ID, route, trip, and direction of travel. One run can consist of multiple consecutive trips. We will use the date, driver ID, run ID, and route number to identify individual runs and connect the trips within these runs. We will organize the trips in chronological order to explore how delays carry over between consecutive trips. With this structure, we will be able to examine how delays accumulate throughout a run and determine specific points where more buffer time may be helpful. 

Variables of interest include Scheduled.Time, which represents RIPTA’s listed arrival time according to the timetable. The Actual.Arrival.Time variable represents the actual arrival time at a specific stop. Delay.Sec reflects the discrepancy between scheduled and actual arrival times in seconds. Delay.Sec can be positive, negative, or 0, with positive values corresponding to a later arrival time (behind schedule) and negative values corresponding to an earlier arrival time (ahead of schedule). A Delay.Sec of 0 means that the bus arrived exactly on schedule; there is no difference between the projected arrival and actual arrival time. 

Our secondary objective is to evaluate whether existing scheduled buffer times between consecutive trips are adequate to absorb delays and determine whether more buffer time should be incorporated into the RIPTA timetable. We will analyze how delays accumulate within individual trips, whether these delays are recovered during scheduled breaks between trips, and whether they carry over or increase during consecutive trips. We will compare the scheduled buffer time between consecutive trips with changes in delay, which will allow us to identify where additional time could have the largest impact on on-time performance. 

We define a delayed arrival according to RIPTA’s criteria: if the arrival is more than one minute early or more than five minutes late. We will examine the number of stops within each trip that  are delayed arrivals. If there are at least three affected stops, the trip may benefit from a timetable modification. 
