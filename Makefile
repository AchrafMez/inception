all: setup up

setup:
	mkdir -p /home/amezioun/data/mariadb
	mkdir -p /home/amezioun/data/wordpress

up:
	docker compose -f ./srcs/docker-compose.yml up --build -d

down:
	docker compose -f ./srcs/docker-compose.yml down

clean: down
	sudo rm -rf /home/amezioun/data

fclean: clean
	docker system prune -af
	docker volume rm -f srcs_mariadbdb_data srcs_wordpress_data 2>/dev/null || true

re: fclean all

.PHONY: all setup up down clean fclean re