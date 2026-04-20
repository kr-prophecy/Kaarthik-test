{{
  config({    
    "materialized": "table",
    "alias": "text_sorted",
    "database": "default_mv_kaarthikraja_prophecy_io",
    "schema": "schema"
  })
}}

WITH text_source AS (

  SELECT * 
  
  FROM {{ source('default_mv_kaarthikraja_prophecy_io_main', 'text') }}

),

txo_reformat AS (

  SELECT 
    model_name,
    organization,
    license,
    rating,
    rating_lower,
    rating_upper,
    variance,
    vote_count,
    rank,
    category,
    leaderboard_publish_date,
    CASE
      WHEN license = 'Proprietary'
        THEN TRUE
      ELSE FALSE
    END AS is_proprietary
  
  FROM text_source AS txo_seed

),

txo_open AS (

  SELECT * 
  
  FROM txo_reformat
  
  WHERE is_proprietary = FALSE

),

txp_reformat AS (

  SELECT 
    model_name,
    organization,
    license,
    rating,
    rating_lower,
    rating_upper,
    variance,
    vote_count,
    rank,
    category,
    leaderboard_publish_date,
    CASE
      WHEN license = 'Proprietary'
        THEN TRUE
      ELSE FALSE
    END AS is_proprietary
  
  FROM text_source AS txp_seed

),

txp_proprietary AS (

  SELECT * 
  
  FROM txp_reformat
  
  WHERE is_proprietary = TRUE

),

txo_open_top_model AS (

  {{ HackathonApril.top_model_timeseries(source_relation = 'txo_open') }}

),

txp_proprietary_top_model AS (

  {{ HackathonApril.top_model_timeseries(source_relation = 'txp_proprietary') }}

),

text_union AS (

  SELECT * 
  
  FROM txo_open_top_model AS tx_open
  
  UNION ALL
  
  SELECT * 
  
  FROM txp_proprietary_top_model AS tx_proprietary

),

text_combined AS (

  SELECT 
    timeline_date,
    category,
    MAX(CASE
      WHEN is_proprietary = FALSE
        THEN top_rating
    END) AS open_top_rating,
    MAX(CASE
      WHEN is_proprietary = TRUE
        THEN top_rating
    END) AS proprietary_top_rating,
    MAX(CASE
      WHEN is_proprietary = FALSE
        THEN top_model
    END) AS open_top_model,
    MAX(CASE
      WHEN is_proprietary = TRUE
        THEN top_model
    END) AS proprietary_top_model
  
  FROM text_union
  
  GROUP BY 
    timeline_date, category

),

text_sorted AS (

  SELECT * 
  
  FROM text_combined
  
  ORDER BY timeline_date ASC

)

SELECT *

FROM text_sorted
