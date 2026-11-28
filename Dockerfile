# Stage 1: Builder
FROM python:3.11-slim AS builder

WORKDIR /app

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    build-essential && \
    rm -rf /var/lib/apt/lists/*

COPY app/requirements.txt .

RUN python -m venv /opt/venv && \
    /opt/venv/bin/pip install --no-cache-dir \
    -r requirements.txt


# Stage 2: Runtime
FROM python:3.11-slim

ENV PATH="/opt/venv/bin:$PATH" \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1

RUN groupadd --gid 1001 roboshop && \
    useradd --uid 1001 --gid 1001 \
    --no-create-home --shell /usr/sbin/nologin roboshop

WORKDIR /app

COPY --from=builder /opt/venv /opt/venv

COPY --chown=1001:1001 app/ ./

USER 1001:1001

EXPOSE 8080

CMD ["uwsgi", "--ini", "payment.ini"]