SELECT COUNT(*)
FROM `case-2-bellabeat-512321.Raw_data.daily_activity`


Hourly_calories =	22099
Hourly_steps	= 22099
Minutes_mets	= 1325580 
Ourly_intensities = 22099
Sleep_day = 188521
daily_activity = 940
Hourly_calories = NO
daily_activity = NO	
Hourly_steps	= NO
Minutes_mets	= NO
Hourly_intensities = No
Sleep_day = 3
SELECT Id, ActivityDate, COUNT(*) as count
FROM `case-2-bellabeat-512321.Raw_data.daily_activity`
GROUP BY Id, ActivityDate
HAVING count > 1;

	Los registros pertenecen a datos duplicados, se procedió a eliminarlos y crear una nueva tabla llamada ‘Sleep_Day_2’ a la cual se le hace la comprobación dando un resultado de No Duplicados. 

CONVIERTO FORMATOS A DATE DESDE STRINGS CON FECHA HORA en una nueva tabla

CREATE OR REPLACE TABLE `case-2-bellabeat-512321.Raw_data.Sleep_Day_3` AS
SELECT
  Id,
  -- Convertimos el texto '4/15/2016 12:00:00 AM' a un tipo DATE real:
  SAFE.PARSE_DATE('%m/%d/%Y', SPLIT(SleepDay, ' ')[SAFE_OFFSET(0)]) AS SleepDay,
  TotalSleepRecords,
  TotalMinutesAsleep,
  TotalTimeInBed,
  -- (agrego aquí el resto de las columnas de la tabla original)
FROM `case-2-bellabeat-512321.Raw_data.Sleep_Day_2`;


CREATE OR REPLACE TABLE `case-2-bellabeat-512321.Raw_data.Hourly_Steps_3` AS
SELECT
  Id,
  -- Conservamos la columna original por seguridad
  ActivityHour AS activity_hour_original,
 
  -- 1. Extraer la fecha pura (ej: 2016-04-12) convirtiéndola a tipo DATE
  SAFE.PARSE_DATE('%m/%d/%Y', REGEXP_EXTRACT(ActivityHour, r'^([0-9/]+)')) AS activity_date,
 
  -- 2. Extraer la hora limpia como texto o conservarla completa para no perder detalle
  REGEXP_EXTRACT(ActivityHour, r'\d{1,2}:\d{2}:\d{2}\s*[APMapm]{2}') AS activity_time_str,
 
  StepTotal
FROM `case-2-bellabeat-512321.Raw_data.hourly_Steps`;


#Ahora crearé una columna asociado al día en la nueva  tabla daily_activity_2
CREATE OR REPLACE TABLE `case-2-bellabeat-512321.Raw_data.daily_activity_2` AS
SELECT
  Id,
  ActivityDate,
 
  -- Extraemos el día de la semana (devuelve un número del 1 al 7)
  EXTRACT(DAYOFWEEK FROM ActivityDate) AS day_of_week,
 
  -- Así también voy a crear una columna con el nombre del día en texto
  FORMAT_DATE('%A', ActivityDate) AS day_of_week_name,
  Calories,
  TotalSteps,
  TotalDistance,
FROM `case-2-bellabeat-512321.Raw_data.daily_activity`;


#Ahora realizaremos los mismo con la tabla Sleep_day_3(contiene formato DATE)
CREATE OR REPLACE TABLE `case-2-bellabeat-512321.Raw_data.Sleep_Day_3` AS
SELECT
  Id,
  SleepDay,
 
  -- Extraemos el día de la semana (devuelve un número del 1 al 7)
  EXTRACT(DAYOFWEEK FROM SleepDay) AS nigth_of_sleep,
    -- Así también voy a crear una columna con el nombre del día en texto
  FORMAT_DATE('%A', SleepDay) AS nigth_of_week_name,
 TotalSleepRecords,
  TotalMinutesAsleep,
  TotalTimeInBed,
FROM `case-2-bellabeat-512321.Raw_data.Sleep_Day_3`;


--Realizamos una fusión entre tablas
CREATE OR REPLACE TABLE `case-2-bellabeat-512321.Raw_data.daily_activity_and_sleep` AS
SELECT
  -- Traemos todas las columnas de tu tabla de actividad ya limpia y con el día de la semana
  a.*,
 
  -- Añadimos las columnas de la tabla de sueño limpia
  s.TotalMinutesAsleep AS total_minutes_sleep,
  s.TotalTimeInBed AS total_time_in_bed


FROM `case-2-bellabeat-512321.Raw_data.daily_activity_2` AS a
LEFT JOIN `case-2-bellabeat-512321.Raw_data.Sleep_Day_3` AS s
  ON a.Id = s.Id AND a.ActivityDate = s.SleepDay;




  --Ahora con el fin de usar el conteo de calorías por hora voy a separar fecha y hora en otra celda de la tabla Hourly_Calories
CREATE OR REPLACE TABLE `case-2-bellabeat-512321.Raw_data.Hourly_Calories_2` AS
SELECT
  Id,
  Calories,
  ActivityHour,
 
  -- 2. Extraemos la fecha pura y la convertimos correctamente a tipo DATE
  SAFE.PARSE_DATE('%m/%d/%Y', REGEXP_EXTRACT(ActivityHour, r'^([0-9/]+)')) AS date,
 
  -- 3. Extraemos la hora exactamente como texto (ej: "12:00:00 AM" o "1:00:00 PM") sin alteraciones
  REGEXP_EXTRACT(ActivityHour, r'\d{1,2}:\d{2}:\d{2}\s*[APMapm]{2}') AS time,
 
FROM `case-2-bellabeat-512321.Raw_data.Hourly_Calories`;


 --Ahora con el fin de usar el conteo de calorías por hora voy a separar fecha y hora en otra celda de la tabla Hourly_Intensities
CREATE OR REPLACE TABLE `case-2-bellabeat-512321.Raw_data.Hourly_Intensities_2` AS
SELECT
  Id,
  ActivityHour,
    -- 2. Extraemos la fecha pura y la convertimos correctamente a tipo DATE
  SAFE.PARSE_DATE('%m/%d/%Y', REGEXP_EXTRACT(ActivityHour, r'^([0-9/]+)')) AS date,
 
  -- 3. Extraemos la hora exactamente como texto (ej: "12:00:00 AM" o "1:00:00 PM") sin alteraciones
  REGEXP_EXTRACT(ActivityHour, r'\d{1,2}:\d{2}:\d{2}\s*[APMapm]{2}') AS time,
    TotalIntensity,
  AverageIntensity,
FROM `case-2-bellabeat-512321.Raw_data.Hourly_Intensities`;


 --Ahora con el fin de usar el conteo de calorías por hora voy a separar fecha y hora en otra celda de la tabla Hourly_Steps
CREATE OR REPLACE TABLE `case-2-bellabeat-512321.Raw_data.Hourly_Steps_2` AS
SELECT
  Id,
  ActivityHour,
   
  -- 2. Extraemos la fecha pura y la convertimos correctamente a tipo DATE
  SAFE.PARSE_DATE('%m/%d/%Y', REGEXP_EXTRACT(ActivityHour, r'^([0-9/]+)')) AS date,
 
  -- 3. Extraemos la hora exactamente como texto (ej: "12:00:00 AM" o "1:00:00 PM") sin alteraciones
  REGEXP_EXTRACT(ActivityHour, r'\d{1,2}:\d{2}:\d{2}\s*[APMapm]{2}') AS time,
  StepTotal,
 
FROM `case-2-bellabeat-512321.Raw_data.hourly_Steps`;


 --Ahora con el fin de usar el conteo de calorías por hora voy a separar fecha y hora en otra celda de la tabla Hourly_Steps
CREATE OR REPLACE TABLE `case-2-bellabeat-512321.Raw_data.MinuteMets_2` AS
SELECT
  Id,
  ActivityMinute,
     -- 2. Extraemos la fecha pura y la convertimos correctamente a tipo DATE
  SAFE.PARSE_DATE('%m/%d/%Y', REGEXP_EXTRACT(ActivityMinute, r'^([0-9/]+)')) AS date,
 
  -- 3. Extraemos la hora exactamente como texto (ej: "12:00:00 AM" o "1:00:00 PM") sin alteraciones
  REGEXP_EXTRACT(ActivityMinute, r'\d{1,2}:\d{2}:\d{2}\s*[APMapm]{2}') AS time,
  METS,
 
  FROM `case-2-bellabeat-512321.Raw_data.MinuteMets`;




#BIen, ahora vamos a consolidar esos datos para tener una tabla unificada
CREATE OR REPLACE TABLE `case-2-bellabeat-512321.Raw_data.hourly_data_unificado` AS
SELECT
  temp1.Id AS Id,
  temp1.date AS Date,
  temp1.time As Time,
  temp1.Calories AS Calories,
  temp2.TotalIntensity AS Total_Intensity,
  temp2.AverageIntensity AS Average_Intensity,
  temp3.StepTotal AS Step_Total
FROM `case-2-bellabeat-512321.Raw_data.Hourly_Calories_2` AS temp1
INNER JOIN `case-2-bellabeat-512321.Raw_data.Hourly_Intensities_2` AS temp2
  ON temp1.Id = temp2.Id
  AND temp1.date = temp2.date
  AND temp1.time = temp2.time
INNER JOIN `case-2-bellabeat-512321.Raw_data.Hourly_Steps_2` AS temp3
  ON temp1.Id = temp3.Id
  AND temp1.date = temp3.date
  AND temp1.time = temp3.time;




#Ahora revisamos si existen duplicados en la tabla obtenida
  -- 1. Ver el detalle de los registros duplicados (si los hay) 
SELECT Id, Time, Calories, Total_Intensity, Average_Intensity, Step_Total, COUNT(*) as duplicates
FROM `case-2-bellabeat-512321.Raw_data.hourly_data_unificado`
GROUP BY Id, Time, Calories, Total_Intensity, Average_Intensity, Step_Total
HAVING COUNT(*) > 1; – Resultado: 1472


-- 2. Ver el total numérico de duplicados encontrados
SELECT SUM(duplicates) as total_duplicates
FROM (
  SELECT Id, Time, Calories, Total_Intensity, Average_Intensity, Step_Total, COUNT(*) as duplicates
  FROM `case-2-bellabeat-512321.Raw_data.hourly_data_unificado`
  GROUP BY Id, Time, Calories, Total_Intensity, Average_Intensity, Step_Total
  HAVING COUNT(*) > 1
) AS temp;  – Resultado: 10461 como el total de duplicados


#Para solucionar esto, escribo este código
CREATE OR REPLACE TABLE `case-2-bellabeat-512321.Raw_data.hourly_data_unificado_limpia` AS
WITH datos_numerados AS (
  SELECT
    *,
    ROW_NUMBER() OVER (
      -- Particionamos solo por las columnas clave que identifican el registro único por hora
      PARTITION BY Id, Time, Calories, Total_Intensity, Step_Total
      ORDER BY Id
    ) AS fila_num
  FROM `case-2-bellabeat-512321.Raw_data.hourly_data_unificado`
)
SELECT * EXCEPT(fila_num)
FROM datos_numerados
WHERE fila_num = 1;


#Intento nuevamente con el fin de verificar si existen duplicados o no
  -- 1. Ver el detalle de los registros duplicados (si los hay)
SELECT Id, Time, Calories, Total_Intensity, Average_Intensity, Step_Total, COUNT(*) as duplicates
FROM `case-2-bellabeat-512321.Raw_data.hourly_data_unificado_limpia`
GROUP BY Id, Time, Calories, Total_Intensity, Average_Intensity, Step_Total
HAVING COUNT(*) > 1;


-- 2. Ver el total numérico de duplicados encontrados
SELECT SUM(duplicates) as total_duplicates
FROM (
  SELECT Id, Time, Calories, Total_Intensity, Average_Intensity, Step_Total, COUNT(*) as duplicates
  FROM `case-2-bellabeat-512321.Raw_data.hourly_data_unificado_limpia`
  GROUP BY Id, Time, Calories, Total_Intensity, Average_Intensity, Step_Total
  HAVING COUNT(*) > 1
) AS temp;
Con la verificación efectuada sabemos que no hay datos duplicados en la tabla “hourly_data_unificado_limpia”, esto finaliza el proceso de limpieza de datos.
