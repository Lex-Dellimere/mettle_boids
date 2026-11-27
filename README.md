# mettle_boids

A flock of starlings that evolves under a pack of falcons, on the GPU, written in [Mettle](https://github.com/The-Mettle-Project/Mettle) with [Glint](https://github.com/Lex-Dellimere/Glint) (OpenGL 4.6).

Each bird carries five genes: how strongly it keeps its distance, matches its neighbours' heading and moves toward their middle, how early it flees a falcon, and how fast it flies. Fast birds turn worse. Falcons pick stragglers, the birds with the fewest others around them, and catch every bird they pass close to. A caught bird comes back as a copy of a random bird with its genes changed a little, so the flock's genes drift toward whatever survives. Birds are coloured by the fear gene, slate for late and amber for early, so the flock's colour shifts as it evolves.

Every step, compute shaders put the birds into a grid, sort them by cell and add up the positions and velocities in each cell. A bird with few neighbours steers by each of them. A bird in a crowd steers by the 27 cell sums around it and a few cell-mates, so its cost stays the same however dense the flock gets.

The birds draw straight from the simulation buffers with one instanced draw call, 64 birds to an instance. Each bird is 4 corners and 2 flat shaded triangles, and only the two wing tips work out light and fog.

On an RTX 4070 laptop, 131,072 birds take about 0.3 ms a step. 10,000,000 birds take about 11 ms a step and 4.5 ms to draw, and run at about 55 fps in a 1280x720 window.

## Build and run

Needs the Mettle compiler, mbuild and a GPU with OpenGL 4.3 or newer. mbuild fetches Glint from the registry.

```bash
mbuild run boids
```

```bash
mbuild run boids -- --boids 10000000
```

```bash
mbuild run boids -- --headless out.ppm --steps 36000 --log 1800
```

- `--boids N` sets the number of birds, 131,072 by default.
- `--falcons N` sets the number of falcons, 12 by default.
- `--headless FILE` runs with no window, prints the time each pass takes and the frame time, and saves the last frame.
- `--steps N` sets how many steps `--headless` runs first, 600 by default.
- `--log N` makes `--headless` print the catches and the average genes every N steps, as CSV.
- `--record DIR` makes `--headless` also save 240 frames into `DIR`.
- `--seconds N` closes the window after N seconds.

On a laptop with an NVIDIA GPU behind the main one (PRIME):

```bash
__NV_PRIME_RENDER_OFFLOAD=1 __GLX_VENDOR_LIBRARY_NAME=nvidia GLINT_BACKEND=glx mbuild run boids
```

## Controls

Drag to orbit, scroll to zoom, R resets the camera, F stops or starts following the flock, Space pauses, P turns the falcons on and off, Escape quits. The status line shows the birds caught so far and the average of each gene.

The shaders in `shaders/` reload when you save them.

## License

Apache-2.0
