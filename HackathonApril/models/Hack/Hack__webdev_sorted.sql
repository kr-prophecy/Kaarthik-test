{{
  config({    
    "materialized": "ephemeral",
    "database": "default_mv_kaarthikraja_prophecy_io",
    "schema": "schema"
  })
}}

WITH webdev_seed AS (

  SELECT * 
  
  FROM {{ ref('webdev')}}

),

wdp_reformat AS (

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
  
  FROM webdev_seed AS wdp_seed

),

wdo_reformat AS (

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
  
  FROM webdev_seed AS wdo_seed

),

wdo_open AS (

  SELECT * 
  
  FROM wdo_reformat
  
  WHERE is_proprietary = FALSE

),

wdo_open_top_model AS (

  {{ HackathonApril.top_model_timeseries(source_relation = 'wdo_open') }}

),

wdp_proprietary AS (

  SELECT * 
  
  FROM wdp_reformat
  
  WHERE is_proprietary = TRUE

),

wdp_proprietary_top_model AS (

  {{ HackathonApril.top_model_timeseries(source_relation = 'wdp_proprietary') }}

),

webdev_union AS (

  SELECT * 
  
  FROM wdo_open_top_model AS wd_open
  
  UNION ALL
  
  SELECT * 
  
  FROM wdp_proprietary_top_model AS wd_proprietary

),

webdev_combined AS (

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
  
  FROM webdev_union
  
  GROUP BY 
    timeline_date, category

),

webdev_sorted AS (

  SELECT * 
  
  FROM webdev_combined
  
  ORDER BY timeline_date ASC

)

SELECT *

FROM webdev_sorted
