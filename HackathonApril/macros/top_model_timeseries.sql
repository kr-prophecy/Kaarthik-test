{% macro top_model_timeseries(source_relation) %}
SELECT
  timeline_date,
  top_model,
  organization,
  license,
  category,
  model_introduced_on,
  top_rating,
  is_proprietary
FROM (
  SELECT
    timeline_date,
    model_name AS top_model,
    organization,
    license,
    category,
    introduction_date AS model_introduced_on,
    model_rating AS top_rating,
    CASE WHEN license = 'Proprietary' THEN TRUE ELSE FALSE END AS is_proprietary,
    ROW_NUMBER() OVER (PARTITION BY timeline_date ORDER BY model_rating DESC, introduction_date ASC) AS rank_on_date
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
) ranked
WHERE rank_on_date = 1
{% endmacro %}
