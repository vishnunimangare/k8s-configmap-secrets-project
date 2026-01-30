# Simple Dockerfile to package the Flask demo app
FROM python:3.9-slim

# Use / as the working dir and copy app into /app so paths are explicit.
WORKDIR /

# Install dependencies
COPY app/requirements.txt /app/requirements.txt
RUN pip install --no-cache-dir -r /app/requirements.txt

# Copy application code
COPY app/ /app/

# Expose the default port (configurable via PORT env var)
ENV PORT=8080
EXPOSE 8080

# Run using gunicorn, referencing the module as app.server so the import is unambiguous.
# If gunicorn isn't available for some reason, fallback to running with python.
CMD ["sh", "-c", "gunicorn --bind 0.0.0.0:$PORT app.server:app || python /app/server.py"]
