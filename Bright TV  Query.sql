-- Databricks notebook source
---Telling databricks to use the workspace catalog and the default schema
USE workspace.default;

---Running both tables
SELECT *
FROM workspace.default.user_profiles;

SELECT * 
FROM workspace.default.viewership;

---Viewing the user profile table before doing the analysis on it
SELECT *
FROM workspace.default.user_profiles
LIMIT 10;

--Checking for duplicates
SELECT UserID,
   COUNT(*) AS duplicate_count
FROM workspace.default.user_profiles
GROUP BY UserID
HAVING COUNT(*) > 1;

--checking the size of the data
SELECT COUNT(*) AS number_of_rows,
       COUNT(DISTINCT UserID) AS number_subs
FROM workspace.default.user_profiles;

--checking for rows where UserID is NULL
SELECT COUNT(*) AS number_of_nulls
FROM workspace.default.user_profiles
WHERE UserID IS NULL;

--gender checks
SELECT DISTINCT(Gender)
FROM workspace.default.user_profiles;

SELECT COUNT(*)
FROM workspace.default.user_profiles
WHERE Gender='';

SELECT COUNT(DISTINCT UserID) AS number_of_subs,
 CASE 
     WHEN Gender='' THEN 'None'
 ELSE Gender
 END AS Gender
FROM workspace.default.user_profiles
GROUP BY CASE 
     WHEN Gender='' THEN 'None'
 ELSE Gender
 END;

--Race checks
SELECT COUNT(*)
FROM workspace.default.user_profiles
WHERE Race='';

SELECT DISTINCT(Race)
FROM workspace.default.user_profiles;

SELECT COUNT(*)
FROM workspace.default.user_profiles
WHERE Gender='';

SELECT COUNT(DISTINCT UserID) AS number_of_subs,
 CASE 
     WHEN Race='' THEN 'None'
     WHEN Race='other' THEN 'None'
 ELSE Race
 END AS Race
FROM workspace.default.user_profiles
GROUP BY CASE 
     WHEN Race='' THEN 'None'
     WHEN Race='other' THEN 'None'
 ELSE Race
 END;

--Province checks
SELECT DISTINCT(Province)
FROM workspace.default.user_profiles;

SELECT 
  CASE
      WHEN Province='' THEN 'Ucatagorized'
      WHEN Province='None' THEN 'Ucatagorized'
  ELSE Province
  END AS Region
FROM workspace.default.user_profiles;

--Age check
SELECT MIN(Age) AS min_age,
       MAX(Age) AS max_age
FROM workspace.default.user_profiles;

SELECT COUNT(*) AS count
FROM workspace.default.user_profiles
WHERE Age IS NULL;


WITH user_profiles AS ( 
    SELECT UserID,
          CASE
      WHEN Province='' THEN 'Ucatagorized'
      WHEN Province='None' THEN 'Ucatagorized'
  ELSE Province
  END AS Region,

  age,
  CASE 
     WHEN age=0 THEN 'Infants'
     WHEN age BETWEEN 1 AND 12 THEN 'Kids'
     WHEN age BETWEEN 13 AND 19 THEN 'Teenagers'
     WHEN age BETWEEN 20 AND 35 THEN 'Youth'
     WHEN age BETWEEN 36 AND 50 THEN 'Adults'
     WHEN age BETWEEN 51 AND 65 THEN 'Elders'
     WHEN age > 55 THEN 'Pensioner'
     ELSE 'Unknown'
  END AS age_group,
  
  CASE 
      WHEN (email IS NOT NULL) OR (email='') OR (email=' ') THEN 1
    ELSE 0
    END AS email_flag,
    
  CASE    
      WHEN (`Social Media Handle` IS NOT NULL AND `Social Media Handle` != '' AND `Social Media Handle` != 'None') THEN 1
      ELSE 0
    END AS social_media_flag,
    
  CASE 
      WHEN Gender='' THEN 'None'
 ELSE Gender
 END AS Gender,
  
  CASE 
     WHEN Race='' THEN 'None'
     WHEN Race='other' THEN 'None'
    ELSE Race
  END AS Race
  FROM workspace.default.user_profiles
),

viewership AS (
SELECT 
   COALESCE(UserID0, userid4) AS Userid,
   TO_CHAR(RecordDate2, 'yyyyMM') AS month_id,
   TO_DATE(RecordDate2) AS watch_date,
   --TIME(RecordDate2) AS watch_time,
   TO_CHAR(RecordDate2,'DD') AS day_of_week,
   DAYNAME(RecordDate2) AS day_name,

   CASE 
     WHEN day_name IN ('Saturday','Sunday') THEN 'Weekend'
     ELSE 'Weekday'
   END AS day_classification,

   CASE 
     WHEN Channel2 IN ('SawSee') THEN 'SawSee'
     WHEN Channel2 IN ('SuperSport Live Events','Live on SuperSport','DStv Events 1') THEN 'Live Events'
     ELSE Channel2 
     END AS TV_channel,

date_format(RecordDate2,'HH:mm:ss') AS watch_time,
    CASE
       WHEN watch_time BETWEEN '00:00:00' AND '05:00:00' THEN '01.Midnight'
       WHEN watch_time BETWEEN '06:00:00' AND '11:59:59' THEN '02.Morning'
       WHEN watch_time BETWEEN '12:00:00' AND '16:59:59' THEN '03.Afternoon'
       WHEN watch_time BETWEEN '17:00:00' AND '23:59:59' THEN '04.Evening'
   END AS time_of_day,

 DATE_FORMAT(`Duration 2`, 'HH:mm:ss') AS watch_duration,
   CASE
       WHEN watch_duration BETWEEN '00:05:00' AND '00:30:00' THEN '01.Low Usage:<30 min'
       WHEN watch_duration BETWEEN '00:30:01' AND '00:59:59' THEN '02.Medium Usage:<60 min'
       WHEN watch_duration > '00:59:59' THEN '03.High Usage:>60 min'
       ELSE '04.No Usage'
   END AS screen_time_bucket,

HOUR(RecordDate2) AS hour_of_day

FROM workspace.default.viewership
)
SELECT COALESCE(A.Userid,B.UserID) AS Userid,
     month_id,
     watch_date,
     watch_time,
     day_of_week,
     day_name,
     day_classification,
     TV_channel,
     watch_duration,
     time_of_day,
     screen_time_bucket,
     hour_of_day,
     age_group,
     Gender,
     Race,
     email_flag,
     social_media_flag,
     Region
FROM viewership AS A
LEFT JOIN user_profiles AS B
ON A.Userid=B.Userid; 