{{
  config({    
    "materialized": "ephemeral",
    "database": "default_mv_kaarthikraja_prophecy_io",
    "schema": "schema"
  })
}}

WITH image_to_video_seed AS (

  SELECT * 
  
  FROM {{ ref('image_to_video')}}

),

itvp_reformat AS (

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
  
  FROM image_to_video_seed AS itvp_seed

),

itvp_proprietary AS (

  SELECT * 
  
  FROM itvp_reformat
  
  WHERE is_proprietary = TRUE

),

itvp_proprietary_top_model AS (

  {{ HackathonApril.top_model_timeseries(source_relation = 'itvp_proprietary') }}

),

itvo_reformat AS (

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
  
  FROM image_to_video_seed AS itvo_seed

),

itvo_open AS (

  SELECT * 
  
  FROM itvo_reformat
  
  WHERE is_proprietary = FALSE

),

itvo_open_top_model AS (

  {{ HackathonApril.top_model_timeseries(source_relation = 'itvo_open') }}

),

image_to_video_union AS (

  SELECT * 
  
  FROM itvo_open_top_model AS itv_open
  
  UNION ALL
  
  SELECT * 
  
  FROM itvp_proprietary_top_model AS itv_proprietary

),

image_to_video_combined AS (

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
  
  FROM image_to_video_union
  
  GROUP BY 
    timeline_date, category

),

image_to_video_sorted AS (

  SELECT * 
  
  FROM image_to_video_combined
  
  ORDER BY timeline_date ASC

)

SELECT *

FROM image_to_video_sorted
