# Design: #487

RenderCV joins the loop of the stage `python-tools`, as `check-jsonschema` did. The extra `full` holds the Python package `typst`, which carries the Typst compiler as a wheel, so the image needs no Typst program from mise. The environment uses Python 3.15, because each package of the hashed file has a wheel for it and `UV_NO_BUILD=1` holds.
