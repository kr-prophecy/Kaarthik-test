{{
  config({    
    "materialized": "ephemeral",
    "database": "default_mv_kaarthikraja_prophecy_io",
    "schema": "schema"
  })
}}

WITH image_edit_seed AS (

  SELECT * 
  
  FROM {{ ref('image_edit')}}

),

ieo_reformat AS (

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
  
  FROM image_edit_seed AS ieo_seed

),

ieo_open AS (

  SELECT * 
  
  FROM ieo_reformat
  
  WHERE is_proprietary = FALSE

),

ieo_open_top_model AS (

  {{ HackathonApril.top_model_timeseries(source_relation = 'ieo_open') }}

),

iep_reformat AS (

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
  
  FROM image_edit_seed AS iep_seed

),

iep_proprietary AS (

  SELECT * 
  
  FROM iep_reformat
  
  WHERE is_proprietary = TRUE

),

iep_proprietary_top_model AS (

  {{ HackathonApril.top_model_timeseries(source_relation = 'iep_proprietary') }}

),

image_edit_union AS (

  SELECT * 
  
  FROM ieo_open_top_model AS ie_open
  
  UNION ALL
  
  SELECT * 
  
  FROM iep_proprietary_top_model AS ie_proprietary

),

image_edit_combined AS (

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
  
  FROM image_edit_union
  
  GROUP BY 
    timeline_date, category

),

image_edit_sorted AS (

  SELECT * 
  
  FROM image_edit_combined
  
  ORDER BY timeline_date ASC

)

SELECT *

FROM image_edit_sorted
