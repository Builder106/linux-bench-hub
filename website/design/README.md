# Design assets

These files produce the benchmark tiles and the lattice behind them. The page
renders benchmark values as HTML.

## Blender: `blender/comb_tiles.py`

Renders the comb's hex tiles, flat-top prisms seen straight down with an
orthographic camera so each image is exactly W x 0.866W and lines up with the
CSS hex clip.

```bash
/Applications/Blender.app/Contents/MacOS/Blender -b --factory-startup -P design/blender/comb_tiles.py -- <out dir>
```

Render with Blender on macOS. Copy `tile-{dark,alt,head,lit,kernel}.webp`
into `public/comb/`.

| Tile | Used for |
|---|---|
| `tile-dark` | test cells |
| `tile-alt` | alternate test rows, so each zigzag row reads as one band |
| `tile-head` | distro head cells |
| `tile-lit` | the best result in a row (ruby rim) |
| `tile-kernel` | the kernel cell, a cut ruby |

## Glaxnimate: `glaxnimate/comb-lattice.svg`

The lattice includes every comb cell and two fading rings. Each cell is 100
units wide. The top-left corner of cell (column 0, row 0) is at
(150, 216.51), which `_comb_lattice.html.erb` and the `.comb-lattice` CSS use
to align it. Every path carries `pathLength="1"` and `data-ring` (0 comb cell,
1 and 2 ghost rings) for the GSAP draw-on.
