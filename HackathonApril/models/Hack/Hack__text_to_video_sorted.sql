{{
  config({    
    "materialized": "ephemeral",
    "database": "default_mv_kaarthikraja_prophecy_io",
    "schema": "schema"
  })
}}

WITH text_to_video_seed AS (

  SELECT * 
  
  FROM {{ ref('text_to_video')}}

),

ttvo_reformat AS (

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
  
  FROM text_to_video_seed AS ttvo_seed

),

ttvo_open AS (

  SELECT * 
  
  FROM ttvo_reformat
  
  WHERE is_proprietary = FALSE

),

ttvo_open_top_model AS (

  {{ HackathonApril.top_model_timeseries(source_relation = 'ttvo_open') }}

),

ttvp_reformat AS (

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
  
  FROM text_to_video_seed AS ttvp_seed

),

ttvp_proprietary AS (

  SELECT * 
  
  FROM ttvp_reformat
  
  WHERE is_proprietary = TRUE

),

ttvp_proprietary_top_model AS (

  {{ HackathonApril.top_model_timeseries(source_relation = 'ttvp_proprietary') }}

),

text_to_video_union AS (

  SELECT * 
  
  FROM ttvo_open_top_model AS ttv_open
  
  UNION ALL
  
  SELECT * 
  
  FROM ttvp_proprietary_top_model AS ttv_proprietary

),

text_to_video_combined AS (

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
  
  FROM text_to_video_union
  
  GROUP BY 
    timeline_date, category

),

text_to_video_sorted AS (

  SELECT * 
  
  FROM text_to_video_combined
  
  ORDER BY timeline_date ASC

)

SELECT *

FROM text_to_video_sorted
