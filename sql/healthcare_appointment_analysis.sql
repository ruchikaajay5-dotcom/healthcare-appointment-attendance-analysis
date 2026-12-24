-- Raw data inspection
-- Not modifying any data yet

CREATE TABLE appointments_raw (
    patient_id TEXT,
    appointment_id TEXT,
    gender TEXT,
    scheduled_day TEXT,
    appointment_day TEXT,
    age TEXT,
    neighbourhood TEXT,
    scholarship TEXT,
    hypertension TEXT,
    diabetes TEXT,
    alcoholism TEXT,
    handicap TEXT,
    sms_received TEXT,
    no_show TEXT
);

-- Viewing the first 10 entries of the table

SELECT *
FROM appointments_raw
LIMIT 10;

-- Obtaining information about the data type of columns

SELECT *
FROM information_schema.columns
WHERE table_name = 'appointments_raw'
ORDER BY ordinal_position;

-- Checking the unique values 

SELECT DISTINCT gender   
FROM appointments_raw;

SELECT DISTINCT no_show
FROM appointments_raw;

SELECT DISTINCT age::integer   -- unusual age values were detected here
FROM appointments_raw
ORDER BY age;

SELECT DISTINCT scholarship 
FROM appointments_raw;

SELECT DISTINCT hypertension 
FROM appointments_raw;

SELECT DISTINCT diabetes 
FROM appointments_raw;

SELECT DISTINCT alcoholism 
FROM appointments_raw;

SELECT DISTINCT handicap    -- contains the values 0(no disability), 1-4(varying disability)
FROM appointments_raw;

SELECT DISTINCT sms_received 
FROM appointments_raw;

-- Data quality checks

SELECT COUNT (*)
FROM appointments_raw
WHERE patient_ID IS NULL
  OR TRIM(patient_ID) = '';

SELECT COUNT (*)
FROM appointments_raw
WHERE appointment_id IS NULL
  OR TRIM(appointment_id) = '';

SELECT COUNT (*)
FROM appointments_raw
WHERE gender IS NULL
  OR TRIM(gender) = '';

SELECT COUNT (*)
FROM appointments_raw
WHERE scheduled_day IS NULL
  OR TRIM(scheduled_day) = '';

SELECT COUNT (*)
FROM appointments_raw
WHERE appointment_day IS NULL
  OR TRIM(appointment_day) = '';

SELECT COUNT (*)
FROM appointments_raw
WHERE age IS NULL
 OR TRIM(age) = '';

SELECT COUNT (*)
FROM appointments_raw
WHERE neighbourhood IS NULL
 OR TRIM(neighbourhood) = '';

SELECT COUNT (*)
FROM appointments_raw
WHERE hypertension IS NULL
 OR TRIM(hypertension) = '';

SELECT COUNT (*)
FROM appointments_raw
WHERE scholarship IS NULL
 OR TRIM(scholarship) = '';

SELECT COUNT(*)
FROM appointments_raw
WHERE diabetes IS NULL
   OR TRIM(diabetes) = '';

SELECT COUNT(*)
FROM appointments_raw
WHERE alcoholism IS NULL
   OR TRIM(alcoholism) = '';

SELECT COUNT(*)
FROM appointments_raw
WHERE handicap IS NULL
   OR TRIM(handicap) = '';

SELECT COUNT(*)
FROM appointments_raw
WHERE sms_received IS NULL
   OR TRIM(sms_received) = '';

SELECT COUNT (*)
FROM appointments_raw
WHERE no_show IS NULL
 OR TRIM(no_show) = '';

-- investigating unusual age values

SELECT MIN(age::integer) AS min_age, 
	MAX(age::integer) AS max_age,
	ROUND(AVG(age::integer), 2) AS avg_age
FROM appointments_raw;

SELECT age, COUNT(*)
FROM appointments_raw
WHERE age::integer <= 0   -- inspecting for age less than or equal to 0
GROUP BY age
ORDER BY age;

SELECT age, COUNT(*) 
FROM appointments_raw
WHERE age::integer > 100   -- inspecting for age more than 100
GROUP BY age
ORDER BY age;

-- investigating duplicate appointment_ids

SELECT appointment_id, COUNT(*) 
FROM appointments_raw
GROUP BY appointment_id
HAVING COUNT(*) > 1;

-- investigating the dates (whether they are in ISO format or not)
SELECT scheduled_day, appointment_day
FROM appointments_raw
LIMIT 10;

-- Inspecting the max and min scheduled dates and appointment dates

SELECT MIN(scheduled_day::date) AS earliest_scheduled, 
	MAX(scheduled_day::date) AS latest_scheduled
FROM appointments_raw;

SELECT MIN(appointment_day::date) AS earliest_appointment, 
	MAX(appointment_day::date) AS latest_appointment
FROM appointments_raw;

--  summary of wait days: shortest, longest, and average

SELECT MIN(appointment_day::date - scheduled_day::date) AS min_wait_days,
    MAX(appointment_day::date - scheduled_day::date) AS max_wait_days,
    ROUND(AVG(appointment_day::date - scheduled_day::date), 2) AS avg_wait_days
FROM appointments_raw;

-- count of negative wait-time rows, followed by those patient recordson of those patients

SELECT COUNT(*) AS negative_waiting_periods  -- there are 5 patients who's scheduled date is ahead of appointment taken
FROM appointments_raw
WHERE scheduled_day::date > appointment_day::date;

SELECT
    patient_id,                              -- details of those patients who's scheduled date is ahead of appointment date
    appointment_id,
    scheduled_day,
    appointment_day,
    age,
    no_show
FROM appointments_raw
WHERE scheduled_day::date > appointment_day::date;

/* this is the end of data exploration */




-- Creating a cleaned table

CREATE TABLE appointments_clean (
	patient_id TEXT,
	appointment_id TEXT,
	gender TEXT,
	scheduled_day TIMESTAMPTZ,
	appointment_day TIMESTAMPTZ,
	age INTEGER,
	neighbourhood TEXT,
	scholarship BOOLEAN,
	hypertension BOOLEAN,
	diabetes BOOLEAN,
	alcoholism BOOLEAN,
	handicap INTEGER,
	sms_received BOOLEAN,
	no_show BOOLEAN
);

-- Inserting cleaned data from raw table to clean table with changed data types and values

INSERT INTO appointments_clean (
    patient_id,
    appointment_id,
    gender,
    scheduled_day,
    appointment_day,
    age,
    neighbourhood,
    scholarship,
    hypertension,
    diabetes,
    alcoholism,
    handicap,
    sms_received,
    no_show
)

SELECT patient_id,
    appointment_id,
    gender,
    scheduled_day::TIMESTAMPTZ,
    appointment_day::TIMESTAMPTZ,

	CASE WHEN age::INTEGER < 0 THEN NULL  
		 WHEN age::INTEGER = 115 THEN NULL     -- Age values of 115 is treated as invalid
		ELSE age::INTEGER 
    END,

	neighbourhood,
    scholarship::INTEGER::BOOLEAN,
    hypertension::INTEGER::BOOLEAN,
    diabetes::INTEGER::BOOLEAN,
    alcoholism::INTEGER::BOOLEAN,
    handicap::INTEGER,
    sms_received::INTEGER::BOOLEAN,

   CASE WHEN no_show = 'Yes' THEN TRUE
        WHEN no_show = 'No' THEN FALSE
       ELSE NULL
   END

FROM appointments_raw;

-- Inspect the new cleaned table and verify if the total records are same in raw and cleaned data (110527)

SELECT*
FROM appointments_clean
LIMIT 10;

SELECT COUNT(*)
FROM appointments_clean;

-- Final validation checks to ensure the data is cleaned 

   -- Check total records and unique appointments

SELECT COUNT(*) AS total_records,
COUNT(DISTINCT appointment_id) AS unique_records
FROM appointments_clean;

   -- Check cleaned age values

SELECT MIN(age) AS min_age,
       MAX(age) AS max_age,
	   ROUND(AVG(age),2) AS avg_age
FROM appointments_clean

   -- Check the Boolean columns

SELECT
    COUNT(*) FILTER (WHERE scholarship IS NULL) AS scholarship_nulls,
    COUNT(*) FILTER (WHERE hypertension IS NULL) AS hypertension_nulls,
    COUNT(*) FILTER (WHERE diabetes IS NULL) AS diabetes_nulls,
    COUNT(*) FILTER (WHERE alcoholism IS NULL) AS alcoholism_nulls,
    COUNT(*) FILTER (WHERE sms_received IS NULL) AS sms_nulls,
    COUNT(*) FILTER (WHERE no_show IS NULL) AS no_show_nulls
FROM appointments_clean;

/* this is the end of Data cleaning */



 
-- Exploratory Data Analysis

    -- Objective 1: Overall Appointment Analsyis

-- Total Number of appointments
SELECT COUNT (*) AS total_appointments
FROM appointments_clean;

-- Total number of attended appointments

SELECT COUNT(*) AS attended_appointments
FROM appointments_clean
WHERE no_show = FALSE;

-- Overall attendance rate

SELECT 
ROUND(COUNT(*) FILTER(WHERE no_show = FALSE) * 100.0 / COUNT(*), 2) AS attendance_rate
FROM appointments_clean;

-- Total number of missed appointments

SELECT COUNT(*) AS missed_appointments
FROM appointments_clean
WHERE no_show = TRUE;

-- Overall no-show rate

SELECT 
ROUND(COUNT(*) FILTER (WHERE no_show = TRUE) * 100.0 / COUNT(*), 2) AS no_show_rate
FROM appointments_clean;

   -- Objective 2: Age based Analsyis

-- Creating various age groups 

SELECT age
FROM appointments_clean
GROUP BY age
ORDER BY age DESC;

SELECT age,
	CASE 
	   WHEN age IS NULL THEN 'Unknown'
       WHEN age = 0 THEN 'Infants'
	   WHEN age >= 1 AND age < 3 THEN 'Toddlers'
	   WHEN age >= 3 AND age < 6 THEN 'Early Childhood'
	   WHEN age >= 6 AND age <12 THEN 'Middle Childhood'
	   WHEN age >= 12 AND age < 18 THEN 'Teens'
	   WHEN age >= 18 AND age < 35 THEN 'Young Adults'
	   WHEN age >= 35 AND age < 60 THEN 'Adults'
	   ELSE 'senior citizens'
	END AS age_group
FROM appointments_clean;

-- How many appointments belong to the age group

SELECT COUNT(*),
	CASE 
	   WHEN age IS NULL THEN 'Unknown'
       WHEN age = 0 THEN 'Infants'
	   WHEN age >= 1 AND age < 3 THEN 'Toddlers'
	   WHEN age >= 3 AND age < 6 THEN 'Early Childhood'
	   WHEN age >= 6 AND age <12 THEN 'Middle Childhood'
	   WHEN age >= 12 AND age < 18 THEN 'Teens'
	   WHEN age >= 18 AND age < 35 THEN 'Young Adults'
	   WHEN age >= 35 AND age < 60 THEN 'Adults'
	   ELSE 'senior citizens'
	END AS age_group
FROM appointments_clean
GROUP BY age_group;

-- no-show rate by age group

WITH age_categories AS 
	(
	SELECT 
		CASE 
	   WHEN age IS NULL THEN 'Unknown'
       WHEN age = 0 THEN 'Infants'
	   WHEN age >= 1 AND age < 3 THEN 'Toddlers'
	   WHEN age >= 3 AND age < 6 THEN 'Early Childhood'
	   WHEN age >= 6 AND age <12 THEN 'Middle Childhood'
	   WHEN age >= 12 AND age < 18 THEN 'Teens'
	   WHEN age >= 18 AND age < 35 THEN 'Young Adults'
	   WHEN age >= 35 AND age < 60 THEN 'Adults'
	   ELSE 'senior citizens'
	END AS age_group, no_show
FROM appointments_clean
)
 
SELECT age_group, COUNT(*) AS total_appointments,
                  COUNT(*) FILTER(WHERE no_show = TRUE) AS missed_appointments,
				 ROUND(COUNT(*) FILTER(WHERE no_show = TRUE) * 100.0 / COUNT(*), 2) AS no_show_rate
FROM age_categories
GROUP BY age_group
ORDER BY no_show_rate DESC;

     -- Objective 3: Weekday appointment Analsyis

-- Total number of appointments scheduled on each weekday.

SELECT 
    EXTRACT(DOW FROM appointment_day AT TIME ZONE 'UTC') AS day_of_the_week,
    TO_CHAR(appointment_day AT TIME ZONE 'UTC', 'FMDay') AS name_of_the_day,
	COUNT(*) AS total_appointments
FROM appointments_clean
GROUP BY day_of_the_week, name_of_the_day 
ORDER BY day_of_the_week;

-- No-show rate by appointment day

WITH weekday AS (
  SELECT 
     EXTRACT(DOW FROM appointment_day AT TIME ZONE 'UTC') AS day_of_the_week,
     TO_CHAR(appointment_day AT TIME ZONE 'UTC', 'FMDay') AS name_of_the_day,
     no_show
  FROM appointments_clean
) 

SELECT  
	day_of_the_week,
	name_of_the_day, 
	COUNT(*) AS total_appointments,
	ROUND(COUNT(*) FILTER (WHERE no_show = TRUE) * 100.0 / COUNT(*), 2) AS no_show_rate
FROM weekday
GROUP BY day_of_the_week, name_of_the_day
ORDER BY no_show_rate DESC;

     -- Objective 4: Neighbourhood based Analsyis

-- Finding how many unique neighbourhoods are there

SELECT COUNT (DISTINCT neighbourhood)
FROM appointments_clean;

-- Total appointments by neighbourhood

SELECT neighbourhood, COUNT (appointment_id) AS total_appointments
FROM appointments_clean
GROUP BY neighbourhood
ORDER BY total_appointments DESC;

-- No show rate by neighbourhood

WITH neighbourhood_appt AS (
	SELECT neighbourhood, no_show
	FROM appointments_clean
)

SELECT neighbourhood, COUNT(*) AS total_appointments, 
	   ROUND(COUNT(*) FILTER (WHERE no_show = TRUE) * 100.0 / COUNT(*), 2) AS no_show_rate
FROM neighbourhood_appt
GROUP BY neighbourhood
ORDER BY no_show_rate DESC;

-- Top 10 neighbourhoods by no-show rate with atleast 100 appointments.

WITH neighbourhood_appt AS (
	SELECT neighbourhood, no_show
	FROM appointments_clean
)

SELECT neighbourhood, COUNT(*) AS total_appointments, 
	   ROUND(COUNT(*) FILTER (WHERE no_show = TRUE) * 100.0 / COUNT(*),2) AS no_show_rate
FROM neighbourhood_appt
GROUP BY neighbourhood
HAVING COUNT(*) >= 100
ORDER BY no_show_rate DESC
LIMIT 10;

-- No-show rate of locations with fewer than 100 appointments.

WITH neighbourhood_appt AS (
	SELECT neighbourhood, no_show
	FROM appointments_clean
)

SELECT neighbourhood, COUNT(*) AS total_appointments, 
	   ROUND(COUNT(*) FILTER (WHERE no_show = TRUE) * 100.0 / COUNT(*), 2) AS no_show_rate
FROM neighbourhood_appt
GROUP BY neighbourhood
HAVING COUNT(*) < 100
ORDER BY no_show_rate ASC;

     -- Objective 5: SMS recieved based Analsyis

-- Total counts of sms received in each group: received and not received with respect to show/not show

SELECT sms_received, no_show, COUNT(sms_received) AS appointments
FROM appointments_clean
GROUP BY sms_received, no_show;

-- No show rate based on whether sms was sent or not

WITH sms_received_appts AS (
	SELECT sms_received, no_show
	FROM appointments_clean
)

SELECT sms_received, COUNT(*) AS total_appointments,
	  COUNT(*) FILTER (WHERE no_show = TRUE) AS missed_appointments,
      ROUND(COUNT(*) FILTER (WHERE no_show = TRUE) * 100.0 / COUNT(*), 2) AS no_show_rate
FROM sms_received_appts
GROUP BY sms_received;

    -- Object 6: Patient characteristics

-- Scholarship status

SELECT scholarship, no_show, COUNT(scholarship) AS appointments
FROM appointments_clean
GROUP BY scholarship, no_show;

-- No show rate based on scholarship status

WITH scholarship_appts AS (
	SELECT scholarship, no_show
FROM appointments_clean
)

SELECT scholarship, 
	COUNT(*) AS total_appointments,
	COUNT(*) FILTER(WHERE no_show = TRUE) AS missed_appointments,
	ROUND(COUNT(*) FILTER(WHERE no_show = TRUE) * 100.0 / COUNT(*), 2) AS no_show_rate
FROM scholarship_appts
GROUP BY scholarship;

-- Hypertension status

SELECT hypertension, no_show, COUNT(hypertension) AS appointments
FROM appointments_clean
GROUP BY hypertension, no_show;

-- No show rate based on hypertension status

WITH hypertension_appts AS (
	SELECT hypertension, no_show
FROM appointments_clean
)

SELECT hypertension, 
	COUNT(*) AS total_appointments,
	COUNT(*) FILTER(WHERE no_show = TRUE) AS missed_appointments,
	ROUND(COUNT(*) FILTER(WHERE no_show = TRUE) * 100.0 / COUNT(*), 2) AS no_show_rate
FROM hypertension_appts
GROUP BY hypertension;

-- Diabetes status

SELECT diabetes, no_show, COUNT(diabetes) AS appointments
FROM appointments_clean
GROUP BY diabetes, no_show;

-- No show rate based on Diabetes status

WITH diabetes_appts AS (
	SELECT diabetes, no_show
FROM appointments_clean
)

SELECT diabetes, 
	COUNT(*) AS total_appointments,
	COUNT(*) FILTER(WHERE no_show = TRUE) AS missed_appointments,
	ROUND(COUNT(*) FILTER(WHERE no_show = TRUE) * 100.0 / COUNT(*), 2) AS no_show_rate
FROM diabetes_appts
GROUP BY diabetes;


-- Alcoholism status

SELECT alcoholism, no_show, COUNT(alcoholism) AS appointments
FROM appointments_clean
GROUP BY alcoholism, no_show;

-- No show rate based on Alcoholism status

WITH alcoholism_appts AS (
	SELECT alcoholism, no_show
FROM appointments_clean
)

SELECT alcoholism, 
	COUNT(*) AS total_appointments,
	COUNT(*) FILTER(WHERE no_show = TRUE) AS missed_appointments,
	ROUND(COUNT(*) FILTER(WHERE no_show = TRUE) * 100.0 / COUNT(*),2) AS no_show_rate
FROM alcoholism_appts
GROUP BY alcoholism;

-- Handicap status

SELECT handicap, COUNT(handicap) AS total_appointments
FROM appointments_clean
GROUP BY handicap;

-- -- No show rate based on handicapped status

WITH handicap_appts AS (
 	SELECT handicap, no_show
    FROM appointments_clean
)

SELECT handicap,
	   COUNT(*) AS total_appointments,
	   COUNT(*) FILTER(WHERE no_show = TRUE) AS missed_appointments,
	   ROUND(COUNT(*) FILTER(WHERE no_show = TRUE) * 100.0 / COUNT(*), 2) AS no_show_rate
FROM handicap_appts
GROUP BY handicap
ORDER BY no_show_rate DESC;


