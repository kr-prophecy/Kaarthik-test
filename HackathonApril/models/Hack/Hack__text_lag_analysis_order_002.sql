{{
  config({    
    "materialized": "ephemeral",
    "database": "default_mv_kaarthikraja_prophecy_io",
    "schema": "schema"
  })
}}

WITH webdev_sorted AS (

  SELECT *
  
  FROM {{ ref('Hack__webdev_sorted')}}

),

text_sorted_source_filter_000 AS (

  SELECT * 
  
  FROM webdev_sorted AS text_sorted_source_source_table_000
  
  WHERE category = 'overall'

),

tla_open_daily_from_000 AS (

  SELECT 
    timeline_date,
    open_top_model AS open_model,
    open_top_rating AS open_rating,
    open_top_rating
  
  FROM text_sorted_source_filter_000 AS text_sorted_source

),

tla_open_daily_filter_001 AS (

  SELECT * 
  
  FROM tla_open_daily_from_000
  
  WHERE open_top_rating IS NOT NULL

),

tla_prop_daily_from_000 AS (

  SELECT 
    timeline_date,
    proprietary_top_model AS prop_model,
    proprietary_top_rating AS prop_rating,
    proprietary_top_rating
  
  FROM text_sorted_source_filter_000 AS text_sorted_source

),

tla_prop_daily_filter_001 AS (

  SELECT * 
  
  FROM tla_prop_daily_from_000
  
  WHERE proprietary_top_rating IS NOT NULL

),

tla_prop_daily_projection_002 AS (

  SELECT 
    timeline_date,
    prop_model,
    prop_rating
  
  FROM tla_prop_daily_filter_001

),

tla_lag_calc_from_000 AS (

  SELECT 
    p.prop_rating,
    p.timeline_date
  
  FROM tla_prop_daily_projection_002 AS p

),

tla_open_daily_projection_002 AS (

  SELECT 
    timeline_date,
    open_model,
    open_rating
  
  FROM tla_open_daily_filter_001

),

tla_lag_calc_groupBy_001 AS (

  SELECT 
    prop_rating AS p_prop_rating_sqe_000,
    MIN(timeline_date) AS min_p_timeline_date_sqe_001
  
  FROM tla_lag_calc_from_000
  
  GROUP BY prop_rating

),

tla_lag_calc_from_002 AS (

  SELECT 
    o.timeline_date,
    o.open_model,
    o.open_rating,
    sq_000.min_p_timeline_date_sqe_001 AS prop_achieved_date
  
  FROM tla_open_daily_projection_002 AS o
  LEFT JOIN tla_lag_calc_groupBy_001 AS sq_000
     ON sq_000.p_prop_rating_sqe_000 >= o.open_rating

),

text_lag_analysis_from_000 AS (

  SELECT 
    timeline_date,
    open_model,
    open_rating,
    prop_achieved_date,
    CASE
      WHEN prop_achieved_date IS NULL
        THEN NULL
      WHEN prop_achieved_date > timeline_date
        THEN 0
      ELSE CAST(timeline_date - prop_achieved_date AS INTEGER)
    END AS days_behind
  
  FROM tla_lag_calc_from_002 AS tla_lag_calc

),

text_lag_analysis_projection_001 AS (

  SELECT 
    timeline_date,
    open_model,
    open_rating,
    prop_achieved_date,
    days_behind
  
  FROM text_lag_analysis_from_000

),

text_lag_analysis_order_002 AS (

  SELECT * 
  
  FROM text_lag_analysis_projection_001
  
  ORDER BY timeline_date ASC

)

SELECT *

FROM text_lag_analysis_order_002
