# Django Docker Container Base

A base Docker container setup for Django applications with Django REST Framework, ready for development and deployment.

## Overview

This project provides a containerized Django development environment with:
- **Python**
- **Django**
- **Django REST Framework**
- Pre-configured Docker and Docker Compose setup
- Development tools (vim, tree, curl, git)
- LDAP support libraries

## Prerequisites

- Docker
- Docker Compose
- Make (optional, for convenience commands)

## Project Structure

```
.
├── Dockerfile              # Docker image configuration
├── docker-compose.yml      # Docker Compose service definition
├── Makefile               # Convenience commands
├── requirements.pip       # Python dependencies
├── README.md              # This file
└── src/                   # Django project directory
    ├── manage.py          # Django management script
    ├── db.sqlite3         # SQLite database (created on first run)
    └── src/               # Django project package
        ├── settings.py    # Django settings
        ├── urls.py        # URL configuration
        ├── wsgi.py        # WSGI application
        └── asgi.py        # ASGI application
```

## Quick Start

### Using Make (Recommended)

```bash
# Build the Docker image
make build

# Start the Django development server
make up

# Stop the server
make down
```

### Using Docker Compose Directly

```bash
# Build the image
docker-compose build

# Start the server
docker-compose up -d

# View logs
docker-compose logs -f

# Stop the server
docker-compose down
```

## Accessing the Application

Once the container is running, the Django development server will be available at:
- **URL**: http://localhost:8000
- **Admin Panel**: http://localhost:8000/admin (after creating a superuser)

## Development

### Running Django Management Commands

Execute Django management commands inside the container:

```bash
# Create a superuser
docker-compose exec django-backend python manage.py createsuperuser

# Run migrations
docker-compose exec django-backend python manage.py migrate

# Create a new app
docker-compose exec django-backend python manage.py startapp <app_name>

# Run Django shell
docker-compose exec django-backend python manage.py shell
```

### Making Code Changes

The `src/` directory is mounted as a volume, so changes to your Django code will be reflected immediately without rebuilding the container.

### Adding Dependencies

1. Add packages to `requirements.pip`
2. Rebuild the container: `make build` or `docker-compose build`

## Available Make Commands

- `make help` - Display all available commands
- `make build` - Build the Docker image
- `make up` - Start the Django server in detached mode
- `make down` - Stop and remove the containers

## Configuration

### Port Configuration

The default port is `8000`. To change it, modify the port mapping in `docker-compose.yml`:

```yaml
ports:
  - 'YOUR_PORT:8000'
```

### Database

The project uses SQLite by default. To use a different database (PostgreSQL, MySQL, etc.):

1. Update `src/src/settings.py` with your database configuration
2. Add the database service to `docker-compose.yml` if needed
3. Install the appropriate database adapter in `requirements.pip`

## Notes

- The container includes development tools (vim, tree, curl, git) for convenience
- LDAP libraries are pre-installed for authentication integration
- The Django project is configured with DEBUG=True for development
- For production deployments, ensure to:
  - Set `DEBUG=False`
  - Configure proper `ALLOWED_HOSTS`
  - Use a production-ready database
  - Set up proper secret key management
  - Configure static file serving

## Troubleshooting

### Container won't start
- Check if port 8000 is already in use: `lsof -i :8000`
- View container logs: `docker-compose logs django-backend`

### Changes not reflecting
- Ensure the `src/` directory is properly mounted
- Restart the container: `docker-compose restart django-backend`

### Database issues
- Delete `src/db.sqlite3` and run migrations again
- Check database permissions in the container

