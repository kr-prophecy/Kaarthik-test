{{
  config({    
    "materialized": "ephemeral",
    "database": "default_mv_kaarthikraja_prophecy_io",
    "schema": "schema"
  })
}}

WITH document_style_control_seed AS (

  SELECT * 
  
  FROM {{ ref('document_style_control')}}

),

dsco_reformat AS (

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
  
  FROM document_style_control_seed AS dsco_seed

),

dsco_open AS (

  SELECT * 
  
  FROM dsco_reformat
  
  WHERE is_proprietary = FALSE

),

dsco_open_top_model AS (

  {{ HackathonApril.top_model_timeseries(source_relation = 'dsco_open') }}

),

dscp_reformat AS (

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
  
  FROM document_style_control_seed AS dscp_seed

),

dscp_proprietary AS (

  SELECT * 
  
  FROM dscp_reformat
  
  WHERE is_proprietary = TRUE

),

dscp_proprietary_top_model AS (

  {{ HackathonApril.top_model_timeseries(source_relation = 'dscp_proprietary') }}

),

document_style_control_union AS (

  SELECT * 
  
  FROM dsco_open_top_model AS dsc_open
  
  UNION ALL
  
  SELECT * 
  
  FROM dscp_proprietary_top_model AS dsc_proprietary

),

document_style_control_combined AS (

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
  
  FROM document_style_control_union
  
  GROUP BY 
    timeline_date, category

),

document_style_control_sorted AS (

  SELECT * 
  
  FROM document_style_control_combined
  
  ORDER BY timeline_date ASC

)

SELECT *

FROM document_style_control_sorted
