python -m pip install -r requirements.txt

# Validate
python tools/asc.py document.asc

# Render to stdout
python tools/render.py document.asc

# Render to a file
python tools/render.py document.asc --output output.html

# Run tests
python -m unittest discover -s tests -v
