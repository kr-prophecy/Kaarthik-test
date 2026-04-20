{{
  config({    
    "materialized": "ephemeral",
    "database": "default_mv_kaarthikraja_prophecy_io",
    "schema": "schema"
  })
}}

WITH search_style_control_seed AS (

  SELECT * 
  
  FROM {{ ref('search_style_control')}}

),

ssco_reformat AS (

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
  
  FROM search_style_control_seed AS ssco_seed

),

sscp_reformat AS (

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
  
  FROM search_style_control_seed AS sscp_seed

),

sscp_proprietary AS (

  SELECT * 
  
  FROM sscp_reformat
  
  WHERE is_proprietary = TRUE

),

sscp_proprietary_top_model AS (

  {{ HackathonApril.top_model_timeseries(source_relation = 'sscp_proprietary') }}

),

ssco_open AS (

  SELECT * 
  
  FROM ssco_reformat
  
  WHERE is_proprietary = FALSE

),

ssco_open_top_model AS (

  {{ HackathonApril.top_model_timeseries(source_relation = 'ssco_open') }}

),

search_style_control_union AS (

  SELECT * 
  
  FROM ssco_open_top_model AS ssc_open
  
  UNION ALL
  
  SELECT * 
  
  FROM sscp_proprietary_top_model AS ssc_proprietary

),

search_style_control_combined AS (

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
  
  FROM search_style_control_union
  
  GROUP BY 
    timeline_date, category

),

search_style_control_sorted AS (

  SELECT * 
  
  FROM search_style_control_combined
  
  ORDER BY timeline_date ASC

)

SELECT *

FROM search_style_control_sorted
