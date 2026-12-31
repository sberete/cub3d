CFLAGS = -Werror -Wextra -Wall -MMD -g3 -fPIC
SRC_DIR = src
OBJ_DIR = objs
LIBFT = lib/libft/lib/libft.a

UNAME_S := $(shell uname -s)
ifeq ($(UNAME_S),Darwin)
MLX = minilibx-macos
MLXFLAGS = -L$(MLX) -lmlx -framework OpenGL -framework AppKit
else
MLX = minilibx-linux
MLXFLAGS = -L$(MLX) -lmlx -lXext -lX11 -lm
endif

INCLUDES = -Iincludes -I./lib/libft/includes -I./$(MLX)

SRCS = $(shell find $(SRC_DIR) -name '*.c')
OBJS = $(patsubst $(SRC_DIR)/%.c,$(OBJ_DIR)/%.o,$(SRCS))

DEPENDS = $(OBJS:.o=.d)

NAME = cub3D
-include $(DEPEND)

.PHONY: all
all: $(MLX) $(NAME)

$(NAME): $(OBJS) $(LIBFT)
			$(MAKE) -C $(MLX)
			$(CC) $^ -o $@ $(MLXFLAGS)

$(OBJ_DIR)/%.o: $(SRC_DIR)/%.c
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) $(INCLUDES) -c $< -o $@


$(OBJ_DIR):
	mkdir -p $(OBJ_DIR)

$(LIBFT):
	$(MAKE) -C lib/libft

ifeq ($(UNAME_S),Darwin)
$(MLX):
	@echo "MiniLibX for macOS is missing."
	@echo "Download minilibx_opengl.tgz from the project page on the intra, unpack it"
	@echo "here and rename the folder $(MLX) (see the Build section of the README)."
	@exit 1
else
$(MLX):
	git clone https://github.com/42Paris/minilibx-linux.git $@
endif

.PHONY: clean
clean:
	rm -rf $(OBJ_DIR)
	$(MAKE) -C lib/libft clean
ifneq ($(UNAME_S),Darwin)
	rm -rf $(MLX)
endif
.PHONY: fclean
fclean: clean
	rm -rf $(NAME)
ifneq ($(UNAME_S),Darwin)
	rm -rf $(MLX)
endif
	$(MAKE) -C lib/libft fclean

.PHONY:
re: fclean all
