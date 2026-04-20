from prophecy_analysis_sdk import *
meta_info = MetaInfo(pipeline_id = "Hack")

with Analysis(meta_info = meta_info) as analysis:
    analysis.text(
        text = "# LLM Benchmark Score Trends\n\nComparing Open (Free) vs Proprietary model performance over time across  benchmark categories.\n\nEach chart shows the top-performing model's rating at each date. The data tables below show which specific models hold the top position."
    )
    analysis.line_chart(
        source = "image_edit_scores", 
        title = "Image Edit - Score Trends", 
        x_axis_column = "timeline_date", 
        y_axis_columns = [         YAxisColumn(
           name = "open_top_rating", 
           agg = AggregationType.MAX, 
           color = "#4CAF50"
         ),          YAxisColumn(
           name = "proprietary_top_rating", 
           agg = AggregationType.MAX, 
           color = "#F44336"
         )], 
        y_axis_config = None
    )
    analysis.line_chart(
        source = "image_to_video_scores", 
        title = "Image to Video - Score Trends", 
        x_axis_column = "timeline_date", 
        y_axis_columns = [         YAxisColumn(
           name = "open_top_rating", 
           agg = AggregationType.MAX, 
           color = "#4CAF50"
         ),          YAxisColumn(
           name = "proprietary_top_rating", 
           agg = AggregationType.MAX, 
           color = "#F44336"
         )], 
        y_axis_config = None
    )
    analysis.line_chart(
        source = "search_scores", 
        title = "Search - Score Trends", 
        x_axis_column = "timeline_date", 
        y_axis_columns = [         YAxisColumn(
           name = "open_top_rating", 
           agg = AggregationType.MAX, 
           color = "#4CAF50"
         ),          YAxisColumn(
           name = "proprietary_top_rating", 
           agg = AggregationType.MAX, 
           color = "#F44336"
         )], 
        y_axis_config = None
    )
    analysis.line_chart(
        source = "text_scores", 
        title = "Text - Score Trends", 
        x_axis_column = "timeline_date", 
        y_axis_columns = [         YAxisColumn(
           name = "open_top_rating", 
           agg = AggregationType.MAX, 
           color = "#4CAF50"
         ),          YAxisColumn(
           name = "proprietary_top_rating", 
           agg = AggregationType.MAX, 
           color = "#F44336"
         )], 
        y_axis_config = None
    )
    analysis.line_chart(
        source = "text_to_image_scores", 
        title = "Text to Image - Score Trends", 
        x_axis_column = "timeline_date", 
        y_axis_columns = [         YAxisColumn(
           name = "open_top_rating", 
           agg = AggregationType.MAX, 
           color = "#4CAF50"
         ),          YAxisColumn(
           name = "proprietary_top_rating", 
           agg = AggregationType.MAX, 
           color = "#F44336"
         )], 
        y_axis_config = None
    )
    analysis.line_chart(
        source = "text_to_video_scores", 
        title = "Text to Video - Score Trends", 
        x_axis_column = "timeline_date", 
        y_axis_columns = [         YAxisColumn(
           name = "open_top_rating", 
           agg = AggregationType.MAX, 
           color = "#4CAF50"
         ),          YAxisColumn(
           name = "proprietary_top_rating", 
           agg = AggregationType.MAX, 
           color = "#F44336"
         )], 
        y_axis_config = None
    )
    analysis.line_chart(
        source = "vision_scores", 
        title = "Vision - Score Trends", 
        x_axis_column = "timeline_date", 
        y_axis_columns = [         YAxisColumn(
           name = "open_top_rating", 
           agg = AggregationType.MAX, 
           color = "#4CAF50"
         ),          YAxisColumn(
           name = "proprietary_top_rating", 
           agg = AggregationType.MAX, 
           color = "#F44336"
         )], 
        y_axis_config = None
    )
    analysis.line_chart(
        source = "webdev_scores", 
        title = "Web Development - Score Trends", 
        x_axis_column = "timeline_date", 
        y_axis_columns = [         YAxisColumn(
           name = "open_top_rating", 
           agg = AggregationType.MAX, 
           color = "#4CAF50"
         ),          YAxisColumn(
           name = "proprietary_top_rating", 
           agg = AggregationType.MAX, 
           color = "#F44336"
         )], 
        y_axis_config = None
    )
    analysis.text(
        text = "## How Far Behind Are Free Models?\n\nThis analysis shows how many days the top free (open) model lags behind proprietary models. For example, if today's top free model score equals what the top proprietary model achieved 30 days ago, the lag is 30 days."
    )
    analysis.line_chart(
        source = "text_lag_chart", 
        title = "Text - Days Free Models Are Behind", 
        x_axis_column = "timeline_date", 
        y_axis_columns = [         YAxisColumn(
           name = "days_behind", 
           agg = AggregationType.MAX, 
           color = "#FF9800"
         )], 
        y_axis_config = None
    )
    analysis.data_preview(
        source = "text_lag_chart", 
        columns = [Column(column = "timeline_date", label = "Date"),  Column(column = "open_model", label = "Top Free Model"),          Column(column = "open_rating", label = "Free Rating"),          Column(column = "days_behind", label = "Days Behind")], 
        title = "Text - Free Model Lag Details"
    )
    analysis.text(
        text = "## Key Insight: The Plateau Effect\n\n**Why Paid Models Lead Today:**\nProprietary models currently outperform free alternatives because we are in a rapid innovation phase. Companies with significant R&D budgets can invest heavily in compute, data, and talent to push the boundaries of what's possible. This creates a performance gap where paid models consistently achieve higher benchmark scores.\n\n**The Opportunity Window:**\nThis gap represents a temporary competitive advantage. As long as there is substantial room for improvement, well-funded proprietary labs can stay ahead by iterating faster and deploying more resources.\n\n**The Inevitable Shift:**\nHowever, once model performance begins to plateau and approaches theoretical or practical limits, the dynamics will change dramatically:\n\n1. **Diminishing Returns**: When improvements become incremental rather than exponential, the advantage of massive R&D spending decreases\n2. **Knowledge Diffusion**: Techniques and architectures eventually become public through papers, open-source releases, and researcher mobility\n3. **Cost-Performance Trade-off**: Users will increasingly choose free models that deliver \"good enough\" performance at zero cost\n4. **Community Innovation**: Open-source communities can collectively match or exceed corporate R&D through distributed collaboration\n\n**Conclusion:**\nThe current dominance of paid models is a function of the innovation curve, not an inherent superiority. As the field matures and plateaus, expect free and open-source models to close the gap and eventually dominate through accessibility, transparency, and community-driven improvement."
    )
