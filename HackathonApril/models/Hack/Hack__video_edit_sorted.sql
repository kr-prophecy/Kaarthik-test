{{
  config({    
    "materialized": "ephemeral",
    "database": "default_mv_kaarthikraja_prophecy_io",
    "schema": "schema"
  })
}}

WITH video_edit_seed AS (

  SELECT * 
  
  FROM {{ ref('video_edit')}}

),

veo_reformat AS (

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
  
  FROM video_edit_seed AS veo_seed

),

veo_open AS (

  SELECT * 
  
  FROM veo_reformat
  
  WHERE is_proprietary = FALSE

),

veo_open_top_model AS (

  {{ HackathonApril.top_model_timeseries(source_relation = 'veo_open') }}

),

vep_reformat AS (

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
  
  FROM video_edit_seed AS vep_seed

),

vep_proprietary AS (

  SELECT * 
  
  FROM vep_reformat
  
  WHERE is_proprietary = TRUE

),

vep_proprietary_top_model AS (

  {{ HackathonApril.top_model_timeseries(source_relation = 'vep_proprietary') }}

),

video_edit_union AS (

  SELECT * 
  
  FROM veo_open_top_model AS ve_open
  
  UNION ALL
  
  SELECT * 
  
  FROM vep_proprietary_top_model AS ve_proprietary

),

video_edit_combined AS (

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
  
  FROM video_edit_union
  
  GROUP BY 
    timeline_date, category

),

video_edit_sorted AS (

  SELECT * 
  
  FROM video_edit_combined
  
  ORDER BY timeline_date ASC

)

SELECT *

FROM video_edit_sorted
