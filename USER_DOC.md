# User Documentation

Guide for using the Inception WordPress infrastructure and bonus services.

---

## Access URLs

| Service | URL | Purpose |
|---------|-----|---------|
| **WordPress** | https://amezioun.42.fr | Main website |
| **WP Admin** | https://amezioun.42.fr/wp-admin | Site management |
| **Portfolio** | http://localhost:8000 | Static website |
| **Adminer** | http://localhost:8082/adminer.php | Database UI |
| **Portainer** | https://localhost:9443 | Docker management |
| **FTP** | ftp://localhost:21 | File access |

> ⚠️ Browser will show certificate warnings (self-signed). Click "Advanced" → "Proceed".

---

## Starting/Stopping

```bash
# Start all services
make all

# Stop services
make down

# Restart
make re
```

---

## Service Details

### WordPress
- Main CMS for content management
- Admin credentials in `srcs/.env`

### Adminer (Bonus)
- Web-based database management
- Server: `mariadb`
- Username: from `.env` (MYSQL_USER)
- Password: from `secrets/db_password.txt`

### FTP (Bonus)
- Access WordPress files directly
- Host: `localhost`, Port: `21`
- Credentials: `secrets/ftp_credentials.txt`

### Portainer (Bonus)
- Manage Docker containers via web UI
- First login requires creating admin account

### Redis (Bonus)
- Automatic WordPress caching
- No configuration needed

---

## Checking Status

```bash
# View all containers
docker ps

# Expected: 8 containers running
# nginx, mariadb, wordpress, website, adminer, redis, ftp, portainer
```

---

## Data Locations

| Data | Path |
|------|------|
| WordPress files | `/home/amezioun/data/wordpress/` |
| Database | `/home/amezioun/data/mariadb/` |

---

## Troubleshooting

| Issue | Solution |
|-------|----------|
| "Connection refused" | Run `make up` |
| "502 Bad Gateway" | Check `docker logs wordpress` |
| Certificate error | Accept security exception |
| Can't connect to DB | Verify credentials in `.env` |

For technical issues, see [DEV_DOC.md](DEV_DOC.md).
