# Patterns and pitfalls

Recipes that recur across figures, then the mistakes that cost the most compile rounds. Every snippet assumes `\usepackage{figkit}` and `\begin{tikzpicture}[fk]`.

## Placement

```latex
\node[ffn] (a) {A};
\node[attn, right=of a] (b) {B};               % default gap (node distance)
\node[attn, above=8mm of b] (c) {C};           % explicit gap, edge to edge
\node[attn, right=of $(a)!0.5!(b)$] (d) {D};   % relative to a midpoint
\node (e) at (a |- c) {E};                     % x of a, y of c
\coordinate (m) at ($(a.east)!0.5!(b.west)$);  % midpoint between borders
\node[right=2mm of a.north east, anchor=south west] {note};
```

`above=of x` measures from x's border, so mixed block heights still get equal gaps. A whole column of blocks with the same width: `fk/block/.append style={minimum width=26mm}` on the picture.

## Orthogonal routing

```latex
\draw[fk/arrow] (a) -| (b);                       % horizontal then vertical
\draw[fk/arrow] (a) |- (b);                       % vertical then horizontal
\draw[fk/arrow] (a.north) -- ++(0,4mm) -| (b.south);  % up, across, up
\draw[fk/arrow] (a.east) -- ++(5mm,0) |- (b.east);    % around the right side
```

Enter a block at a fraction of its edge: `($(b.south west)!0.25!(b.south east)$)`.

## Branch points, residuals, fan-in

```latex
\coordinate (s) at ($(x.north)!0.3!(blk.south)$);   % branch low on the segment
\node[fk/dot] at (s) {};
\draw[fk/skip] (s) -- ++(-16mm,0) |- (addnorm);     % residual around the block
```

Put different branches at **different heights** of the segment (e.g. residual at 0.25, Q/K/V split at 0.6); two dots at one height read as one junction.

## Groups and panels

```latex
\begin{scope}[on background layer]
  \node[fk/group, fit={(a)(b)($(a.west)+(-15mm,0)$)},
        label={[fk/label, font=\fkfont]left:$N\times$}] {};
  \node[fk/tint=orange, fit=(c), label={[fk/title]above:Fusion}] {};
\end{scope}
```

Brace the `fit` list when it contains `$…$` coordinates with commas, or pgfkeys splits it.

## Repetition

```latex
\foreach \n [count=\i] in {V,K,Q} {
  \node[fk/var] (in\i) at (\i*24mm,0) {$\n$};
  \node[linear, above=of in\i] (lin\i) {Linear};
  \draw[fk/arrow] (in\i) -- (lin\i);
}
% chain with the previous element
\foreach \t [count=\k, remember=\k as \prev (initially 0)] in {1,2,3} { ... }
```

## Pitfalls

| Symptom | Cause | Fix |
| --- | --- | --- |
| `Missing character: There is no ; in font nullfont` | a stray `;` after a macro that already ends its path, or text outside a node | delete the `;`; build.sh shows this warning |
| `I do not know the key '/tikz/pos=0.3, right'` | several keys stored in one `\foreach` variable are passed as one key | write the draws out, or use `\edef` + `\expandafter`; one key per variable is fine |
| `Missing number, treated as zero` at the end of a `\foreach` | `\ifnum` inside a key (`right=\ifnum…\fi of x`) or `right=\gap{} of x` | decide before the node (`\ifnum\i=3 \def\gap{14mm}\else\def\gap{9mm}\fi`) and pass `node distance=\gap, right=of x` |
| `Argument of \pgfkeys@@normal has an extra }` | comma inside `fit=(…)($(a)+(1,0)$)` | `fit={(…)($(a)+(1,0)$)}` |
| `N×`/labels far from their group | a picture-wide `every node/.style={minimum width=…}` also widened label nodes | set widths on `fk/block` instead of `every node` |
| arrow crosses a block | a straight segment between two nodes runs through a third | route around with `-\|`/`\|-` and an offset coordinate |
| elbow from a node goes the wrong way | `(a) \|- ++(0,4mm) -\| (b)`: the relative target makes the first elbow degenerate | `(a.north) -- ++(0,4mm) -\| (b)` |
| arrowheads look blobby | `->` with default arrows or `-latex` | `fk` sets Stealth; do not override per path |
| colours differ between figures | ad-hoc `blue!20` | only `<hue>Fill/Line/Text` from figkit |
| figure text tiny in the paper | drawn large, scaled with `\resizebox` | draw at print width, adjust `\fkfont` |
| CJK text missing | pdflatex | `\usepackage{ctex}`, `--engine xelatex` |
| `shadows` keys unknown | library not loaded | figkit loads it; for plain TikZ add `\usetikzlibrary{shadows}` |
