{{
  config({    
    "materialized": "ephemeral",
    "database": "default_mv_kaarthikraja_prophecy_io",
    "schema": "schema"
  })
}}

WITH document_seed AS (

  SELECT * 
  
  FROM {{ ref('document')}}

),

docp_reformat AS (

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
  
  FROM document_seed AS docp_seed

),

docp_proprietary AS (

  SELECT * 
  
  FROM docp_reformat
  
  WHERE is_proprietary = TRUE

),

docp_proprietary_top_model AS (

  {{ HackathonApril.top_model_timeseries(source_relation = 'docp_proprietary') }}

),

doco_reformat AS (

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
  
  FROM document_seed AS doco_seed

),

doco_open AS (

  SELECT * 
  
  FROM doco_reformat
  
  WHERE is_proprietary = FALSE

),

doco_open_top_model AS (

  {{ HackathonApril.top_model_timeseries(source_relation = 'doco_open') }}

),

document_union AS (

  SELECT * 
  
  FROM doco_open_top_model AS doc_open
  
  UNION ALL
  
  SELECT * 
  
  FROM docp_proprietary_top_model AS doc_proprietary

),

document_combined AS (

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
  
  FROM document_union
  
  GROUP BY 
    timeline_date, category

),

document_sorted AS (

  SELECT * 
  
  FROM document_combined
  
  ORDER BY timeline_date ASC

)

SELECT *

FROM document_sorted
