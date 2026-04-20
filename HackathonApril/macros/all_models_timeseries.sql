{# All models timeseries macro - returns all models without aggregation #}
{% macro all_models_timeseries(source_relation) %}
SELECT
  timeline_date,
  model_name,
  organization,
  license,
  category,
  model_rating AS rating,
  CASE WHEN license = 'Proprietary' THEN TRUE ELSE FALSE END AS is_proprietary
FROM (
  SELECT
    d.timeline_date,
    m.model_name,
    m.organization,
    m.license,
    m.category,
    m.introduction_date,
    m.model_rating
  FROM (
    SELECT DISTINCT leaderboard_publish_date AS timeline_date
    FROM {{ source_relation }}
  ) d
  CROSS JOIN (
    SELECT
      model_name,
      organization,
      license,
      category,
      MIN(leaderboard_publish_date) AS introduction_date,
      MAX(rating) AS model_rating
    FROM {{ source_relation }}
    GROUP BY model_name, organization, license, category
  ) m
  WHERE m.introduction_date <= d.timeline_date
) models_available
{% endmacro %}
