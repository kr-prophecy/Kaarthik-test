{{
  config({    
    "materialized": "ephemeral",
    "database": "default_mv_kaarthikraja_prophecy_io",
    "schema": "schema"
  })
}}

WITH vision_seed AS (

  SELECT * 
  
  FROM {{ ref('vision')}}

),

vip_reformat AS (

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
  
  FROM vision_seed AS vip_seed

),

vip_proprietary AS (

  SELECT * 
  
  FROM vip_reformat
  
  WHERE is_proprietary = TRUE

),

vip_proprietary_top_model AS (

  {{ HackathonApril.top_model_timeseries(source_relation = 'vip_proprietary') }}

),

vio_reformat AS (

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
  
  FROM vision_seed AS vio_seed

),

vio_open AS (

  SELECT * 
  
  FROM vio_reformat
  
  WHERE is_proprietary = FALSE

),

vio_open_top_model AS (

  {{ HackathonApril.top_model_timeseries(source_relation = 'vio_open') }}

),

vision_union AS (

  SELECT * 
  
  FROM vio_open_top_model AS vi_open
  
  UNION ALL
  
  SELECT * 
  
  FROM vip_proprietary_top_model AS vi_proprietary

),

vision_combined AS (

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
  
  FROM vision_union
  
  GROUP BY 
    timeline_date, category

),

vision_sorted AS (

  SELECT * 
  
  FROM vision_combined
  
  ORDER BY timeline_date ASC

)

SELECT *

FROM vision_sorted
