all: up

up:
	docker-compose -f ./srcs/docker-compose.yml up --build -d

down:
	docker-compose -f ./srcs/docker-compose.yml down

fclean: clean
	docker system prune -af

re: fclean all

.PHONY: all up down clean fclean re