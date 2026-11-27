# mettle_boids

I wrote a flock of starlings that evolves while a pack of falcons hunts it. It runs in compute shaders on the GPU, and the program around them is [Mettle](https://github.com/The-Mettle-Project/Mettle) with [Glint](https://github.com/Lex-Dellimere/Glint), my OpenGL library.

Every bird has five genes. They set how hard it keeps its distance, lines up with its neighbours and moves toward them, how early it runs from a falcon and how fast it flies. Fast birds turn worse. Falcons go after the birds with the fewest neighbours, and a caught bird comes back as a slightly changed copy of a random bird, so the genes that keep birds alive spread. Amber birds flee early and slate ones flee late, so the flock's colour shifts as it evolves.

Each step the GPU sorts the birds into a grid and adds up the positions and velocities in every cell. A bird with a few neighbours checks each one, and a bird in a crowd reads the 27 cell sums around it instead, so a packed flock costs about the same per bird as a thin one. Drawing reads the same buffers, 64 birds per instance in one draw call.

On my RTX 4070 laptop 10 million birds run at about 55 fps in a 1280x720 window.

## Build and run

You'll need the Mettle compiler, mbuild and a GPU with OpenGL 4.3 or newer. mbuild fetches Glint from the registry.

```bash
mbuild run boids
```

```bash
mbuild run boids -- --boids 10000000
```

```bash
mbuild run boids -- --headless out.ppm --steps 36000 --log 1800
```

- `--boids N` sets how many birds, 131,072 by default.
- `--falcons N` sets how many falcons, 12 by default.
- `--headless FILE` runs without a window, prints how long each pass takes and saves the last frame.
- `--steps N` sets how many steps `--headless` runs first, 600 by default.
- `--log N` prints the catches and the average genes every N steps as CSV.
- `--record DIR` also saves 240 frames into `DIR`.
- `--seconds N` closes the window after N seconds.
- `--zoom P` moves the camera in to P percent, 100 by default.

On a laptop where the NVIDIA GPU sits behind the built in one, run it with PRIME offload.

```bash
__NV_PRIME_RENDER_OFFLOAD=1 __GLX_VENDOR_LIBRARY_NAME=nvidia GLINT_BACKEND=glx mbuild run boids
```

## Controls

Drag to orbit and scroll to zoom. R resets the camera, F turns following the flock on and off, Space pauses, P turns the falcons on and off and Escape quits. The status line shows how many birds have been caught and the average of each gene.

The shaders in `shaders/` reload when you save them.

## License

Apache-2.0
