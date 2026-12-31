# cub3D

A small 3D engine in C, built on raycasting, in the spirit of Wolfenstein 3D. It reads a map from a `.cub` file and renders a first-person view of it: textured walls, doors you can open, a minimap, and mouse look.

![cub3D walking through the works map](assets/demo.gif)

## Features

- Parses and validates `.cub` maps: four wall textures, floor and ceiling colors, map grid
- Raycasting renderer using DDA, one textured column per screen pixel
- A different texture for each wall orientation (north, south, east, west)
- Doors (`D` in the map) that slide open and closed with an animation
- Wall collision, mouse look, minimap in the corner
- Every invalid input prints a message on stderr and exits with code 1

## Controls

| Action | Key |
| --- | --- |
| Move forward / back | `W` / `S` |
| Strafe left / right | `A` / `D` |
| Turn left / right | Left / Right arrows |
| Look around | Mouse |
| Open or close a door | `E` |
| Quit | `Esc` |

## Build

### Linux

Needs `gcc`, `make` and the X11 development headers:

```bash
sudo apt install libx11-dev libxext-dev
```

MiniLibX for Linux is cloned by the Makefile on the first build, so the first `make` needs network access.

### macOS

macOS has no X11, and 42's macOS MiniLibX is handed out on the intra rather than published on GitHub, so the Makefile does not fetch it. Download the macOS archive from the project page (`minilibx_macos_opengl.tar`), then:

```bash
mkdir minilibx-macos
tar xf ~/Downloads/minilibx_macos_opengl.tar -C minilibx-macos --strip-components=1
make
```

`make` detects macOS, builds that library into `minilibx-macos/libmlx.a` and links it with `-framework OpenGL -framework AppKit`. The compiler ships with the Xcode Command Line Tools (`xcode-select --install`).

The sources are portable: the key codes and the motion event are defined for both systems in `includes/cub3D.h`, the mouse-warp call (whose signature differs between the two libraries) is handled in `src/events/event_mouse.c`, and `mlx_destroy_display`, which only the Linux MiniLibX has, is compiled out on macOS.

### Both

```bash
make          # builds ./cub3D
make clean    # removes object files
make fclean   # removes objects, binary and the Linux MiniLibX clone
make re       # full rebuild
```

## Run

```bash
./cub3D maps/good/works.cub
```

## Map format

A `.cub` file describes textures, colors and the grid, in any order, then the map itself:

```
NO textures/wolfenstein/purple_stone.xpm
SO textures/wolfenstein/red_brick.xpm
WE textures/wolfenstein/grey_stone.xpm
EA textures/wolfenstein/wood.xpm

F 17,38,64
C 218,234,235

1111111111
10S0110001
1000110001
1000000001
1111111111
```

| Key | Meaning |
| --- | --- |
| `NO` `SO` `WE` `EA` | Path to the wall texture, must be an `.xpm` file |
| `F` / `C` | Floor and ceiling color, as `R,G,B` between 0 and 255 |
| `1` | Wall |
| `0` | Empty floor |
| `D` | Door |
| `N` `S` `E` `W` | Player start position and facing direction, exactly one per map |

What the parser rejects:

- a missing or unreadable texture, or a texture that is not `.xpm`
- a texture path that is absolute or contains `..`, so a map cannot point outside the project
- a color that is missing, malformed, or outside 0 to 255
- a map that is not closed: the parser floods the map from the player position and fails on any open edge
- no player, more than one player, or a player on the map border
- a map smaller than 3 by 3
- any line of content after the map ends (trailing blank lines are fine)

## Project structure

```
cub3D
├── includes/cub3D.h        structs and constants (window 1280x720, max 64 doors)
├── src
│   ├── core                startup, initialisation, cleanup, error reporting
│   ├── parsing             .cub reading, textures, colors, map validation, doors
│   ├── render              DDA, wall drawing, texture sampling, minimap
│   ├── player              movement, rotation, wall and door collision
│   ├── doors               door lookup and opening animation
│   └── events              key, mouse and loop hooks
├── lib/libft               string and memory helpers used everywhere
├── maps/good               17 maps from the 42 test set├── maps/bad                30 maps that must be refused, one per error case
└── textures                39 xpm textures
```

## How the renderer works

For each column of the screen, a ray is cast from the player position through the camera plane. A DDA loop walks the grid until it hits a wall or a door, which gives the distance to that wall and which side was hit. The distance is corrected to remove the fisheye effect, then the column height is computed from it and the matching texture column is sampled, flipped on some sides so textures face the right way. Floor and ceiling are filled with the colors from the map.

Doors are stored in a list with an `openness` value between 0 and 1. Pressing `E` next to a door starts the animation, which advances by 0.05 per frame. A door counts as a wall for both the renderer and the collision code until it is fully open.

The minimap is drawn over the 3D view at 0.2 scale in the top left corner: walls in grey, doors in black, the player as a red dot.

## Tests

`maps/bad` holds one file per rejected case: missing or invalid texture, texture that is not xpm, duplicated texture, missing or invalid color, no player, several players, player on the border, wall hole on each side, empty map, wrong file extension, forbidden characters, and so on. Each of them exits with `Error` on stderr.

## Known limitations

- The parser refuses a blank line inside the map grid: a blank line ends the map, and any content after it is an error.
- `maps/good/test_map_hole.cub` is refused on purpose: it has a hole in a wall.
- There is no distance shading: walls keep their full texture brightness at any distance.
- The window size is fixed at 1280x720.

## Credits

- Salim Berete ([@sberete](https://github.com/sberete)): engine, parsing, rendering, player movement, doors, minimap
- Imran Barbouch: parsing and map validation improvements, collision, minimap (commit `faacd3d`)

Built as the cub3D project of the 42 curriculum, with [MiniLibX](https://github.com/42Paris/minilibx-linux).

## Resources

- [Raycasting tutorial by Lode Vandevenne](https://lodev.org/cgtutor/raycasting.html)
- [MiniLibX for Linux](https://github.com/42Paris/minilibx-linux)
