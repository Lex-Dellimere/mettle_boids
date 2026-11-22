# mettle_boids

A starling murmuration at dusk with a falcon hunting it, on the GPU, written in [Mettle](https://github.com/The-Mettle-Project/Mettle) with [Glint](https://github.com/Lex-Dellimere/Glint) (OpenGL 4.6).

Every step, compute shaders put the boids into a grid, sort them by cell and add up the positions and velocities in each cell. A boid with few neighbours steers by each of them. A boid in a crowd steers by the 27 cell sums around it and a few cell-mates, so its cost stays the same however dense the flock gets. The falcon picks a boid, dives at it and picks another, and boids near it flee. Birds are added up in a float texture and the sky shows through by exp(-total), so dense parts of the flock darken smoothly.

On an RTX 4070 laptop, 131,072 boids take about 0.3 ms a step, and 10,000,000 boids run at about 41 fps in a 1280x720 window.

## Build and run

Needs Glint checked out at `../mettle/glint` and a GPU with OpenGL 4.3 or newer.

```bash
mbuild run boids
```

```bash
mbuild run boids -- --boids 10000000
```

```bash
mbuild run boids -- --headless out.ppm
```

`--headless` runs 600 steps with no window, prints the time each pass takes and the frame time, and saves the last frame. Add `--record DIR` to also save 240 frames into `DIR`. `--seconds N` closes the window after N seconds.

On a laptop with an NVIDIA GPU behind the main one (PRIME):

```bash
__NV_PRIME_RENDER_OFFLOAD=1 __GLX_VENDOR_LIBRARY_NAME=nvidia GLINT_BACKEND=glx mbuild run boids
```

## Controls

Drag to orbit, scroll to zoom, R resets the camera, Space pauses, P turns the falcon on and off, Escape quits.

The shaders in `shaders/` reload when you save them.

## License

Apache-2.0
