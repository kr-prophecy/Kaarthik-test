{{
  config({    
    "materialized": "ephemeral",
    "database": "default_mv_kaarthikraja_prophecy_io",
    "schema": "schema"
  })
}}

WITH search_seed AS (

  SELECT * 
  
  FROM {{ ref('search')}}

),

srp_search_reformat AS (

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
  
  FROM search_seed AS srp_search_seed

),

srp_search_proprietary AS (

  SELECT * 
  
  FROM srp_search_reformat
  
  WHERE is_proprietary = TRUE

),

search_proprietary_top_model AS (

  {{ HackathonApril.top_model_timeseries(source_relation = 'srp_search_proprietary') }}

),

sro_search_reformat AS (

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
  
  FROM search_seed AS sro_search_seed

),

sro_search_open AS (

  SELECT * 
  
  FROM sro_search_reformat
  
  WHERE is_proprietary = FALSE

),

search_open_top_model AS (

  {{ HackathonApril.top_model_timeseries(source_relation = 'sro_search_open') }}

),

search_union AS (

  SELECT * 
  
  FROM search_open_top_model AS sr_open
  
  UNION ALL
  
  SELECT * 
  
  FROM search_proprietary_top_model AS sr_proprietary

),

search_combined AS (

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
  
  FROM search_union
  
  GROUP BY 
    timeline_date, category

),

search_sorted AS (

  SELECT * 
  
  FROM search_combined
  
  ORDER BY timeline_date ASC

)

SELECT *

FROM search_sorted
