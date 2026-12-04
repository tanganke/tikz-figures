---
name: tikz-figures
description: Draw publication-quality TikZ figures (neural network architectures, method overviews, computation graphs, attention maps, training curves, block diagrams) in a modern colour-coded style, then compile and look at the result before handing it over. Use when the user asks for a TikZ/PGF figure, a LaTeX diagram, a model architecture drawing, or to restyle or fix an existing tikzpicture.
---

# TikZ figures

A style kit (`styles/figkit.sty`), fifteen compiled templates (`templates/`), and a build script that compiles to PDF + PNG so you can see what you drew. TikZ is not WYSIWYG: **never hand over a figure you have not compiled and looked at.**

## Workflow

1. **Pick the closest template** from the table below and copy it next to the user's document (with `styles/figkit.sty`). Starting from a template is faster and more consistent than a blank page. If nothing is close, start from `pipeline.tex` (stages + panels) or `attention.tex` (vertical chain).
2. **Sketch the layout in words first**: what flows where (left→right for pipelines, bottom→top for layer stacks), which nodes align on a row/column, which things group together, which one component is the paper's contribution.
3. **Write it relatively**: place nodes with `positioning` (`right=of a`, `above=8mm of b`), align with `(a |- b)` / `(a -| b)`, compute midpoints with `($(a)!0.5!(b)$)`. Absolute coordinates only for fixed internal layouts (an LSTM cell) and generated grids.
4. **Build and look**:
   ```bash
   scripts/build.sh fig.tex                  # fig.pdf + fig.png next to fig.tex
   scripts/build.sh --engine xelatex fig.tex # CJK labels / system fonts
   ```
   The script prints only errors and warnings worth acting on (`Missing character … nullfont` = a stray `;` or text outside a node; `Overfull hbox` inside a node = text wider than the box). Then **open the PNG** and check the list under "Look for" below. Iterate until clean; two or three rounds is normal.
5. **Deliver** the `.tex` (and `figkit.sty` if used), plus the PDF. To include in a paper: `\includegraphics{fig.pdf}`, or `\usepackage{figkit}` in the preamble and `\input` the `tikzpicture` body.

### Look for (every time, in the PNG)
- Text touching or crossing a line, an arrowhead, or another label.
- Arrows that end inside a node, start from the wrong side, or pass behind a block.
- Two branch points (`fk/dot`) at the same height on one line; Q/K/V-style fan-ins merging with a residual branch.
- Group/panel borders cutting through an arrow or a label; `N×` labels drifting far from their group.
- Uneven spacing: siblings that should share a row/column or a width but don't (`minimum width` on the whole column fixes most of it).
- Colour carrying no meaning, or the same hue used for two different roles.

## Style rules (what makes it look current rather than 2010)

- **Colour encodes role, consistently.** Soft fill + saturated outline of the same hue (`fk/block=<hue>`). One hue per kind of component across the whole paper: in the templates embeddings are red, attention orange, normalisation yellow, feed-forward blue, linear purple, softmax/output green, conv teal, data gray. Use the semantic aliases (`attn`, `ffn`, …) so a recolour is one line.
- **Eight hues max** (`blue orange green red purple yellow teal gray`, each with `<hue>Fill`, `<hue>Line`, `<hue>Text`). They survive greyscale and common colour-vision deficiency; do not invent ad-hoc `red!30` mixes.
- **All text is `fkInk`** (near black), including small labels and captions: grey text is hard to read in print and on projectors. `fkMuted` is for secondary *strokes* only (residual paths, braces, axis lines) and `fkFaint` for faint structure (dense edges, grid, panel borders). Coloured text (`<hue>Text`) only where the colour itself carries meaning, e.g. gradient values in red.
- **Labels sit inside their panel with padding**: a title anchored at a panel corner needs an offset (`($(p.north west)+(2.5mm,-2mm)$)`), never the bare corner.
- **One line weight** (0.8pt) for everything; heavier (1.2–1.4pt) only to emphasise *one* thing (the novel module, the cell-state highway).
- **Rounded corners** (3pt blocks, 6pt groups), Stealth arrowheads, round caps and joins — all set by the `fk` style.
- **Fonts match the paper.** The default `times` option sets Times text and maths (newtx) in standalone figures, which matches IEEE, ACM, NeurIPS, ICML, ACL and most other venues. Inside a paper (`\usepackage{figkit}` in the paper's preamble) figkit leaves fonts alone, so the figure uses the paper's own font. Use `[serif]` for a Computer Modern paper (standard `article`, many theses) and `[sans]` for slides and posters. Never mix a sans-serif figure into a Times paper.
- **Group with tinted panels** behind content (`on background layer`, `fk/group` or `fk/tint=<hue>`), titled with `fk/title`, instead of heavy black frames.
- **Emphasise the contribution**: thicker outline, bold label, "(ours)", or a tinted panel — on one component only.
- **Orthogonal routing** (`-|`, `|-`, `rounded corners=4pt`) for block diagrams; curves (`to[bend left]`) only for feedback, gradients, messages.
- **Residual/skip paths in `fk/skip`** (muted), gradients in `fk/grad` (red dashed), dense fan-in edges in `fk/weak` (faint, drawn on the background layer).
- Pastel fills ≥ the `Fill` level; never put dark text on `Line`-coloured fill.

## figkit catalogue

Load: `\documentclass[tikz,border=4pt]{standalone}` + `\usepackage{figkit}`; start each picture with `\begin{tikzpicture}[fk]`.

| Key / macro | Use |
| --- | --- |
| `fk` | picture defaults: arrows, line width, ink colour, node distance 6mm/8mm |
| `fk/block=<hue>` | rounded component box (`fk/flat=<hue>` without outline) |
| `emb attn norm ffn linear softmax conv loss data` | semantic block aliases |
| `fk/encoder=<hue>`, `fk/decoder=<hue>` | trapezium narrowing towards / widening from a latent code |
| `fk/stacked=<hue>` | box with ghost copies behind it ("h heads", "N layers") |
| `fk/op` | small circle operator (`$+$`, `$\times$`, `$\oplus$`) |
| `fk/neuron=<hue>` | neuron / graph node |
| `fk/var`, `fk/io` | plain math label; rounded input/output pill |
| `fk/arrow`, `fk/link` | edge with / without head (orthogonal-friendly rounded corners) |
| `fk/skip`, `fk/grad`, `fk/weak` | residual path; gradient (red dashed); faint dense edge |
| `fk/dot` | branch-point dot where a line splits |
| `fk/group`, `fk/group dashed`, `fk/tint=<hue>` | background panels, use with `fit=` |
| `fk/label`, `fk/title`, `fk/brace` | small muted text; panel title; calligraphic brace |
| `\fkcuboid[<hue>]{x,y}{w}{h}{d}{name}` | 3-D feature map; anchors `name-in/out/top/front/bottom` |
| `\fkmatrix[<hue>]{x,y}{rows}{cols}{cell}{name}` + `\fkcell{name-i-j}{hue}{0..100}` | heat maps, token grids |
| `\fkfont`, `\fklabelfont` | fonts for blocks and labels (`\renewcommand` to change) |

Change a block width for one picture without touching others: `\begin{tikzpicture}[fk, fk/block/.append style={minimum width=26mm}]`.

## Templates (`templates/`, rendered in `previews/`)

| File | Shows | Pattern worth copying |
| --- | --- | --- |
| `transformer.tex` | encoder–decoder Transformer | column with `above=of`, residuals via a `\fkres` macro, Q/K/V fan-in macro, `N×` groups, cross-attention routing |
| `attention.tex` | scaled dot-product attention | side input aligned under a block with `(vx \|- q)`, optional (dashed) step |
| `multihead_attention.tex` | multi-head attention | `fk/stacked`, `\foreach` over inputs, brace label |
| `mlp.tex` | fully connected net | layers from a size list, dense edges on background, one annotated weight |
| `lstm.tex` | LSTM cell | fixed internal layout, input bus with branch dots, highlighted cell-state path |
| `rnn_unrolled.tex` | RNN folded = unrolled, BPTT | self-loop, `\foreach … remember=`, curved gradient arrows |
| `cnn.tex` | CNN feature maps → head | `\fkcuboid`, captions on a common baseline, kernel/receptive field |
| `comp_graph.tex` | computation graph + backprop | forward values on edges, gradients as bent dashed arrows, legend via `\matrix` |
| `pipeline.tex` | method overview ("Figure 1") | titled stage panels, token rows, emphasised novel module, frozen (dashed) module, loss |
| `gnn.tex` | message passing | polar placement, edges on background, per-edge labels, equation panel |
| `attention_map.tex` | attention heat map | `\fkmatrix` + data-driven `\fkcell`, rotated tick labels, colour bar |
| `diffusion.tex` | DDPM forward / reverse process | procedurally generated noisy thumbnails (seeded, reproducible), reverse arrows above and forward below, denoiser feeding one step |
| `vae.tex` | VAE with reparameterisation | `fk/encoder`/`fk/decoder` trapezia, μ/σ branch, ⊙ and + ops with an external noise input, KL and reconstruction losses as dashed links |
| `looped_transformer.tex` | looped / weight-tied Transformer | folded view with a recurrence arrow and input injection, unrolled view of identical blocks, ellipsis step, brace for shared weights |
| `plot_curves.tex` | training curves (pgfplots) | palette cycle list, light grid, ±std band with `fill between` |

See `references/patterns.md` for routing recipes and the pitfalls that cost the most compile rounds.

## Adapting for the user's paper

- Match the paper: check its class and preamble for the font (`times`, `newtx`, `mathptmx` → default; nothing → `[serif]`); set `\fkfont` to `\footnotesize` for two-column figures; keep the hue-to-role mapping identical across all figures in one paper.
- Final width: design at the size it will print (`\columnwidth` ≈ 8.5 cm for two-column, ≈ 17.5 cm full width) rather than scaling a large picture down, which shrinks text below 6pt. If it must scale, use `\resizebox` only on the PDF and check text stays ≥ 6pt.
- CJK labels: `\usepackage{ctex}` (or `xeCJK`) and build with `--engine xelatex`.
- Dark slides: redefine `fkInk`/`fkPanel` (`\definecolor{fkInk}{HTML}{E8EAF0}` …) rather than editing every picture.

## Credits

Coverage of architectures follows NNTikZ (Fraser Love, MIT); the colour-coded, relatively-positioned Transformer/MLP style follows Miltos Kofinas' "TikZ Is All You Need" tutorial. All code here is rewritten for the figkit style.
