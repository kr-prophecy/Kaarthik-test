{{
  config({    
    "materialized": "ephemeral",
    "database": "default_mv_kaarthikraja_prophecy_io",
    "schema": "schema"
  })
}}

WITH vision_style_control_seed AS (

  SELECT * 
  
  FROM {{ ref('vision_style_control')}}

),

vsco_reformat AS (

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
  
  FROM vision_style_control_seed AS vsco_seed

),

vsco_open AS (

  SELECT * 
  
  FROM vsco_reformat
  
  WHERE is_proprietary = FALSE

),

vsco_open_top_model AS (

  {{ HackathonApril.top_model_timeseries(source_relation = 'vsco_open') }}

),

vscp_reformat AS (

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
  
  FROM vision_style_control_seed AS vscp_seed

),

vscp_proprietary AS (

  SELECT * 
  
  FROM vscp_reformat
  
  WHERE is_proprietary = TRUE

),

vscp_proprietary_top_model AS (

  {{ HackathonApril.top_model_timeseries(source_relation = 'vscp_proprietary') }}

),

vision_style_control_union AS (

  SELECT * 
  
  FROM vsco_open_top_model AS vsc_open
  
  UNION ALL
  
  SELECT * 
  
  FROM vscp_proprietary_top_model AS vsc_proprietary

),

vision_style_control_combined AS (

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
  
  FROM vision_style_control_union
  
  GROUP BY 
    timeline_date, category

),

vision_style_control_sorted AS (

  SELECT * 
  
  FROM vision_style_control_combined
  
  ORDER BY timeline_date ASC

)

SELECT *

FROM vision_style_control_sorted
