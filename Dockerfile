FROM python:3.9-slim
WORKDIR /app
COPY Files/App/ /app/
RUN pip install --no-cache-dir pandas flask ncclient influxdb-client kafka-python PyYAML psycopg2-binary
CMD ["python", "main.py"]
