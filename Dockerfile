FROM python:3.12-slim
LABEL org.opencontainers.image.source="https://github.com/ChanduTelaga/devsecops-capstone"
ARG SIMULATE_UNHEALTHY=false
ENV PYTHONUNBUFFERED=1 SIMULATE_UNHEALTHY=${SIMULATE_UNHEALTHY}
RUN useradd --uid 10001 --no-create-home appuser
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app/ .
USER 10001
EXPOSE 8000
HEALTHCHECK --interval=10s --timeout=3s --retries=3 CMD python -c "import urllib.request,sys; sys.exit(0 if urllib.request.urlopen('http://127.0.0.1:8000/health').status==200 else 1)"
CMD ["gunicorn","--bind","0.0.0.0:8000","--workers","1","--threads","4","main:app"]
