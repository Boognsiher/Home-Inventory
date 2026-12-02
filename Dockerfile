FROM python:3.12-slim

WORKDIR /app

COPY requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt gunicorn

COPY . .

ENV DATA_DIR=/app/data
ENV PORT=5000
EXPOSE 5000
VOLUME ["/app/data"]

# 1 Worker, mehrere Threads: JSON-Datei als Datenhaltung vertraegt keine parallelen Prozesse
CMD ["gunicorn", "-w", "1", "--threads", "4", "-b", "0.0.0.0:5000", "--timeout", "120", "app:app"]
