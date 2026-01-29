# Developer Documentation

Technical reference for the Inception infrastructure.

---

## Architecture

```
                Internet (HTTPS:443)
                        │
               ┌────────▼────────┐
               │     NGINX       │──────► website:8080 (static)
               │   (TLS 1.2+)    │
               └────────┬────────┘
                        │ FastCGI:9000
               ┌────────▼────────┐
               │   WordPress     │◄─────► redis:6379
               │   + PHP-FPM     │
               └────────┬────────┘
                        │ MySQL:3306
               ┌────────▼────────┐
               │    MariaDB      │◄─────► adminer:8081
               └─────────────────┘

  FTP:21 ──────► wordpress_data volume
  Portainer:9443 ──► docker.sock
```

---

## Services Overview

| Service | Base Image | Exposed Port | Internal Port |
|---------|------------|--------------|---------------|
| nginx | alpine:3.19 | 443 | 443 |
| mariadb | alpine:3.19 | - | 3306 |
| wordpress | alpine:3.19 | - | 9000 |
| website | alpine:3.19 | 8000 | 8080 |
| adminer | alpine:3.19 | 8082 | 8081 |
| redis | alpine:3.19 | - | 6379 |
| ftp | alpine:3.19 | 21, 21100-21110 | 21 |
| portainer | alpine:3.19 | 9443 | 9443 |

---

## Configuration Files

### Environment (`srcs/.env`)
```env
MYSQL_DATABASE=wordpress_db
MYSQL_USER=wordpress_user
WP_ADMIN_USER=captain
WP_USER=editor
```

### Secrets (`secrets/`)
| File | Content |
|------|---------|
| `db_root_password.txt` | MariaDB root password |
| `db_password.txt` | MariaDB user password |
| `credentials.txt` | WordPress passwords (JSON) |
| `ftp_credentials.txt` | FTP user + password |

---

## Volumes

| Volume | Mount Path | Host Path |
|--------|------------|-----------|
| wordpress_data | /var/www/html | /home/amezioun/data/wordpress |
| mariadbdb_data | /var/lib/mysql | /home/amezioun/data/mariadb |
| portainer_data | /data | Docker managed |

---

## Docker Commands

```bash
# Build single service
docker compose -f ./srcs/docker-compose.yml build <service>

# View logs
docker compose -f ./srcs/docker-compose.yml logs -f <service>

# Shell into container
docker exec -it <container> /bin/sh

# Restart service
docker compose -f ./srcs/docker-compose.yml restart <service>
```

---

## Debugging

### MariaDB Connection
```bash
docker exec -it mariadb mysql -u root -p
```

### WordPress Issues
```bash
docker logs wordpress
docker exec wordpress wp-cli status
```

### Network Check
```bash
docker exec wordpress ping mariadb
docker exec wordpress nc -zv redis 6379
```

---

## File Structure

```
srcs/requirements/
├── nginx/
│   ├── Dockerfile
│   ├── conf/nginx.conf
│   └── tools/generate_ssl.sh
├── wordpress/
│   ├── Dockerfile
│   ├── conf/www.conf
│   └── tools/setup.sh
├── mariadb/
│   ├── Dockerfile
│   ├── conf/my.cnf
│   └── tools/init.sh
└── bonus/
    ├── website/
    │   ├── Dockerfile
    │   ├── conf/nginx.conf
    │   └── tools/ (index.html, style.css, 1337.png)
    ├── adminer/
    │   └── Dockerfile
    ├── redis/
    │   ├── Dockerfile
    │   └── conf/redis.conf
    ├── ftp/
    │   ├── Dockerfile
    │   └── tools/start.sh
    └── portainer/
        └── Dockerfile
```

---

## Security Notes

- All passwords in secrets (not env)
- Alpine base images (minimal attack surface)
- TLS 1.2+ only
- Internal services not exposed
- Read-only mounts where possible
