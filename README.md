# Django Docker Container Base

A base Docker container setup for Django applications with Django REST Framework, ready for development and deployment.

[![CI](https://github.com/robanstha/base-django-container/actions/workflows/ci.yml/badge.svg)](https://github.com/robanstha/base-django-container/actions/workflows/ci.yml)
[![Pages](https://github.com/robanstha/base-django-container/actions/workflows/pages.yml/badge.svg)](https://github.com/robanstha/base-django-container/actions/workflows/pages.yml)

Project site: [https://robanstha.github.io/base-django-container/](https://robanstha.github.io/base-django-container/)

## Overview

This project provides a containerized Django development environment with:

- **Python 3.13**, **Django**, and **Django REST Framework**
- Docker Compose with health checks and automatic migrations
- Environment-driven settings (`DEBUG`, secret key, allowed hosts)
- WhiteNoise static files and an optional Gunicorn production path
- A Make workflow with grouped help
- GitHub Actions for CI and GitHub Pages documentation
- Dependabot pull requests for Python, Docker, and GitHub Actions updates

GitHub Pages can host the static project site in `docs/`. The Django app itself needs a Python server, so it runs in Docker rather than on Pages.

## Prerequisites

- Docker
- Docker Compose v2
- Make (optional, for convenience commands)

## Project Structure

```
.
├── .github/                # CI, Pages deploys, and Dependabot
│   ├── dependabot.yml
│   └── workflows/
├── docker/entrypoint.sh    # Migrate, collectstatic, then start
├── docs/                   # Static site published to GitHub Pages
├── src/                    # Django project directory
│   ├── manage.py
│   ├── templates/
│   └── src/                # Settings, URLs, views, tests
├── Dockerfile
├── docker-compose.yml
├── docker-compose.prod.yml
├── Makefile
├── requirements.txt
└── README.md
```

## Quick Start

### Using Make (Recommended)

```bash
make help   # Show every target
make env    # Copy .env.example to .env
make build  # Build the Docker image
make up     # Start Django in the background
make down   # Stop the server
```

### Using Docker Compose Directly

```bash
docker compose build
docker compose up -d
docker compose logs -f
docker compose down
```

## Accessing the Application

Once the container is running:

- **App**: http://localhost:8000
- **Health**: http://localhost:8000/health/
- **API health**: http://localhost:8000/api/health/
- **Admin**: http://localhost:8000/admin (after `make createsuperuser`)

## Development

### Running Django Management Commands

```bash
make migrate
make createsuperuser
make test
make manage ARGS="showmigrations"
```

Or with Compose:

```bash
docker compose exec django-backend python manage.py createsuperuser
docker compose exec django-backend python manage.py migrate
docker compose exec django-backend python manage.py startapp <app_name>
docker compose exec django-backend python manage.py shell
```

### Making Code Changes

The `src/` directory is mounted as a volume, so Django code changes reload without rebuilding the container.

### Adding Dependencies

1. Add packages to `requirements.txt`
2. Rebuild the container: `make build` or `docker compose build`

## Available Make Commands

Run `make help` for the full grouped list. Common targets:

| Target | Description |
| --- | --- |
| `make help` | Display all available commands |
| `make build` | Build the Docker image |
| `make up` | Start the Django server in detached mode |
| `make down` | Stop and remove the containers |
| `make logs` | Follow container logs |
| `make test` | Run Django tests |
| `make prod` | Start Gunicorn with `DEBUG=False` |
| `make docs` | Preview the GitHub Pages site locally |

## Configuration

Copy the example environment file and edit values as needed:

```bash
make env
```

| Variable | Default | Purpose |
| --- | --- | --- |
| `DJANGO_DEBUG` | `True` | Django debug mode |
| `DJANGO_SECRET_KEY` | development fallback | Secret key |
| `DJANGO_ALLOWED_HOSTS` | `localhost,127.0.0.1,0.0.0.0` | Allowed hosts |
| `DJANGO_PORT` | `8000` | Host port mapping |

### Database

The project uses SQLite by default. To use PostgreSQL, MySQL, or another database:

1. Update `src/src/settings.py` with your database configuration
2. Add the database service to `docker-compose.yml` if needed
3. Install the appropriate database adapter in `requirements.txt`

## GitHub Pages

The workflow in `.github/workflows/pages.yml` publishes `docs/` to GitHub Pages.

1. Push to `main`, or run **Deploy GitHub Pages** from the Actions tab
2. In the repository, open **Settings → Pages** and set the source to **GitHub Actions** if it is not already enabled
3. Visit `https://robanstha.github.io/base-django-container/`

Preview the same site locally with `make docs`.

## Dependabot

`.github/dependabot.yml` opens weekly pull requests for:

- Python packages in `requirements.txt`
- The Docker base image in `Dockerfile`
- GitHub Actions versions in `.github/workflows/`

Dependabot starts creating those pull requests after this config is on the default branch (`main`).

## Production notes

`make prod` starts Gunicorn with debug disabled and serves collected static files through WhiteNoise. Before a real deployment:

- Set a strong `DJANGO_SECRET_KEY`
- Set `DJANGO_DEBUG=False`
- Configure `DJANGO_ALLOWED_HOSTS`
- Use a production database
- Keep secrets out of git

## Troubleshooting

### Container won't start

- Check if port 8000 is already in use: `lsof -i :8000`
- View container logs: `make logs`

### Changes not reflecting

- Ensure the `src/` directory is mounted
- Restart the container: `make restart`

### Database issues

- Delete `src/db.sqlite3` and run migrations again
- Check database permissions in the container

## License

MIT
