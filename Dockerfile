# Stage 1: сборка зависимостей
FROM python:3.11-slim AS builder
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir --user -r requirements.txt

# Stage 2: минимальный runtime
FROM python:3.11-slim
WORKDIR /app

# Non-root пользователь с явным домашним каталогом
# (без --home Debian делает /nonexistent, и user site-packages не находится)
RUN addgroup --system app && adduser --system --group --home /home/app app

# Копируем установленные пакеты из builder
COPY --from=builder /root/.local /home/app/.local
COPY app ./app

USER app
ENV PATH=/home/app/.local/bin:$PATH
EXPOSE 8001

# Healthcheck на уровне Docker
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:8001/health')"

CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8001"]
