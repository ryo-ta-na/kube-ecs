FROM python:3.13-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

WORKDIR /app

# Install dependencies first
RUN pip install pipenv
COPY Pipfile Pipfile.lock ./
RUN pipenv install --deploy --system

COPY . .

# Put static files altogether at STATIC_ROOT
# settings.py will read env variables, so just pass dummy values
RUN DJANGO_SECRET_KEY=build-only DJANGO_ALLOWED_HOSTS=x\
    DB_NAME=x DB_USER=x DB_PASSWORD=x \
    DB_HOST=x DB_PORT=x DB_SSLMODE=x \
    python manage.py collectstatic --noinput

# Do not use root user
RUN useradd --create-home --uid 1000 app
USER app

EXPOSE 8000

CMD ["gunicorn", "compare_temperature.wsgi:application", \
     "--bind", "0.0.0.0:8000", \
     "--worker-class", "gthread", "--workers", "2", "--threads", "4", \
     "--access-logfile", "-"]