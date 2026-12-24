# Healthcare Appointment & Patient Attendance Analysis

## Project Overview

This project explores patient appointment attendance patterns using a healthcare appointment dataset from Brazil. The objective is to identify patterns associated with missed appointments (no-shows) and understand how appointment attendance varies across different patient and appointment characteristics.

The analysis was performed using PostgreSQL, with a focus on data cleaning, exploratory data analysis (EDA), and SQL querying.

## Dataset

- **Source:** [Medical Appointment No Shows – Kaggle](https://www.kaggle.com/datasets/joniarroba/noshowappointments)
- **Original dataset:** 110,527 appointment records
- **Location:** Brazil
- **Time period:** 2016
- **Data includes:** Patient demographics, appointment dates, neighbourhood, health indicators, social welfare programme participation, SMS reminders, and appointment attendance.

## Tools Used

- PostgreSQL
- pgAdmin 4
- SQL
- Data analysis
- Healthcare analytics

## Data Cleaning

The raw dataset was imported into PostgreSQL and stored in a separate table before cleaning.

Key cleaning and validation steps included:

- Checked column values, data types, and distinct records.
- Checked for missing and blank values.
- Checked for duplicate appointment IDs.
- Converted date columns to `TIMESTAMPTZ`.
- Converted binary indicator columns to `BOOLEAN`.
- Converted age and handicap columns to appropriate numeric types.
- Treated age values of `-1` and `115` as invalid and replaced them with `NULL`.
- Retained age values of `0`.
- Identified five records where the scheduled date was later than the appointment date. These records were retained in the cleaned dataset.

**Validation results:**
- 110,527 records retained.
- No missing or blank values in the raw dataset.
- No duplicate appointment IDs.
- Six NULL values in the cleaned age column following the age-cleaning decisions.

## Exploratory Data Analysis

The following areas were investigated using SQL:

1. **Overall Appointment Analysis:** Total appointments, attended appointments, missed appointments, and overall no-show rate.
2. **Age-Based Analysis:** Appointment attendance patterns across different age groups.
3. **Weekday Analysis:** Appointment volumes and no-show rates across weekdays.
4. **Neighbourhood Analysis:** Appointment distribution and no-show rates across neighbourhoods.
5. **SMS Reminder Analysis:** Comparison of no-show rates between appointments with and without SMS reminders.
6. **Patient Characteristics:** Attendance patterns by Bolsa Família programme participation, hypertension, diabetes, alcoholism, and recorded handicap categories.

## Key Findings

- **Overall no-show rate:** 20.19% of appointments were missed.
- **Age groups:** Teenagers had the highest no-show rate among the age groups with meaningful record volumes (approximately 26%), while senior citizens had the lowest (approximately 15%).
- **Weekdays:** Friday had the highest no-show rate among the weekdays with substantial appointment volumes (approximately 21%).
- **Neighbourhoods:** Santos Dumont had a no-show rate of approximately 28% among neighbourhoods with at least 100 appointments.
- **SMS reminders:** Appointments with an SMS reminder had a higher observed no-show rate (27.57%) than appointments without one (16.70%).
- **Scholarship:** The observed no-show rate was 23.74% among patients with scholarships and 19.81% among patients without scholarships.

## Power BI Dashboard

The interactive Power BI dashboard presents appointment trends, attendance patterns, and factors associated with missed appointments.

### Page 1: Healthcare Appointment Overview

![Healthcare Appointment Overview](images/appointment_overview.png)

### Page 2: Understanding Appointment No-Shows

![Understanding Appointment No-Shows](images/no_show_analysis.png)
