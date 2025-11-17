# inception


. what is docker:

    before containers existed, if we want to run multiple apps on one server, we will got problems:
        - Differenet dependencies: App A needs Python 3,8 and App needs Python 3.11
        - Conflicts: both app want to use port 80 
        - Isolation: iff App A crashes, it might affect App B
        ...

    we gad a tradinal solution VMs:

    Physical Server
    ├── Hardware (CPU, RAM, Disk)
    ├── Host OS (Linux/Windows)
    └── Hypervisor (VMware, VirtualBox)
    ├── VM1 (Full OS + App)
    ├── VM2 (Full OS + App)
    └── VM3 (Full OS + App)

    as you see here we have a problem on vms each vm includes a full OS on every App which mean wasted of resources + slow start ...

    Docker's Solution: Containers:
        what is Containers:
        

    Physical Server
    ├── Hardware (CPU, RAM, Disk)
    ├── Host OS (Linux Kernel)
    ├── Docker Engine
    └── Containers (share kernel)
        ├── Container1 (App + dependencies only)
        ├── Container2 (App + dependencies only)
        └── Container3 (App + dependencies only)
    
    as we see here containers share the host OS kernel but are isolated from each other.

    
. How Docker works - hardware and kernel level

    - the linux kernel magic
    docker uses three core Linux kernel features:
        1. Namespaces (Isolation) : it makes each container think it's alone on the system.

            Types of Namespaces:
            ┌─────────────────────────────────────────────────┐
            │ PID Namespace  → Each container sees its own    │
            │                  process tree (PID 1)           │
            ├─────────────────────────────────────────────────┤
            │ Network        → Each container has its own     │
            │ Namespace        network stack, IP, ports       │
            ├─────────────────────────────────────────────────┤
            │ Mount          → Each container sees its own    │
            │ Namespace        filesystem                     │
            ├─────────────────────────────────────────────────┤
            │ UTS Namespace  → Each container has its own     │
            │                  hostname                       │
            ├─────────────────────────────────────────────────┤
            │ IPC Namespace  → Isolated inter-process comm    │
            ├─────────────────────────────────────────────────┤
            │ User Namespace → Map container users to host    │
            │                  users differently              │
            └─────────────────────────────────────────────────┘

        for example when we use ps aux in our nginx container we only see nginx processes not mariaDB or other containers processes.

        2. control groups (resources limits): it limit how much hardware each container can use

        Container Resources:
        ├── CPU: Limit to 2 cores, 50% usage
        ├── Memory: Maximum 512MB RAM
        ├── Disk I/O: Limit read/write speed
        ├── Network: Bandwidth limits
        └── PIDs: Max number of processes

        it prevent one container from hogging all CPU/RAM and crashing others.

. Union File System (Layes)
    Docker images are built in layers:


    NGINX Image:
    ┌──────────────────────────────────────┐  
    │ Container Layer                      │ ← Read/Write Layer (your changes)
    ├──────────────────────────────────────┤  
    │ COPY nginx.conf                      │ ← Your config files
    ├──────────────────────────────────────┤  
    │ RUN openssl req -x509...             │ ← SSL certificate creation
    ├──────────────────────────────────────┤  
    │ FROM nginx:alpine                    │ ← Base layer (read-only)
    └──────────────────────────────────────┘
        ↓
    Shared across all containers using nginx:alpine

    concepts:
    . layers are read-only except the top container layer.
    . multiple containers can share layers (saves space).
    . changes in container are written to the top layer only


. Hardware perspective

    CPU:
        Physical CPU Cores
        ├── Core 1: Running Host OS kernel
        ├── Core 2: Running NGINX container processes
        ├── Core 3: Running MariaDB container processes
        └── Core 4: Running WordPress container processes

    note that the containers are not virtual CPUS they are just regular linuc processes with special isolation. the kernel schedules them like any other process.

    RAM:

        Physical RAM (8GB example)
        ├── Kernel: 500MB
        ├── Docker Engine: 200MB
        ├── NGINX Container: 50MB
        ├── MariaDB Container: 512MB
        ├── WordPress Container: 256MB
        └── Available: 6.5GB

    Each container has its own memory space (thanks to namespaces), but its all physical RAM on the same machine.

    Disk:
    Host Filesystem:
    /
    ├── var/lib/docker/              ← Docker's storage
    │   ├── volumes/                 ← Your persistent data
    │   │   ├── wordpress_db/        ← MariaDB data volume
    │   │   └── wordpress_files/     ← WordPress files volume
    │   ├── overlay2/                ← Container layers
    │   └── containers/              ← Container metadata
    └── home/your-login/data/        ← Volume mount point (Inception requirement)
        ├── wordpress_db/
        └── wordpress_files/



. Docker architecture components:
    the docker ecosystem:
    ┌─────────────────────────────────────────────────┐
    │                  Docker Client                  │  ← You type: docker run
    │                  (docker CLI)                   │
    └─────────────┬───────────────────────────────────┘
                  │ REST API
                  ↓
    ┌─────────────────────────────────────────────────┐
    │              Docker Daemon (dockerd)            │  ← Brain of Docker
    │  ┌─────────────────────────────────────────┐    │
    │  │         containerd                      │    │  ← Container runtime
    │  │  ┌─────────────────────────────────┐    │    │
    │  │  │      runc                       │    │    │  ← Low-level runtime
    │  │  │  (creates namespace, cgroups)   │    │    │     (talks to kernel)
    │  │  └─────────────────────────────────┘    │    │
    │  └─────────────────────────────────────────┘    │
    └─────────────────────────────────────────────────┘
                  ↓
    ┌─────────────────────────────────────────────────┐
    │              Linux Kernel                       │
    │  ├── Namespaces                                 │
    │  ├── cgroups                                    │
    │  └── Capabilities                               │
    └─────────────────────────────────────────────────┘

