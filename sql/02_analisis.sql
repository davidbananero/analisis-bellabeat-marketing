Hallazgo 1: Patrón Semanal de Actividad Física (Índice de Tudor-Locke et al.)

SELECT
  FORMAT_DATE('%A', ActivityDate) AS dia_semana,
  EXTRACT(DAYOFWEEK FROM ActivityDate) AS dia_numero,
  ROUND(AVG(VeryActiveMinutes + FairlyActiveMinutes), 1) AS prom_min_activos,
  ROUND(AVG(SedentaryMinutes), 1) AS prom_min_sedentarios,
  ROUND(AVG(TotalSteps), 1) AS prom_pasos,
  COUNT(DISTINCT Id) AS usuarias_ese_dia
FROM `case-2-bellabeat-512321.Raw_data.daily_activity`
GROUP BY dia_semana, dia_numero
ORDER BY dia_numero;

2.B.: Clasificaciòn de minutos de sueño:

3.C.: Relación entre horas de sueño y actividad física. 

SELECT
  a.Id,
  a.ActivityDate AS Fecha,
  (a.VeryActiveMinutes + a.FairlyActiveMinutes) AS Minutos_Activos,
  a.TotalSteps AS Pasos_Totales,
  (s.TotalMinutesAsleep / 60.0) AS Horas_Sueno
FROM
  `case-2-bellabeat-512321.Raw_data.daily_activity` AS a
INNER JOIN
  `case-2-bellabeat-512321.Raw_data.Sleep_day` AS s
  ON a.Id = s.Id
  -- Comparamos directamente convirtiendo el texto de SleepDay a formato DATE
  -- (Asumiendo el formato: 'M/D/YYYY H:M:S AM/PM')
AND a.ActivityDate = PARSE_DATE('%m/%d/%Y', TRIM(SPLIT(s.SleepDay, ' ')[OFFSET(0)]))





3. Análisis Intradía — Identificación de Ventanas Críticas de Sedentarismo vs. Picos de Actividad

WITH pasos_limpios AS (
  SELECT DISTINCT
    Id,
    PARSE_DATETIME('%m/%d/%Y %I:%M:%S %p', ActivityHour) AS fecha_hora,
    StepTotal
  FROM
    `case-2-bellabeat-512321.Raw_data.hourly_Steps`
)


SELECT
  EXTRACT(DAYOFWEEK FROM fecha_hora) AS num_dia_semana, -- 1 = Domingo, 7 = Sábado
  FORMAT_DATETIME('%A', fecha_hora) AS nombre_dia,
  EXTRACT(HOUR FROM fecha_hora) AS hora_del_dia,
  ROUND(AVG(StepTotal), 1) AS promedio_pasos
FROM
  pasos_limpios
GROUP BY
  num_dia_semana,
  nombre_dia,
  hora_del_dia
ORDER BY



4. fidelización de usuarios por tipo de registro

WITH total_base AS (
  SELECT COUNT(DISTINCT Id) AS total_usuarios
  FROM `case-2-bellabeat-512321.Raw_data.daily_activity`
)


SELECT
  '1. Actividad Física (Automático)' AS funcionalidad,
  COUNT(DISTINCT a.Id) AS usuarios_activos,
  ROUND(COUNT(DISTINCT a.Id) * 100.0 / MAX(t.total_usuarios), 2) AS tasa_adopcion_pct
FROM
  `case-2-bellabeat-512321.Raw_data.daily_activity` a
CROSS JOIN total_base t


UNION ALL


SELECT
  '2. Monitoreo de Sueño (Semi-automático)' AS funcionalidad,
  COUNT(DISTINCT s.Id) AS usuarios_activos,
  ROUND(COUNT(DISTINCT s.Id) * 100.0 / MAX(t.total_usuarios), 2) AS tasa_adopcion_pct
FROM
  `case-2-bellabeat-512321.Raw_data.Sleep_day` s
CROSS JOIN total_base t


UNION ALL


SELECT
  '3. Registro de Peso (Manual)' AS funcionalidad,
  COUNT(DISTINCT w.Id) AS usuarios_activos,
  ROUND(COUNT(DISTINCT w.Id) * 100.0 / MAX(t.total_usuarios), 2) AS tasa_adopcion_pct
FROM
  `case-2-bellabeat-512321.Raw_data.WeightLogInfo` w
CROSS JOIN total_base t


ORDER BY
  usuarios_activos DESC;




5. Clasificación de Usuarios por Nivel de Compromiso (Retención en días) 

WITH dias_por_usuario AS (
  SELECT
    Id,
    COUNT(DISTINCT ActivityDate) AS dias_activos
  FROM
    `case-2-bellabeat-512321.Raw_data.daily_activity`
  WHERE
    TotalSteps > 0 -- Opcional: filtra días donde realmente usaron el dispositivo
  GROUP BY
    Id
),


clasificacion AS (
  SELECT
    Id,
    dias_activos,
    CASE
      WHEN dias_activos BETWEEN 1 AND 10 THEN 'Bajo (1-10 días)'
      WHEN dias_activos BETWEEN 11 AND 20 THEN 'Moderado (11-20 días)'
      WHEN dias_activos >= 21 THEN 'Alto (21-31 días)'
      ELSE 'Sin registro'
    END AS nivel_compromiso
  FROM
    dias_por_usuario
)


SELECT
  nivel_compromiso,
  COUNT(Id) AS cantidad_usuarios,
  ROUND(COUNT(Id) * 100.0 / SUM(COUNT(Id)) OVER(), 2) AS porcentaje_usuarios
FROM
  clasificacion
GROUP BY
  nivel_compromiso
ORDER BY
  cantidad_usuarios DESC;



