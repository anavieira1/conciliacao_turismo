# Imagem da API. O app Streamlit continua no Streamlit Cloud, por isso
# aqui entram só as dependências da API (requirements-api.txt).
FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

WORKDIR /app

# Dependências primeiro: enquanto requirements-api.txt não mudar, o Docker
# reaproveita esta camada e o build seguinte leva segundos.
COPY requirements-api.txt .
RUN pip install -r requirements-api.txt

COPY conciliacao/ conciliacao/
COPY api/ api/

# Não roda como root. A pasta saida/ é onde fica o SQLite quando não há
# DATABASE_URL (no docker compose, o banco é o PostgreSQL).
RUN useradd --create-home app && mkdir saida && chown app saida
USER app

EXPOSE 8000

# Serviços de hospedagem (como o Render) escolhem a porta pela variável PORT;
# no computador ela não existe e fica 8000.
HEALTHCHECK --interval=10s --timeout=3s --start-period=5s --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:${PORT:-8000}/saude')"

# --proxy-headers: atrás do proxy HTTPS da hospedagem, a API sabe que o
# endereço público é https (e o Swagger monta os links certos).
CMD ["sh", "-c", "exec uvicorn api.main:app --host 0.0.0.0 --port ${PORT:-8000} --proxy-headers --forwarded-allow-ips='*'"]
