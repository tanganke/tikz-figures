# tikz-figures

一个面向论文插图的 AI Agent skill：用 TikZ 绘制神经网络架构、方法总览、计算图、注意力热力图和训练曲线，输出可编辑的 LaTeX 源码、矢量 PDF 和 PNG 预览。

包含 **15 个示例模板**、统一的 **figkit 样式库**，以及自动编译脚本。核心工作流程是：选择模板 → 调整布局 → 编译 → 查看预览 → 迭代修正。

![TikZ 模板预览](tikz-figures/previews/gallery.png)

## 特性

- **统一视觉风格**：柔和填充、同色描边、圆角模块和 Stealth 箭头，用颜色区分组件角色。
- **可复用绘图组件**：语义化模块、残差连接、梯度路径、分组面板、三维特征图和矩阵热力图。
- **适配论文与演示**：支持 Times、文档原生衬线字体和无衬线标签，可按版面调整字号与尺寸。
- **编译后检查**：要求 Agent 查看实际渲染结果，检查文字遮挡、连线交叉、边界和间距。
- **源码可维护**：优先使用相对定位，共享样式集中管理配色与组件外观。

## 作为 Skill 使用

将仓库中的 **`tikz-figures/` 子目录**放入所用 Agent 的 skills 目录，保留目录内的全部文件。Skill 的入口是 [`SKILL.md`](tikz-figures/SKILL.md)，模板、样式和构建脚本通过相对路径配套使用。

也可以让 Agent 直接读取本仓库中的 `tikz-figures/SKILL.md`，再提出绘图需求。例如：

```text
使用 tikz-figures skill，画一张 Transformer encoder–decoder 架构图。
标出残差连接和交叉注意力，使用适合双栏论文的字号，交付 tex、PDF 和 PNG。
```

```text
使用 tikz-figures skill，把我的方法画成从左到右的 pipeline：
输入图像 → 冻结编码器 → 特征融合模块（ours）→ 分类头。
突出特征融合模块，编译后检查文字和箭头是否重叠。
```

```text
使用 tikz-figures skill，修改现有 tikzpicture：统一配色和模块宽度，
让残差连接绕开模块，并使字体与论文正文一致。
```

提供模块名称、连接关系、目标宽度、论文使用的字体，以及需要强调的贡献点，可以帮助 Agent 更准确地完成绘图。

## 本地编译

### 依赖

- Bash。
- LaTeX 环境，提供 `pdflatex`；中文或系统字体场景使用 `xelatex`，脚本也支持 `lualatex`。
- 所需宏包：`standalone`、TikZ/PGF、`amsmath`、`bm`；默认 Times 字体需要 `newtxtext` 和 `newtxmath`。
- 训练曲线模板需要 `pgfplots`（模板使用 `compat=1.18`）。
- PNG 转换工具：优先使用 Poppler 的 `pdftoppm`，否则使用 ImageMagick 的 `magick`，后者需要可用的 PDF 读取支持。

### 快速开始

以下命令均在仓库根目录执行：

```bash
# 复制模板，保留原始示例
mkdir -p figures
cp tikz-figures/templates/pipeline.tex figures/method.tex

# 编辑 figures/method.tex 后编译
bash tikz-figures/scripts/build.sh figures/method.tex
```

生成 `figures/method.pdf` 和 `figures/method.png`。脚本会自动通过 `TEXINPUTS` 查找 skill 的 `styles/` 目录和源文件所在目录，因此使用此脚本时不必额外复制 `figkit.sty`。

**打开 PNG 检查布局，再交付或插入论文。** 编译成功后仍需确认文字可读、箭头走向正确、模块与分组边界没有遮挡。

### 构建选项

```bash
# 提高预览分辨率，并指定输出目录
bash tikz-figures/scripts/build.sh --dpi 300 --out figures/rendered figures/method.tex

# 中文标签：源文件中还需加载 ctex 或 xeCJK
bash tikz-figures/scripts/build.sh --engine xelatex figures/method.tex

# 批量编译全部模板
bash tikz-figures/scripts/build.sh --out figures/gallery tikz-figures/templates/*.tex
```

| 参数 | 默认值 | 说明 |
| --- | --- | --- |
| `--engine` | `pdflatex` | LaTeX 编译引擎，可选 `pdflatex`、`xelatex`、`lualatex` |
| `--dpi` | `200` | PNG 预览分辨率 |
| `--out` | 源文件所在目录 | PDF 和 PNG 的输出目录 |

脚本支持一次传入多个 `.tex` 文件，输出选定的错误与警告；LaTeX 编译失败时，会显示保留的日志路径以便排查。

## 模板目录

每个模板都有对应的 [PNG 预览](tikz-figures/previews/)。

| 模板 | 内容 |
| --- | --- |
| [transformer.tex](tikz-figures/templates/transformer.tex) | Encoder–decoder Transformer、残差与交叉注意力 |
| [attention.tex](tikz-figures/templates/attention.tex) | 缩放点积注意力 |
| [multihead_attention.tex](tikz-figures/templates/multihead_attention.tex) | 多头注意力与模块堆叠 |
| [looped_transformer.tex](tikz-figures/templates/looped_transformer.tex) | 循环 / 权重共享 Transformer 的折叠与展开视图 |
| [mlp.tex](tikz-figures/templates/mlp.tex) | 多层感知机与全连接层 |
| [cnn.tex](tikz-figures/templates/cnn.tex) | 三维特征图、卷积核与分类头 |
| [lstm.tex](tikz-figures/templates/lstm.tex) | LSTM 单元与状态传递 |
| [rnn_unrolled.tex](tikz-figures/templates/rnn_unrolled.tex) | RNN 展开与时间反向传播 |
| [gnn.tex](tikz-figures/templates/gnn.tex) | 图神经网络消息传递 |
| [vae.tex](tikz-figures/templates/vae.tex) | VAE、重参数化与损失连接 |
| [diffusion.tex](tikz-figures/templates/diffusion.tex) | DDPM 前向加噪与反向去噪 |
| [comp_graph.tex](tikz-figures/templates/comp_graph.tex) | 计算图、前向数值与反向梯度 |
| [pipeline.tex](tikz-figures/templates/pipeline.tex) | 方法总览、阶段面板与贡献模块 |
| [attention_map.tex](tikz-figures/templates/attention_map.tex) | 注意力热力图与色条 |
| [plot_curves.tex](tikz-figures/templates/plot_curves.tex) | 训练曲线与标准差阴影带 |

## 在论文中使用

最直接的方式是插入生成的 PDF，在论文导言区加载 `graphicx`：

```latex
\usepackage{graphicx}
```

在正文中插图：

```latex
\begin{figure}[t]
  \centering
  \includegraphics[width=\columnwidth]{figures/method.pdf}
  \caption{Overview of the proposed method.}
  \label{fig:method}
\end{figure}
```

如果需要直接嵌入 TikZ，将 `figkit.sty` 复制到论文可查找的位置，在导言区加载 `\usepackage{figkit}`，再 `\input` 仅包含 `tikzpicture` 的文件。不要直接输入带有 `\documentclass` 和 `document` 环境的完整 standalone 模板。

独立编译或分享源码时，也应附上 `figkit.sty`。

### 字体与配色

```latex
\usepackage{figkit}        % standalone 下使用 Times；嵌入论文时保留论文字体
% \usepackage[serif]{figkit} % 保留文档现有字体，例如 Computer Modern
% \usepackage[sans]{figkit}  % 无衬线模块标签，适合幻灯片

\renewcommand{\fkfont}{\footnotesize}
\tikzset{attn/.style={fk/block=orange}}
```

样式库提供 `emb`、`attn`、`norm`、`ffn`、`linear`、`softmax`、`conv`、`loss` 和 `data` 等语义化样式。建议在整篇论文中保持组件与颜色的对应关系一致，并按最终印刷尺寸设计，避免缩放后文字过小。

完整组件说明见 [SKILL.md](tikz-figures/SKILL.md)，定位、连线与常见编译问题见 [patterns.md](tikz-figures/references/patterns.md)。

## 仓库结构

```text
.
├── README.md
└── tikz-figures/
    ├── SKILL.md              # Agent 工作流程与绘图规范
    ├── styles/figkit.sty     # 共享 TikZ 样式与绘图宏
    ├── templates/            # 15 个 LaTeX 模板
    ├── previews/             # 模板预览与总览图
    ├── scripts/build.sh      # PDF / PNG 构建脚本
    └── references/patterns.md # 布局技巧与常见问题
```

## 致谢

架构示例的覆盖范围参考 Fraser Love 的 NNTikZ；配色与相对定位风格参考 Miltos Kofinas 的 “TikZ Is All You Need” 教程。所有代码均为适配 figkit 样式而重新编写。
