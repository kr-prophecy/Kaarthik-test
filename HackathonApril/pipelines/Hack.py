from prophecy_pipeline_sdk.graph import *
from prophecy_pipeline_sdk.properties import *
args = PipelineArgs(label = "Hack", version = 1, auto_layout = False)

with Pipeline(args) as pipeline:
    hack__document_sorted = Process(
        name = "Hack__document_sorted",
        properties = ModelTransform(modelName = "Hack__document_sorted"),
        input_ports = ["in_0", "in_1"]
    )
    hack__document_style_control_sorted = Process(
        name = "Hack__document_style_control_sorted",
        properties = ModelTransform(modelName = "Hack__document_style_control_sorted"),
        input_ports = ["in_0", "in_1"]
    )
    hack__image_edit_sorted = Process(
        name = "Hack__image_edit_sorted",
        properties = ModelTransform(modelName = "Hack__image_edit_sorted"),
        input_ports = ["in_0", "in_1"]
    )
    hack__image_to_video_sorted = Process(
        name = "Hack__image_to_video_sorted",
        properties = ModelTransform(modelName = "Hack__image_to_video_sorted"),
        input_ports = ["in_0", "in_1"]
    )
    hack__search_sorted = Process(
        name = "Hack__search_sorted",
        properties = ModelTransform(modelName = "Hack__search_sorted"),
        input_ports = ["in_0", "in_1"]
    )
    hack__search_style_control_sorted = Process(
        name = "Hack__search_style_control_sorted",
        properties = ModelTransform(modelName = "Hack__search_style_control_sorted"),
        input_ports = ["in_0", "in_1"]
    )
    hack__text_lag_analysis_order_002 = Process(
        name = "Hack__text_lag_analysis_order_002",
        properties = ModelTransform(modelName = "Hack__text_lag_analysis_order_002")
    )
    hack__text_sorted_table = Process(
        name = "Hack__text_sorted_table",
        properties = ModelTransform(modelName = "Hack__text_sorted_table"),
        input_ports = ["in_0", "in_1"]
    )
    hack__text_to_image_sorted = Process(
        name = "Hack__text_to_image_sorted",
        properties = ModelTransform(modelName = "Hack__text_to_image_sorted"),
        input_ports = ["in_0", "in_1"]
    )
    hack__text_to_video_sorted = Process(
        name = "Hack__text_to_video_sorted",
        properties = ModelTransform(modelName = "Hack__text_to_video_sorted"),
        input_ports = ["in_0", "in_1"]
    )
    hack__video_edit_sorted = Process(
        name = "Hack__video_edit_sorted",
        properties = ModelTransform(modelName = "Hack__video_edit_sorted"),
        input_ports = ["in_0", "in_1"]
    )
    hack__vision_sorted = Process(
        name = "Hack__vision_sorted",
        properties = ModelTransform(modelName = "Hack__vision_sorted"),
        input_ports = ["in_0", "in_1"]
    )
    hack__vision_style_control_sorted = Process(
        name = "Hack__vision_style_control_sorted",
        properties = ModelTransform(modelName = "Hack__vision_style_control_sorted"),
        input_ports = ["in_0", "in_1"]
    )
    hack__webdev_sorted = Process(
        name = "Hack__webdev_sorted",
        properties = ModelTransform(modelName = "Hack__webdev_sorted"),
        input_ports = ["in_0", "in_1"]
    )
    document_scores = Process(name = "document_scores", properties = Visualize(), output_ports = None)
    document_seed = Process(
        name = "document_seed",
        properties = Dataset(table = Dataset.DBTSource(name = "document", sourceType = "Seed")),
        input_ports = None
    )
    document_style_control_scores = Process(
        name = "document_style_control_scores",
        properties = Visualize(),
        output_ports = None
    )
    document_style_control_seed = Process(
        name = "document_style_control_seed",
        properties = Dataset(table = Dataset.DBTSource(name = "document_style_control", sourceType = "Seed")),
        input_ports = None
    )
    image_edit_scores = Process(name = "image_edit_scores", properties = Visualize(), output_ports = None)
    image_edit_seed = Process(
        name = "image_edit_seed",
        properties = Dataset(table = Dataset.DBTSource(name = "image_edit", sourceType = "Seed")),
        input_ports = None
    )
    image_to_video_scores = Process(name = "image_to_video_scores", properties = Visualize(), output_ports = None)
    image_to_video_seed = Process(
        name = "image_to_video_seed",
        properties = Dataset(table = Dataset.DBTSource(name = "image_to_video", sourceType = "Seed")),
        input_ports = None
    )
    search_scores = Process(name = "search_scores", properties = Visualize(), output_ports = None)
    search_seed = Process(
        name = "search_seed",
        properties = Dataset(table = Dataset.DBTSource(name = "search", sourceType = "Seed")),
        input_ports = None
    )
    search_style_control_scores = Process(name = "search_style_control_scores", properties = Visualize(), output_ports = None)
    search_style_control_seed = Process(
        name = "search_style_control_seed",
        properties = Dataset(table = Dataset.DBTSource(name = "search_style_control", sourceType = "Seed")),
        input_ports = None
    )
    text_lag_chart = Process(name = "text_lag_chart", properties = Visualize(), output_ports = None)
    text_scores = Process(name = "text_scores", properties = Visualize(), output_ports = None)
    text_to_image_scores = Process(name = "text_to_image_scores", properties = Visualize(), output_ports = None)
    text_to_image_seed = Process(
        name = "text_to_image_seed",
        properties = Dataset(table = Dataset.DBTSource(name = "text_to_image", sourceType = "Seed")),
        input_ports = None
    )
    text_to_video_scores = Process(name = "text_to_video_scores", properties = Visualize(), output_ports = None)
    text_to_video_seed = Process(
        name = "text_to_video_seed",
        properties = Dataset(table = Dataset.DBTSource(name = "text_to_video", sourceType = "Seed")),
        input_ports = None
    )
    video_edit_scores = Process(name = "video_edit_scores", properties = Visualize(), output_ports = None)
    video_edit_seed = Process(
        name = "video_edit_seed",
        properties = Dataset(table = Dataset.DBTSource(name = "video_edit", sourceType = "Seed")),
        input_ports = None
    )
    vision_scores = Process(name = "vision_scores", properties = Visualize(), output_ports = None)
    vision_seed = Process(
        name = "vision_seed",
        properties = Dataset(table = Dataset.DBTSource(name = "vision", sourceType = "Seed")),
        input_ports = None
    )
    vision_style_control_scores = Process(name = "vision_style_control_scores", properties = Visualize(), output_ports = None)
    vision_style_control_seed = Process(
        name = "vision_style_control_seed",
        properties = Dataset(table = Dataset.DBTSource(name = "vision_style_control", sourceType = "Seed")),
        input_ports = None
    )
    webdev_scores = Process(name = "webdev_scores", properties = Visualize(), output_ports = None)
    webdev_seed = Process(
        name = "webdev_seed",
        properties = Dataset(table = Dataset.DBTSource(name = "webdev", sourceType = "Seed")),
        input_ports = None
    )
    hack__text_to_video_sorted >> text_to_video_scores
    search_seed._out(0) >> [hack__search_sorted._in(0), hack__search_sorted._in(1)]
    hack__document_style_control_sorted >> document_style_control_scores
    hack__vision_style_control_sorted >> vision_style_control_scores
    hack__text_lag_analysis_order_002 >> text_lag_chart
    (
        search_style_control_seed._out(0)
        >> [hack__search_style_control_sorted._in(0), hack__search_style_control_sorted._in(1)]
    )
    (
        vision_style_control_seed._out(0)
        >> [hack__vision_style_control_sorted._in(0), hack__vision_style_control_sorted._in(1)]
    )
    (
        document_style_control_seed._out(0)
        >> [hack__document_style_control_sorted._in(0), hack__document_style_control_sorted._in(1)]
    )
    webdev_seed._out(0) >> [hack__webdev_sorted._in(0), hack__webdev_sorted._in(1)]
    image_edit_seed._out(0) >> [hack__image_edit_sorted._in(0), hack__image_edit_sorted._in(1)]
    hack__image_to_video_sorted >> image_to_video_scores
    hack__vision_sorted >> vision_scores
    hack__text_to_image_sorted >> text_to_image_scores
    hack__document_sorted >> document_scores
    hack__webdev_sorted._out(0) >> [webdev_scores._in(0), hack__text_lag_analysis_order_002._in(0)]
    image_to_video_seed._out(0) >> [hack__image_to_video_sorted._in(0), hack__image_to_video_sorted._in(1)]
    hack__image_edit_sorted >> image_edit_scores
    video_edit_seed._out(0) >> [hack__video_edit_sorted._in(0), hack__video_edit_sorted._in(1)]
    hack__search_style_control_sorted >> search_style_control_scores
    hack__search_sorted >> search_scores
    hack__video_edit_sorted >> video_edit_scores
    text_to_video_seed._out(0) >> [hack__text_to_video_sorted._in(0), hack__text_to_video_sorted._in(1)]
    hack__text_sorted_table >> text_scores
    document_seed._out(0) >> [hack__document_sorted._in(0), hack__document_sorted._in(1)]
    text_to_image_seed._out(0) >> [hack__text_to_image_sorted._in(0), hack__text_to_image_sorted._in(1)]
    vision_seed._out(0) >> [hack__vision_sorted._in(0), hack__vision_sorted._in(1)]
