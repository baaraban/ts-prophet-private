FROM python:3.8-slim-bookworm

ENV LANG=C.UTF-8 \
  LC_ALL=C.UTF-8 \
  POETRY_VERSION=1.7.1 \
  POETRY_NO_INTERACTION=1 \
  POETRY_VIRTUALENVS_CREATE=false \
  POETRY_HOME=/opt/poetry \
  PATH="/opt/poetry/bin:${PATH}"

RUN apt-get update && \
  apt-get install -y --no-install-recommends \
  curl build-essential libffi-dev libssl-dev && \
  curl -sSL https://install.python-poetry.org | python3 -

WORKDIR /app
COPY pyproject.toml poetry.lock ./
RUN poetry install --no-root --no-dev --no-ansi

RUN apt-get purge -y --auto-remove build-essential && \
  rm -rf /var/lib/apt/lists/*

RUN adduser --disabled-password --home /home/docker_user --gecos "" docker_user && \
  chown -R docker_user:docker_user /app
USER docker_user

COPY . /app

EXPOSE 8080
ENTRYPOINT ["poetry", "run", "streamlit_prophet", "deploy", "dashboard"]
