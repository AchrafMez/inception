all: up

up:
	docker-compose -f /Users/amezioun/Desktop/inception/srcs/docker-compose.yml up --build -d

down:
	docker-compose -f /Users/amezioun/Desktop/inception/srcs/docker-compose.yml down