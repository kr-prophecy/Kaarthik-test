{{
  config({    
    "materialized": "ephemeral",
    "database": "default_mv_kaarthikraja_prophecy_io",
    "schema": "schema"
  })
}}

WITH text_to_image_seed AS (

  SELECT * 
  
  FROM {{ ref('text_to_image')}}

),

ttip_reformat AS (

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
  
  FROM text_to_image_seed AS ttip_seed

),

ttip_proprietary AS (

  SELECT * 
  
  FROM ttip_reformat
  
  WHERE is_proprietary = TRUE

),

ttio_reformat AS (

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
  
  FROM text_to_image_seed AS ttio_seed

),

ttio_open AS (

  SELECT * 
  
  FROM ttio_reformat
  
  WHERE is_proprietary = FALSE

),

ttip_proprietary_top_model AS (

  {{ HackathonApril.top_model_timeseries(source_relation = 'ttip_proprietary') }}

),

ttio_open_top_model AS (

  {{ HackathonApril.top_model_timeseries(source_relation = 'ttio_open') }}

),

text_to_image_union AS (

  SELECT * 
  
  FROM ttio_open_top_model AS tti_open
  
  UNION ALL
  
  SELECT * 
  
  FROM ttip_proprietary_top_model AS tti_proprietary

),

text_to_image_combined AS (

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
  
  FROM text_to_image_union
  
  GROUP BY 
    timeline_date, category

),

text_to_image_sorted AS (

  SELECT * 
  
  FROM text_to_image_combined
  
  ORDER BY timeline_date ASC

)

SELECT *

FROM text_to_image_sorted
