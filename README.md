*This project has been created as part of the 42 curriculum by amezioun*

---

# Inception

## Description
This project aims to broaden the knowledge of system administration by using Docker. It involves setting up a complete infrastructure composed of different services (WordPress, MariaDB, NGINX, and others) within a virtual machine. The goal is to build a personal Docker implementation for a small-scale web infrastructure.

### Services Overview
This infrastructure includes the following containerized services:

#### Mandatory
| Service | Description | Port |
|---------|-------------|------|
| **NGINX** | Reverse proxy with TLS (v1.2/v1.3) | 443 |
| **WordPress** | CMS with PHP-FPM | 9000 (internal) |
| **MariaDB** | Database | 3306 (internal) |

#### Bonus
| Service | Description | Port |
|---------|-------------|------|
| **Static Website** | Portfolio (no PHP) | 8000 |
| **Adminer** | Database management UI | 8082 |
| **Redis** | WordPress object cache | 6379 (internal) |
| **FTP** | WordPress file access | 21 |
| **Portainer** | Docker management UI | 9443 |

### Project Description & Design Choices
This section explains the core design choices and technical differences relevant to this project.

#### Virtual Machines vs Docker
*   **Virtual Machines (VM)**: Virtualize the hardware. Each VM runs a full OS (Kernel + User space) on top of a hypervisor. Behaving like a physical server, they are heavy and resource-intensive.
*   **Docker Containers**: Virtualize the OS. Containers share the host's Linux kernel but have their own user space (libraries/binaries). They are lightweight, fast to start, and efficient compared to VMs.

#### Secrets vs Environment Variables
*   **Environment Variables**: Traditional way to pass config. However, they are often visible in plain text (e.g., via `docker inspect` or logs), which is insecure for passwords.
*   **Docker Secrets**: A secure way to manage sensitive data. Secrets are encrypted at rest and mounted as files (usually in `/run/secrets/`) only in the containers that need them, preventing leakage in environment dumps.

#### Docker Network vs Host Network
*   **Host Network**: The container shares the host's networking namespace directly. It offers less isolation and can cause port conflicts easily.
*   **Docker Network (Bridge)**: The default for Docker. It provides network isolation, allowing containers to communicate via internal DNS names (e.g., `wordpress` can ping `mariadb`) while only exposing specific ports to the outside world.

#### Docker Volumes vs Bind Mounts
*   **Bind Mounts**: Maps a file or directory from the host machine to the container. Useful for development (hot reloading) but depends on the host's filesystem structure.
*   **Docker Volumes**: Managed entirely by Docker (storage area). They are safer, portable, and easier to back up. For the database, volumes allow data persistence even if the container is destroyed.

---

## Instructions

### Prerequisites
*   OS: Linux (Recommended)
*   Docker Engine & Docker Compose
*   Make

### Installation
1.  **Clone the repository**:
    ```bash
    git clone https://github.com/AchrafMez/inception
    cd inception
    ```

2.  **Configure Host**:
    The project domain `amezioun.42.fr` must point to localhost.
    ```bash
    sudo vim /etc/hosts 
    "127.0.0.1 amezioun.42.fr"
    ```

### Execution
The project is controlled via the `Makefile`.

| Command | Description |
|---------|-------------|
| `make all` | Build images and start the network |
| `make up` | Start the services in detached mode |
| `make down` | Stop and remove containers and network |
| `make clean` | Stop services and remove Docker data volumes |
| `make fclean` | Full cleanup: removes containers, networks, volumes, and images |
| `make re` | Rebuild everything from scratch (fclean + all) |

To launch:
```bash
make all
```

Access the services:
*   **WordPress**: https://amezioun.42.fr
*   **Portainer**: https://localhost:9443
*   **Adminer**: http://localhost:8082

---

## Resources

### Main References
*   [Docker Documentation](https://docs.docker.com/) - Core containerization concepts.
*   [Docker Compose Specification](https://docs.docker.com/compose/) - Multi-container orchestration.
*   [NGINX Documentation](https://nginx.org/en/docs/) - Web server and reverse proxy configuration.
*   [MariaDB Knowledge Base](https://mariadb.com/kb/en/) - Database setup.
*   [WordPress Codex](https://codex.wordpress.org/) - CMS configuration.

### AI Usage
AI tools were utilized during the development of this project for the following tasks:
* **formatting**: Used to generate the initial structure of Markdown documentation and repetitive tasks.

* **Monitoring**: Used to monitor the project and provide good practices on the project's development.

---

## Project Structure
```
inception/
├── Makefile
├── secrets/
├── srcs/
│   ├── docker-compose.yml
│   ├── .env
│   └── requirements/
│       ├── nginx/
│       ├── wordpress/
│       ├── mariadb/
│       └── bonus/
```
