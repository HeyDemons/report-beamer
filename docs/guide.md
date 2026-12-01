# GroupReport 使用指南

report-beamer 的完整参考：安装、全部选项、字体与中文排版、颜色、结构页、报告用宏、引用、示例、测试与发布。项目简介和快速上手见 [README](../README.md)；同样的内容也有一份用本主题排版的幻灯片手册（`make manual`，或从 [Releases](https://github.com/HeyDemons/report-beamer/releases/latest) 下载 `manual.pdf`）。

![template.tex 的 12 页](preview.png)

## 快速开始

1. 在 GitHub 上点 **Use this template** 新建一个仓库，或直接 `git clone`。
2. `make` 编译 `template.tex`，输出 `build/template.pdf`。

需要 XeLaTeX 和较新的 TeX Live（本仓库在 TeX Live 2026 上测试；数学字体 Lete Sans Math 是较新收录的包，旧版 TeX Live 没有时，数学字体回退到 Latin Modern Math 并给出警告）。TeX Live 完整安装已包含全部依赖。精简安装时，除了 beamer、ctex、pgf、booktabs 这些常用宏包，还要补装主题额外用到的这些（xsavebox 依赖的 pdfbase 在 media9 包里；mwe 只有模板和示例的占位图用到；最后一行只在用 biblatex 时需要）：

```sh
tlmgr install njuvisual xsavebox media9 appendixnumberbeamer truncate unicode-math \
  lete-sans-math sourcesans sourcecodepro fandol tex-gyre tex-gyre-math mwe
tlmgr install biblatex biber biblatex-gb7714-2015
```

校徽和校名由 njuvisual 在编译时绘制。每种素材只画一次，存成 PDF 对象（xsavebox）后在各页重复引用，所以每页都显示校徽，也只增加很少的编译时间和 PDF 体积。

不用 make 时，`latexmk template.tex` 即可（`.latexmkrc` 已指定 XeLaTeX），latexmk 会自动编译到稳定，用 biblatex 时也会自动运行 biber。单独运行 `xelatex` 时需要编译两遍：第一遍右下角的总页数还不对，末尾还会多出一页 “Temporary page!”，第二遍就正常了。

完整的说明见使用手册：`make manual` 输出 `build/manual.pdf`（源文件 `docs/manual.tex`，本身就是用这个主题排版的幻灯片）。

### Overleaf

1. 本地运行 `make dist`，得到 `build/report-beamer-v2.0.1.zip`，里面是五个 `.sty`、`template.tex`、`examples/`、README、CHANGELOG、使用指南（`docs/guide.md`）及其图片、LICENSE 和 `.latexmkrc`。
2. Overleaf 上 New Project → Upload Project，选这个 zip。
3. Menu → Compiler 选 XeLaTeX，Main document 选 `template.tex`。示例要和 `refs.bib` 一起移到项目根目录（与五个 `.sty` 同一目录）再编译。
4. **字体**：TeX Live（Overleaf 用的也是它）没有完整的霞鹜文楷：它的 lxgw-fonts 包只有霞鹜文楷 GB Lite 的常规体，没有 Medium，粗体只能程序加粗，所以主题不用它，中文会回退到 TeX Live 自带的 FandolKai（同样没有粗体字重，粗体是程序加粗的）。从 <https://github.com/lxgw/LxgwWenKai/releases> 下载 `LXGWWenKai-Regular.ttf` 和 `LXGWWenKai-Medium.ttf`，上传到项目根目录（与 `.tex` 同一目录），主题会按文件名找到它们。此时中文强调（`\emph`）用 FandolHei，中文标点用 FandolKai（见“中文排版”）。日志（Logs and output files → Raw logs）里应出现：
   ```
   Package beamerfontthemeGroupReport Info: CJK: LXGWWenKai-Regular.ttf (bold LXGWWenKai-Medium.ttf; emphasis FandolHei-Regular.otf, bold FandolHei-Bold.otf)
   ```
5. **校徽**：如果 Overleaf 所用的 TeX Live 包含 njuvisual 和 xsavebox，校徽和校名会和本地一样显示；如果没有，主题会给出警告并照常编译，只是不画校徽（可以上传一个校徽图片文件，用 `\setreportlogo{文件}` 显示它）。

上面按文件名查找字体的做法在本地用 TeX Live 字体模拟过（主题的测试钩子 `\GroupReportTestFallback`），没有在 Overleaf 上实际跑过。

## 新建一份报告

1. 复制 `template.tex` 为 `main.tex`，逐页替换内容；用不到的版式直接删掉。答辩、开题、中期检查和英文报告可以从 `examples/` 里对应的文件开始。
2. 论文图表放进 `assets/`，用 `\includegraphics` 引用，图下用 `\figsource{来源：…}` 写来源。建议从原论文 PDF 裁成矢量 PDF，例如：
   ```sh
   pdfseparate -f 9 -l 9 paper.pdf page9.pdf
   pdfcrop --bbox "104 498 509 646" page9.pdf assets/paper-table-3.pdf
   ```
3. `make DECK=main` 编译，输出 `build/main.pdf`。

在别的目录写报告时，把全部五个 `beamer*GroupReport.sty` 复制过去（或把本仓库目录加入 `TEXINPUTS`）。

## 文件结构

| 文件 | 用途 |
| --- | --- |
| `beamerthemeGroupReport.sty` | 主题入口：选项、下表中的报告用宏、`\figsource` / `\slidecite` / `\printslidebibliography`、表格列类型、TikZ 样式 |
| `beamercolorthemeGroupReport.sty` | 选项取值检查、颜色（含 `contrast=high` 的配色）、图表配色、VI 素材宏（`\reportemblem` 等） |
| `beamerfontthemeGroupReport.sty` | 正文字体、数学字体、中文强调与标点、字号 |
| `beamerouterthemeGroupReport.sty` | 校徽、页面标题与紫线、页脚、进度条，封面、章节页、结束页、强调页，讲稿页 |
| `beamerinnerthemeGroupReport.sty` | 列表、block、定理与证明、图表标题、目录、参考文献（含 biblatex）、脚注、代码，overlay 的浅色预览 |
| `template.tex` | 12 页示例，覆盖常用版式，图片用 mwe 宏包的占位图 |
| `examples/` | 四份示例：`defense.tex`（学位论文答辩）、`proposal.tex`（开题报告）、`midterm.tex`（中期检查）、`english.tex`（英文学术报告），以及它们共用的 `refs.bib` |
| `docs/manual.tex` | 使用手册（用本主题排版的幻灯片），`make manual` 输出 `build/manual.pdf` |
| `docs/guide.md` | 本指南 |
| `docs/preview.png`、`docs/images/` | 预览图：`template.tex` 的 12 页；README 中的效果图（由示例 PDF 生成） |
| `tests/` | `check.sh` 回归测试脚本；`stress.tex` 覆盖常用结构与主题的全部接口；`edge.tex` 边界情况；`biblatex.tex` + `refs.bib` 测试 biblatex 支持；`progress41.tex` 长报告的进度条；`notespages.tex` 讲稿页 |
| `scripts/package.sh` | `make dist` 和 `make ctan` 调用的打包脚本 |
| `scripts/biber-shim.sh` | macOS 上 biber 不能启动时，做一份本机架构的副本（Makefile、打包脚本和测试脚本共用） |
| `.github/workflows/build.yml` | GitHub Actions：编译、测试、上传 PDF，打标签时发布 Release |
| `CHANGELOG.md` | 更新日志 |
| `assets/` | 论文图表（v1 用 `make logo` 下载的校徽若还在，已不再使用，git 也会忽略它） |
| `Makefile` | 见下文“Makefile” |
| `.latexmkrc` | 让 `latexmk` 默认使用 XeLaTeX |

## 主题选项

写在 `\usetheme` 的方括号里，逗号分隔，例如 `\usetheme[font=serif,footline=info]{GroupReport}`。不区分大小写；写错的值会给出警告并改用默认值。

| 选项 | 取值（第一个为默认） | 作用 |
| --- | --- | --- |
| `font` | `sans` \| `serif` | 西文字体。`sans`：Source Sans 3；`serif`：v1 的 Times New Roman |
| `cjk` | `auto` \| `kai` \| `hei` \| `song` | 中文字体。`auto`：`font=sans` 时为霞鹜文楷，`font=serif` 时为宋体；`kai` 霞鹜文楷，`hei` 思源黑体，`song` 宋体 |
| `math` | `auto` \| `default` | `auto`：用 unicode-math，数学字体与正文一致；`default`：不加载 unicode-math，沿用 beamer 的数学字体 |
| `lang` | `zh` \| `en` | 定理、图表名称（定理 / Theorem，图 / Figure）、结束页默认文字、封面校名（南京大学书法字 / NANJING UNIVERSITY）、`\figsource[key]` 自动加的“来源：/ Source:”、参考文献页标题 |
| `sectionpage` | `false` \| `true` | `true`：每个 `\section` 前自动插入一页章节页 |
| `footline` | `number` \| `info` \| `none` | 右下角页码 `n / N` \| 左侧再加“作者 · 短标题” \| 不显示 |
| `logo` | `emblem` \| `none` | 左上角校徽，以及封面、结束页的校徽校名和水印；`none` 全部不画 |
| `department` | `none` \| `cs` \| `software` \| `ai` \| `dii` \| `eng` \| `physics` \| `chem` | 封面和结束页的“校徽 \| 南京大学”之后再加院系标志 |
| `progress` | `none` \| `bar` | 标题紫线下方的细进度条 |
| `covered` | `invisible` \| `transparent` | `\pause` 之后尚未出现的内容：隐藏（beamer 默认）\| 浅色预览 |
| `notes` | `hide` \| `show` \| `right` | `\note` 讲稿：不输出 \| 每页之后加一页讲稿 \| 放在双倍宽页面的右半边（配合 pdfpc 等演讲工具） |
| `contrast` | `normal` \| `high` | `high`：文字和线条更深、block 色条更粗、不画水印，适合褪色的投影仪 |

`sectionpage` 默认关闭，因为论文报告用 `\papertitle` 页作分隔，`\section` 只用来生成目录和 PDF 书签。新选项的细节见下文“院系标志”“进度条、overlay 与讲稿”和“高对比度”。

## 字体

西文字体和中文字体分开选：`font=` 管西文，`cjk=` 管中文。默认 `font=sans`、`cjk=auto`，即 Source Sans 3 + 霞鹜文楷；`font=serif` 时 `cjk=auto` 取宋体，与 v1 相同。

| `cjk=` | 中文字体，依次尝试 | 强调（`\emph`） | 中文等宽 |
| --- | --- | --- | --- |
| `kai`（`font=sans` 的默认） | 霞鹜文楷 GB LXGW WenKai GB → 霞鹜文楷 LXGW WenKai → 字体文件 `LXGWWenKai-Regular.ttf` + `LXGWWenKai-Medium.ttf` → 楷体 Kaiti SC → FandolKai（TeX Live 自带） | 细一级的黑体：Source Han Sans SC Normal → Noto Sans CJK SC DemiLight → PingFang SC Light → FandolHei | 霞鹜文楷等宽 LXGW WenKai Mono |
| `hei` | 思源黑体 Source Han Sans SC → Noto Sans CJK SC → 苹方 PingFang SC → FandolHei | 楷体（同 `kai` 的顺序） | 更纱黑体 Sarasa Mono SC |
| `song`（`font=serif` 的默认） | 宋体 Songti SC → 思源宋体 Source Han Serif SC → Noto Serif CJK SC → FandolSong | 楷体 | 所选宋体本身（同 v1） |

| `font=` | 西文 | 西文等宽 |
| --- | --- | --- |
| `sans`（默认） | Source Sans 3（TeX Live 自带；缺失时用 TeX Gyre Heros） | Source Code Pro（TeX Live 自带） |
| `serif` | Times New Roman → TeX Gyre Termes（同 v1） | Latin Modern Mono（同 v1） |

中文字体只有在常规体和真正的粗体都装了时才会选用，所以粗体中文不会是程序加粗的假粗体。霞鹜文楷没有 Bold，用它最粗的 Medium 当粗体；只有最后的 FandolKai 没有粗体字重，此时粗体是程序加粗的。字体文件 `LXGWWenKai-*.ttf` 按文件名在报告所在目录和 TeX 目录树中查找（不查系统字体目录），所以把这两个文件放在报告旁边就能用，Overleaf 上也是如此。中文等宽字体没装时，用所选的中文字体代替，再不行用 FandolFang。西文粗体的字重随中文走：配思源黑体、Noto Sans CJK 和 FandolHei 时用 Source Sans 3 Bold，配霞鹜文楷、苹方、楷体、宋体时用 Semibold，使两者笔画粗细一致。

实际选中了哪款字体，可以在 `.log` 里搜 `Package beamerfontthemeGroupReport Info` 查看。默认选项在本仓库的测试机上是：

```
Package beamerfontthemeGroupReport Info: Latin: Source Sans 3 (bold = Semibold)
Package beamerfontthemeGroupReport Info: CJK: LXGW WenKai (bold LXGW WenKai Medium; emphasis Source Han Sans SC Normal, bold Source Han Sans SC Medium)
Package beamerfontthemeGroupReport Info: CJK punctuation: CCT, glyphs from Source Han Sans SC Normal
Package beamerfontthemeGroupReport Info: CJK mono: LXGW WenKai Mono (bold LXGW WenKai Mono Medium)
```

本仓库的预览图在 macOS 上用霞鹜文楷 v1.530（Regular + Medium）和 Source Sans 3 渲染。

### 安装中文字体

没装列表里的字体时，主题会回退到 TeX Live 自带的 Fandol 字体，都能正常编译，只是字形和预览图不同。主题按字体名查找，常规体和粗体都要装：

- **霞鹜文楷**：从 <https://github.com/lxgw/LxgwWenKai/releases> 下载 `LXGWWenKai-Regular.ttf` 和 `LXGWWenKai-Medium.ttf`（字体名 `LXGW WenKai` / `LXGW WenKai Medium`），想让代码里的中文注释也用文楷，再装 `LXGWWenKaiMono-Regular.ttf` 和 `LXGWWenKaiMono-Medium.ttf`。字形完全按中国大陆规范的 GB 版在 <https://github.com/lxgw/LxgwWenkaiGB/releases>（`LXGW WenKai GB` / `LXGW WenKai GB Medium`），装了会优先使用。只装 Regular 不装 Medium 时，主题会跳过文楷，改用楷体。不想安装时，把两个 `.ttf` 文件放在报告旁边即可（见上文）。
- **思源黑体**（`cjk=hei`，也是文楷正文的强调字体）：从 Adobe 的 GitHub 发布页 <https://github.com/adobe-fonts/source-han-sans/releases> 下载简体中文（SC）的静态 OTF，文件名形如 `SourceHanSansSC-Regular.otf`。`cjk=hei` 至少要 Regular 和 Bold；文楷正文的强调用 Normal 和 Medium。名字不同的版本（`Source Han Sans CN` 子集、可变字体 VF 版本）不在查找列表里。
- **Noto Sans CJK SC**（`cjk=hei`）：与思源黑体是同一套字形，只是名字不同。macOS 上可以用 Homebrew：`brew install --cask font-noto-sans-cjk-sc`；Linux 发行版一般在 noto-cjk 一类的包里（如 Debian / Ubuntu 的 `fonts-noto-cjk`）。这一支在本仓库的测试机上没有实际跑过。

装好后编译一次，按上面的方法在 `.log` 里确认选中的字体。

### 数学字体

- `math=auto`（默认）：加载 unicode-math，`font=sans` 时数学字体为 Lete Sans Math，`font=serif` 时为 TeX Gyre Termes Math（两者都随 TeX Live 发布）。`\mathrm`、`\mathbf` 和 `\log` 等算子名用正文字体，与正文一致。Lete Sans Math 的字母和数字比 Source Sans 3 高约 9%，所以配 Source Sans 3 时缩小到 0.92 倍，行内公式和 pgfplots 的刻度数字与正文一样高。
  - `\boldsymbol` 和 bm 宏包的 `\bm` 会改成 `\symbfit`：字母和希腊字母变为粗斜体，数字、运算符和括号保持常规粗细。要正体粗体用 `\symbf{x}`。
  - 主题没有声明粗体数学版本，`\boldmath` 不会加粗。`font=sans` 下需要时，在 `\usetheme` 之后加（Lete Sans Math 的粗体）：
    ```latex
    \setmathfont{LeteSansMath-Bold.otf}[version=bold,Scale=0.92]
    ```
- `math=default`：不加载 unicode-math，由 beamer 自己处理数学字体：`font=serif` 时为 Computer Modern（与 v1 完全相同），`font=sans` 时为 beamer 默认的无衬线数学（字母和数字取自正文字体）。用到与 unicode-math 不兼容的宏包时选它。

### 中文排版

- **强调**：中文字体没有斜体，xeCJK 也不能把中文变斜，所以 `\emph` 和 `\textit` 对中文改用另一款中文字体（上表“强调”一列）：黑体和宋体正文用楷体（楷体是传统的强调和引文字体，比正文轻，不会被看成粗体）；楷体正文用细一级的黑体（与文楷的 Regular / Medium 粗细相当）。西文仍是斜体。粗体里的强调：楷体和宋体正文用强调字体的粗体；黑体正文仍用黑体的粗体，因为文楷最粗的 Medium 比思源黑体 Bold 轻得多，放在粗体里反而像是减弱，又不想用程序加粗。所以黑体正文中粗体里的中文强调看不出来，需要时用 `\key` 或 `\alert`。
- **标点**：`cjk=kai` 和 `cjk=hei` 用 xeCJK 的 `PunctStyle=CCT`：逗号、冒号、括号等占 0.7 个字宽，仍是大陆规范的全角字形和位置，只是和西文相邻时不再留出半个字的空（“GPU：T4-16G”）。霞鹜文楷和楷体 Kaiti SC 的弯引号 “ ” ‘ ’ 是窄的西文式字形，前后两个引号会挤成一团（“定理”“定义”），所以这两种楷体正文的全部中文标点改用强调字体（细一级的黑体）的字形，引号是全角的；强调字体是 FandolHei 时（例如只上传了文楷字体文件），改用 FandolKai 的标点。FandolKai 正文自带全角引号，不受影响。不想要时写 `\xeCJKsetup{PunctFamily=false}`。`cjk=song` 保持 xeCJK 默认的 `quanjiao`（每个标点占一个字宽），与 v1 相同，v1 排好的报告不会改变断行。中文与西文之间手动敲的空格保持 xeCJK 的默认宽度。
- **段末孤字**：`cjk=kai` 和 `cjk=hei` 开启了 xeCJK 的 `CheckSingle`，段落最后一行不会只剩一个汉字（连同其后的标点）：“……才接近论 / 文。”会排成“……才接近 / 论文。”。只有原本会出现孤字的段落改变断行。不想要时写 `\xeCJKsetup{CheckSingle=false}`；`cjk=song` 保持 v1 的断行，需要时自己写 `\xeCJKsetup{CheckSingle=true}`。
- **改成别的样式**：在 `\usetheme` 之后写，例如
  ```latex
  \xeCJKsetup{PunctStyle=quanjiao}   % 也可以是 kaiming、banjiao、hangmobanjiao、CCT
  \xeCJKsetup{PunctFamily=false}     % 楷体正文的标点用正文字体自己的字形
  ```

## 颜色

| 名称 | 色值 | 用途 |
| --- | --- | --- |
| `reportpurple` | `#630360` | 南大紫：标题、紫线、序号、强调 |
| `reportink` | `#201D20` | 正文 |
| `reportmuted` | `#605863` | 次要文字（`\fm`）、副标题、页码、坐标轴、`\figsource` 和引用条 |
| `reportrule` | `#A59AA3` | 边框和线条（不用于文字） |
| `reportrulelight` | `#DDD7DC` | 很浅的分隔线、网格线 |
| `reportmagenta` / `reportblue` / `reportyellow` | `#E21956` / `#3677BC` / `#FDB913` | VI 辅助色：填充、图表、点缀 |
| `reportmagentadark` / `reportbluedark` / `reportyellowdark` | `#C8144C` / `#2C64A0` / `#8D6000` | 同色相的深色版本，用于文字（`\alert` 用 `reportmagentadark`） |
| `reportgrey` | `#9A8F99` | 图表中的中性系列 |
| `reporttint` | `reportpurple!8` | 浅紫底色，供报告自己的填充使用 |
| `reportsurface` | `#F3F1F3` | 浅灰底色（代码块） |

`reportpurple`、`reportink`、`reportmuted`、`reportrule` 与 v1 同名，报告里的 `reportpurple!9`、`reportink!70` 等写法照常可用。

njuvisual 只给出 VI 色的 CMYK 值。为了在各种 PDF 阅读器里颜色一致，主题全部使用固定的 sRGB 值，由 Ghostscript 按 SWOP 印刷特性换算得到（换算过程见 `beamercolorthemeGroupReport.sty` 开头的注释）。辅助色直接写在白底上对比度只是勉强够，写在浅色底上不够，所以文字一律用深色版本。

**图表配色**：加载了 pgfplots 时，主题会建立 `groupreport` 循环列表并设为默认，坐标轴、刻度和图例也改为主题的灰色与字号；导言区自己写的 `\pgfplotsset{cycle list name=...}` 优先。顺序为紫、品红、蓝、黄、灰：

| | 1 | 2 | 3 | 4 | 5 |
| --- | --- | --- | --- | --- | --- |
| 颜色 | `#630360` | `#E21956` | `#3677BC` | `#FDB913` | `#9A8F99` |
| pgfplots 标记 | 圆 | 方块 | 三角 | 菱形（深黄描边） | 五边形 |

黄色在白底上对比度不足，适合放最次要的系列，或在曲线旁直接标注。matplotlib 用同一组颜色：

```python
import matplotlib as mpl
from cycler import cycler
mpl.rcParams['axes.prop_cycle'] = cycler(color=['#630360', '#E21956', '#3677BC', '#FDB913', '#9A8F99'])
# 文字与坐标轴 '#201D20'（正文）、'#605863'（次要），网格线 '#DDD7DC'
```

**换主色**：在 `\usetheme` 之后写 `\definecolor{reportpurple}{HTML}{1E5AA8}`。标题、紫线、图表第一色和校徽都会随之改变，`reporttint` 也会重新计算（除非你自己定义了它）。

## 结构页与页面元素

| 写法 | 效果 |
| --- | --- |
| `\begin{frame}[plain]\titlepage\end{frame}` | 封面：左上角校徽与南京大学书法字（`department=` 时再加院系标志），左对齐的标题、`\subtitle`、短紫线、`\author`、`\institute`、`\date`，右侧浅色校徽水印 |
| `\begin{frame}{标题}{副标题}` | 副标题显示在页面标题下方；也可以写 `\framesubtitle{…}` |
| `\begin{frame}[plain]` | 不显示页脚；有标题时保留校徽和紫线，没有标题时也不显示校徽和紫线 |
| `sectionpage=true` | 每个 `\section` 前自动插入章节页：两位数的节号、节标题和短紫线（`\section*` 不显示节号） |
| `\begin{frame}[plain]\sectionpage\end{frame}` | 不开 `sectionpage` 时，在某个 `\section{…}` 之后手动插入一页章节页 |
| `\closingframe[主文字][副文字]` | 结束页，构图与封面一致。默认“谢谢 / 敬请批评指正”（`lang=en`：Thank you / Questions and discussion）；第二个参数写 `[]` 则不显示副文字 |
| `\begin{frame}[standout] … \end{frame}` | 强调页：紫色满版、白色大字居中，没有校徽、紫线和页脚。写了页面标题时，它以浅色小字显示在正文上方 |
| `\tableofcontents` | 目录：节前是与 `\point` 相同的紫色圆形序号，小节为灰色并缩进 |
| `\transition{下一篇：Paper B}` | 在当前页页码左侧显示紫色的“→ 下一篇：Paper B”，只作用于这一页 |
| `\appendix` | 之后的页面（备用页）在主题的页脚中编号为 A1、A2……，不计入总页数 |
| `[allowframebreaks]` | 续页的标题加 II、III……；只需要一页时标题不加 I |

强调页和结束页不计入右下角的总页数 N。封面标题很长时，标题块会自动下移，避开校名；还放不下时校名收起、只留角上的小校徽，最后整体缩小并在 log 中给出警告。这时最好缩短标题，或把后半句放进 `\subtitle`。

**页脚**：`footline=number` 在右下角显示 `n / N`；`footline=info` 在左侧再显示“作者 · 标题”，取自 `\author[短名]{…}` 和 `\title[短标题]{…}` 的短形式（没写短形式时用完整内容，其中的 `\\` 换成空格），放不下时截断并加省略号，所以标题较长时请给一个短标题；`footline=none` 不显示页脚。

**其他元素**：`block`、`alertblock`、`exampleblock` 为左侧细色条加浅色底（紫、品红、蓝）；`theorem`、`definition`、`proof` 等用同样的样式，`lang=zh` 时名称为“定理”“定义”“证明”。图表标题为“图 1”“表 1”，参考文献编号为紫色。加载了 listings 时，代码块自动使用浅灰底和主题配色；报告在导言区自己写的 `\lstset` 优先。

## 图片来源与引用

**`\figsource{文字}`**：图下一行灰色小字（图注字号），靠右。紧跟在居中的图片后面时（`\centering` 或 `figure` 环境里），右端与图片的右边缘对齐；在列表里或其他位置则与栏的右边缘对齐，所以要放在 `\caption` 之前。文字过长时换行。它不会自动加前缀，“来源：”要自己写：

```latex
\centering
\includegraphics[width=.8\linewidth]{assets/resnet-fig2}
\figsource{来源：ResNet, Fig.~2}
```

**biblatex**：在 `\usetheme` 之后加载即可，任何样式都可以（测试过 `authoryear` 和 `gb7714-2015`）；需要 biber，latexmk 会自动运行它（macOS 上的问题见“常见问题”）。

```latex
\usepackage[style=authoryear,backend=biber]{biblatex}   % 中文文献可用 style=gb7714-2015
\addbibresource{refs.bib}
```

| 写法 | 效果 |
| --- | --- |
| `\figsource[文献键]{Fig.~2}` | “来源：He et al. 2016, Fig. 2”（`lang=en` 为 “Source: …”）；条目有 `shorthand` 时用它代替作者和年份；花括号留空 `{}` 时只有引用。没有 biblatex 时文献键被忽略并给出警告。注意：数字样式（如 `gb7714-2015`）中，`shorthand` 也会替换参考文献和引用条里的 [n] 编号 |
| `\slidecite{key1,key2}` | 在页面底部、页脚之上（脚注之下）列出一行灰色的简短引用：编号（数字样式时）、作者、题名（条目有 `shorttitle` 时用它）、会议或期刊、年份。同一页的多次引用合并，每篇只列一次；超过一行时以省略号截断；这些文献也会出现在参考文献里。没有 biblatex 时给出警告并印出文献键。强调页上的引用条用浅色常规字重。overlay 和 `[allowframebreaks]` 页见“常见问题” |
| `\cite`、`\textcite`、`\parencite` | 照常使用 |
| `\printslidebibliography[选项]` | 一页标题为“参考文献”（`lang=en`：References）的参考文献页，放不下时自动续页（“参考文献 II”……），每页都从标题下方开始；选项交给 `\printbibliography` |

参考文献页沿用主题样式：没有图标，编号紫色，条目为 9.3pt，作者和题名为正文色，其后的会议、年份、DOI 为灰色。也可以自己写一页 `\begin{frame}[allowframebreaks,t]{参考文献}\printbibliography[heading=none]\end{frame}`（`t` 让较短的续页也从顶端开始，而不是垂直居中）。不用 biblatex 时，beamer 的 `thebibliography` 同样是紫色编号、无图标。

## 院系标志

`department=cs` 等：封面和结束页左上角变成“校徽 | 南京大学 | 院系标志”，用同样的细分隔线隔开；院系标志也染成 `reportpurple`，整页仍是一种颜色，大小比校徽略小；人工智能学院 NJU AI 这样的宽字标再小一些，不压过校名。普通页面左上角仍是南京大学校徽。

| 取值 | 院系 | 取值 | 院系 |
| --- | --- | --- | --- |
| `ai` | 人工智能学院 | `cs` | 计算机学院（计算机科学与技术系） |
| `software` | 软件学院 | `dii` | 匡亚明学院 |
| `eng` | 现代工程与应用科学学院 | `physics` | 物理学院 |
| `chem` | 化学化工学院 | | |

取值是 njuvisual 的约定（来自院系官网的域名）。njuvisual 较旧、没有该院系的图形时，主题给出警告并省略院系标志；`logo=none`、`\setreportlogo` 或缺少 njuvisual 时也不显示。自己排版时可用 `\reportdeptemblem` 和 `\ifGRhasdept`（见“VI 素材”）。

## 进度条、overlay 与讲稿

- **`progress=bar`**：标题紫线下方 1pt 处一条 0.6pt 的细条，浅色底条与紫线等长，紫色部分随页码增长（n / N）。N 不含附录；`[plain]` 页、结构页、强调页和 `\appendix` 之后的页面没有进度条。
- **`covered=transparent`**：`\pause`、`\item<2->`、`\onslide` 等尚未出现的内容以 18% 的浅色显示，听众能预先看到这一页的结构。默认 `invisible` 完全隐藏（beamer 的默认行为）。同一处不要同时用 `\pause` 和 `\item<n->`：两者叠加时，后面的内容会淡到几乎看不见（约 3%）；整页统一用 `\item<n->`，或统一用 `\pause`。
- **`notes=show`**：每个写了 `\note{…}`（或 `\note[item]{…}`）的页面之后加一页讲稿页，适合打印讲稿。
- **`notes=right`**：每一页 PDF 宽度加倍，左半边是幻灯片，右半边是讲稿（beamer 的 pgfpages 方式）；封面、结构页和页脚在双倍宽的页面上照常显示。用 pdfpc 等演讲工具打开时，投影只显示左半边，例如 `pdfpc --notes=right talk.pdf`（pdfpc 的参数以其文档为准，本仓库没有在 pdfpc 上测试过）。
- **讲稿页**：左上是页码和页面标题，一条细线，下面是讲稿正文，使用主题的字体和颜色；强调页和结束页的讲稿不显示页码；既没有页码也没有标题时（如无标题的强调页、结束页），讲稿页不画页眉和细线，直接从讲稿开始。讲稿页不放幻灯片缩略图：beamer 的 `\insertslideintonotes` 只复制页面正文，不含校徽、紫线和结构页，缩略图会是残缺的。

## 高对比度

`contrast=high` 为褪色的投影仪和大教室准备：颜色名不变，色值更深，文字在白底、浅紫底和浅灰底上都达到 7:1 以上，线条达到 3:1。

| 名称 | `normal` | `high` |
| --- | --- | --- |
| `reportink` | `#201D20` | `#121012` |
| `reportmuted` | `#605863` | `#504853` |
| `reportrule` | `#A59AA3` | `#776D76` |
| `reportrulelight` | `#DDD7DC` | `#968B95` |
| `reportmagentadark` / `reportbluedark` / `reportyellowdark` | `#C8144C` / `#2C64A0` / `#8D6000` | `#A3103E` / `#235488` / `#6E4B00` |
| `reporttint` | `reportpurple!8` | `reportpurple!4` |
| `reportsurface` | `#F3F1F3` | `#F8F7F8` |

`reportpurple` 和图表的四个 VI 色不变。形状也随之调整：标题紫线从 1.04pt 加粗到 1.5pt；block 左侧色条从 1.2pt 加粗到 2.4pt，底色从 7% 减到 4%；封面、章节页和结束页不画水印；校名分隔线和章节页节号更深。

## TikZ 样式

画方法示意图时可用的全局样式，区分固定的部分（如冻结的预训练模型）与本文训练或修改的部分：

| 样式 | 外观 |
| --- | --- |
| `report box` | 圆角节点的基础样式（圆角 1.2mm，最小 22mm × 8mm，居中，9.2pt） |
| `report fixed` | 固定组件：`reportrule` 边框、`black!5` 底、`reportmuted` 文字 |
| `report edit` | 训练或修改的组件：`reportpurple` 边框、`reportpurple!9` 底 |
| `report flow` | 组件之间的箭头：Stealth 箭头，`reportink!70`，0.7pt |
| `report lab` | 箭头上的小号灰色标注 |

```latex
\begin{tikzpicture}
  \node[report fixed] (enc) {Encoder};
  \node[report edit, right=14mm of enc] (head) {Adapter};
  \draw[report flow] (enc) -- node[report lab, above] {features} (head);
\end{tikzpicture}
```

（`right=… of` 需要在导言区加 `\usetikzlibrary{positioning}`。）

## VI 素材

| 宏 | 内容 |
| --- | --- |
| `\reportemblem[颜色]{宽度}` | 南京大学校徽 |
| `\reportname[颜色]{宽度}` | 书法字“南京大学”（njuvisual 的 `\njuname`） |
| `\reportname*[颜色]{宽度}` | 英文校名 NANJING UNIVERSITY（`\njuname*`） |
| `\reportmotto[颜色]{宽度}` | 校训“诚朴雄伟 励学敦行”（书法字，两行） |
| `\reportdeptemblem[颜色]{宽度}` | `department=` 所选院系的标志；没有选院系时什么也不画 |
| `\ifGRhasemblem … \else … \fi` | njuvisual 和 xsavebox 可用时为真 |
| `\ifGRhasdept … \else … \fi` | `\reportdeptemblem` 能画出院系标志时为真 |

颜色默认为 `reportpurple`，可以写任意 xcolor 表达式；高度按比例自动确定。颜色位置也可以写 njuvisual 的键值，例如紫底上的反白校徽：`\reportemblem[color=white,color*=reportpurple]{8mm}`。每种“素材 + 颜色”组合在第一次使用时绘制一次（每遍编译约多 0.5 秒），之后的引用几乎不花时间，所以颜色组合尽量少用几种。缺少 njuvisual 或 xsavebox 时，这些宏什么也不画。

## 宏

| 宏 | 用途 |
| --- | --- |
| `\papertitle{题名}{会议 年份}[一句话方法]` | 论文分隔页，第三个参数可选 |
| `\point{n}{标题}{正文}` | 带紫色圆形序号的要点，用于 Motivation 和开放问题 |
| `\numdisc{n}` | 单独的紫色圆形序号（`\point` 和目录用的就是它） |
| `\labelrow[标签宽度]{标签}{正文}` | 左侧紫色标签 + 右侧正文；换行后正文对齐，默认宽度 5.3em。标签比宽度还长时，标签栏自动加宽（并在 `.log` 里警告），不会压住正文 |
| `\setlabelrowwidth{宽度}` | 修改之后所有 `\labelrow` 的默认标签宽度，让整份报告的正文从同一位置开始，例如 `\setlabelrowwidth{5.6em}` |
| `\lead{…}` | 引导句，11.2pt |
| `\detail{…}` | 正文，9.3pt |
| `\takeaway{…}` | 紫色加粗的一句总结 |
| `\key{…}` | 紫色加粗 |
| `\fm{…}` | 灰色次要信息，例如表格里数据集名下方的领域或规模 |
| `\figlegend{HEX}{标签}` | 与图中曲线同色的图例短线，颜色写十六进制、不带 # |
| `\figsource[文献键]{文字}` | 图下的来源行，见“图片来源与引用” |
| `\slidecite{文献键}` | 页面底部的简短引用（biblatex），见“图片来源与引用” |
| `\printslidebibliography[选项]` | 参考文献页（biblatex） |
| `\tableformat` | 表格字号与行距，配合 booktabs 与 tabularx |
| `L{宽度}`、`Y` | 左对齐的定宽列与自适应列 |

## 版式

`template.tex` 按一次组会报告的顺序排列：

| 页 | 版式 | 主要用到 |
| --- | --- | --- |
| 1 | 封面 | `\titlepage`（`\title`、`\subtitle`、`\author`、`\institute`、`\date`） |
| 2 | 论文总览：三栏，每篇一句核心方法 | `columns`、`\key`、`\fm` |
| 3 | 论文分隔页 | `\papertitle` |
| 4 | Motivation：三个编号要点 | `\point` |
| 5 | 方法图 + 来源 + 逐行说明 | `\includegraphics`、`\figsource`、`\labelrow` |
| 6 | 实验设置：说明行 + 表格 | `\labelrow`、`\tableformat`、`L{}` / `Y` 列 |
| 7 | 结果图 + 图例 + 结论 | `\figlegend`、`\labelrow` |
| 8 | 左图右文 | `columns`、`\key`、`\detail` |
| 9 | 多篇对比表 + 一句总结 | `\tableformat`、`\takeaway` |
| 10 | 开放问题 | `\point` |
| 11 | 参考文献 | `\key`、`\detail`、`\href` |
| 12 | 结束页 | `\closingframe` |

模板注释里还说明了全部主题选项，以及目录、章节页、强调页、`\transition`、备用页（`\appendix`）和 biblatex（`\slidecite`、`\figsource[key]`、`\printslidebibliography`）的写法。模板本身不加载 biblatex，所以不需要 biber 和 `.bib` 文件就能编译。

## 示例

`examples/` 里是四份完整的报告，课题是虚构的，实验数字是编的（结果页的来源行写明“示例数据，非真实实验结果”，数字也故意不与已发表的结果相同），引用的是真实论文（`examples/refs.bib`），都按下文的写作约定写成；每个文件开头的注释列出了它演示的功能。

| 文件 | 内容 | 主要用到 |
| --- | --- | --- |
| `defense.tex` | 硕士学位论文答辩：基于时空图神经网络的城市交通流量预测方法研究 | `department=cs`、`progress=bar`、`sectionpage=true`；biblatex（gb7714-2015）、`\slidecite`、`\figsource[key]`、强调页、备用页 |
| `proposal.tex` | 开题报告：面向微服务系统的日志异常检测方法研究 | `department=software`；biblatex（gb7714-2015）、`\slidecite`、`\figsource`、`\printslidebibliography` |
| `midterm.tex` | 中期检查：与 `proposal.tex` 同一课题 | `font=serif`、`department=software`；不用 biblatex，`\figsource` 直接写来源 |
| `english.tex` | 英文学术报告：视觉 Transformer 的低秩适配（LoRA） | `lang=en`、`department=ai`、`footline=info`、`covered=transparent`；biblatex（authoryear）、`\note` 讲稿 |

编译：仓库根目录 `make examples`，输出 `build/examples/*.pdf`；或者在 `examples/` 目录里 `TEXINPUTS=..: latexmk -xelatex defense.tex`（`..` 让它找到上一级目录的主题文件，末尾的 `:` 保留 TeX 的默认搜索路径）。复制到别处单独使用时，把示例、`refs.bib` 和五个 `.sty` 放在同一目录。

## 使用手册

`docs/manual.tex` 是用本主题排版的使用手册（40 多页幻灯片）：安装与编译、Overleaf、全部选项、结构页、报告用宏、`\figsource` / `\slidecite` / biblatex、院系标志、进度条、overlay 与讲稿、高对比度、中文排版、颜色与图表配色、示例、测试、从 v1 迁移和常见问题。它自己开启了 `progress=bar`、`footline=info` 和 `sectionpage=true` 作为现场演示，并引用示例 PDF 的页面作缩略图。

`make manual` 先编译示例，再输出 `build/manual.pdf`。在 `docs/` 里手动编译：`TEXINPUTS=..:../build/examples: latexmk -xelatex manual.tex`；没有编译过示例时，缩略图的位置显示一行提示。

## 写作约定

这些约定来自实际报告的反复修改，模板中的示例页都按此写成。

- 页面标题用英文；正文以中文为主，论文术语保留英文（backbone、fine-tuning、validation set）。
- 每页只讲一件事；每条结论一行，用 `\\` 手动断行，避免行末只剩一两个字。括号里的内容不要被拆到两行：写不下时改写句子，或者在括号前用 `\\` 断行。
- 同一份报告的 `\labelrow` 用同一个标签宽度（在导言区写 `\setlabelrowwidth{5.6em}`），翻页时正文的起点不会跳动；标签控制在四个汉字以内。
- 图表下方的结论必须能从本页图表直接读出。图中没有的数字、显著性检验和附录细节写在 `%` 注释里，留作 Q&A。
- 页面上不放灰色小字或补充说明（`\figsource` 的来源行和 `\slidecite` 的引用条除外）。
- 论文分隔页和总览页只写方法，不写它要解决的问题；问题放在 Motivation。
- Motivation 用三个 `\point`：Problem、Key idea、Method。从第二篇起，第一点承接上一篇留下的局限，让几篇论文连成一条线。
- 数字逐一与原文核对，并在 `%` 注释中写明章节、图号和表号。

## 常见问题

- **frame 标题后的 `{…}` 跑到了标题下面**：beamer 会把 `\begin{frame}{标题}` 后紧跟的花括号当成副标题，v2 会把它显示在标题下方。正文以花括号开头时，在前面加 `\noindent`。
- **只有副标题、没有标题的页面，副标题不显示**：beamer 本身如此，请给这一页加上标题。
- **表格窄列里英文单词被连字符断开**（如 Trans-former）：用 `\newline` 手动换行。
- **中文 `\emph` 的效果**：v2 起中文强调改用另一款中文字体（见“中文排版”），不再看不出来；想要更醒目的强调，用 `\key` 或 `\alert`。
- **标点太紧或太松**：在 `\usetheme` 之后写 `\xeCJKsetup{PunctStyle=quanjiao}` 等，见“中文排版”。
- **字体和预览图不一样**：见上文“字体”，在 `.log` 里确认实际选中的字体，按需安装霞鹜文楷或思源黑体；Overleaf 上传两个 `.ttf` 文件。
- **加了新图片但 PDF 没更新**：`make` 会根据 `assets/` 中的文件变化重新编译；直接用 latexmk 时加 `-g`。
- **想编译得再快一点**：打草稿时用 `logo=none`，省去绘制校徽的时间，定稿时再去掉。
- **`\slidecite` 的引用条上方有一条短线**：引用条放在 beamer 的脚注区里，所以和脚注一样以一条短线开头。
- **macOS 上 biber 报 “extracting arm64 binary with lipo failed”**：TeX Live 的 biber 是 x86_64 + arm64 的通用二进制，启动时用 `lipo -extract_family` 取出本机架构，某些版本的 lipo 不认这个参数。`make`（包括 `make examples`、`make manual`、`make dist`、`make ctan`）和 `tests/check.sh` 会自动处理：`scripts/biber-shim.sh` 在 `build/biber-<架构>/` 里做一份本机架构的 biber，放到 PATH 最前面（biber 能正常运行时什么也不做）。手动编译时自己做一份：
  ```sh
  mkdir -p build/biber && lipo "$(command -v biber)" -thin "$(uname -m)" -output build/biber/biber
  PATH="$PWD/build/biber:$PATH" latexmk -xelatex main.tex
  ```
- **`\slidecite` 的引用条和 overlay**：beamer 会排版尚未出现的内容（只是不显示），所以 `\pause`、`<+->`、`\uncover` 之后的 `\slidecite` 从这一页的第一步起就列在引用条里，引用条在翻页时保持不变；只有写在 `\only<n>{…}` 里的引用才只出现在那几步。
- **`[allowframebreaks]` 页上的 `\slidecite`**：beamer 只在这种页面的最后一页输出脚注区，所以整页的引用条都出现在最后一页。需要每页都有时，改用 `\cite`，或把内容拆成几页。

## 自定义

在 `\usetheme{GroupReport}` 之后：

```latex
\setreportlogo{assets/my-logo.pdf}          % 用图片文件替换校徽：角上 9mm 宽；封面和结束页左上角 12mm 高，不再显示书法校名和水印
\setreportlogo{}                            % 不显示校徽，效果同 logo=none
\definecolor{reportpurple}{HTML}{1E5AA8}     % 换主色
\xeCJKsetup{PunctStyle=quanjiao}             % 换中文标点样式
```

## Makefile

| 命令 | 结果 |
| --- | --- |
| `make` 或 `make template` | `build/template.pdf` |
| `make DECK=main` | 本目录的 `main.tex` → `build/main.pdf` |
| `make examples` | `examples/*.tex` → `build/examples/*.pdf`（在 `examples/` 目录里编译） |
| `make manual` | `docs/manual.tex` → `build/manual.pdf`（先编译示例） |
| `make test` | 回归测试，见下文；`make test VARIANTS="default serif"` 只跑指定变体 |
| `make dist` | `build/report-beamer-v2.0.1.zip`，用于 Overleaf 的 Upload Project：五个 `.sty`、`template.tex`、`examples/`、README、CHANGELOG、使用指南（`docs/guide.md`）及其图片、LICENSE 和 `.latexmkrc`。打包后解压到 `build/dist-check/`，不借助本仓库的路径重新编译模板和示例（示例只把上一级目录加入 `TEXINPUTS`），证明压缩包可以单独使用；验证通过后 zip 才放到 `build/`，失败时不留下 zip |
| `make ctan` | `build/groupreport-ctan.zip`，CTAN 的目录结构：`groupreport/` 下放 README、CHANGELOG、LICENSE、五个 `.sty`，`doc/`（手册 PDF 与源文件、本指南和图片），`examples/`（模板和示例）。只打包，不上传 |
| `make clean` | 删除 `build/` |

每次 latexmk 最长运行 `TIMEOUT` 秒（默认 600，有 `timeout` 或 `gtimeout` 命令时生效）；`VERSION` 决定 dist 文件名中的版本号（默认 2.0.1）。还没有示例或手册源文件时，对应的目标只打印一行提示。

## 测试

```sh
make test                              # 全部默认变体
make test VARIANTS="default serif"     # 只跑指定变体
HIRES=1 tests/check.sh default         # 另外按 110 dpi 渲染每一页（p-XX.png）
OUT=build/mytests tests/check.sh notes # 改输出目录（绝对路径或相对于当前目录）
REALDECK=/path/to/deck tests/check.sh realdeck-serifcm realdeck-serif realdeck-sans
```

| 变体 | 编译内容 |
| --- | --- |
| `default` | `tests/stress.tex`，全部默认选项 |
| `hei` / `serif` / `en` / `sectionpage` / `info` / `mathdefault` / `nologo` | 分别加 `cjk=hei`、`font=serif`、`lang=en`、`sectionpage=true`、`footline=info`、`math=default`、`logo=none` |
| `dept` / `progress` / `covered` / `notes` / `contrast` | 分别加 `department=cs`、`progress=bar`、`covered=transparent`、`notes=right`、`contrast=high` |
| `allopts` | 新选项同时打开：`department=ai,progress=bar,covered=transparent,notes=show,contrast=high,lang=en,footline=info,sectionpage=true` |
| `fallback` | 假装没有任何系统字体，只用 TeX Live 字体 |
| `nonjuvisual` / `deptnonjv` | 假装没有安装 njuvisual 和 xsavebox（不画校徽，也不报错）；后者再加 `department=cs` |
| `template` | `template.tex` |
| `edge` | `tests/edge.tex`：超长封面标题、清空背景模板、目录换行、长 `\transition` 等 |
| `progress41` | `tests/progress41.tex`：`progress=bar` 的 45 页报告（第一遍编译时总页数未知，曾在第 41 页溢出） |
| `notespages` | `tests/notespages.tex`：普通页、强调页（有无标题）、不计页码的页和结束页的讲稿页 |
| `biblatex` / `biblatex-gb` | `tests/biblatex.tex` + `tests/refs.bib`，分别用 `style=authoryear` 和 `style=gb7714-2015`：`\cite`、`\figsource[key]`、`\slidecite`（含强调页）、参考文献页 |
| `examples` | `examples/` 中的每份示例（每份一行，名为 `ex-<文件名>`） |
| `manual` | `docs/manual.tex` |
| `realdeck-serifcm` / `realdeck-serif` / `realdeck-sans` | 复制 `REALDECK` 目录中的报告（`main.tex` + `assets/`），分别加 `font=serif,math=default`、`font=serif`、不加选项后编译；原目录不会被修改。不在默认变体里 |

每个变体输出一行汇总：错误数、Missing character、Overfull \hbox、页数、PDF 大小和编译时间，例如

```
default          errors=0   missing=0   overfull=0   pages=19   size=138187    time=5s
```

全部页面的缩略图在 `build/tests/<变体>/sheet.png`。有错误、缺字、没有 PDF、超时或 latexmk 失败（如 biber 出错）时，脚本以退出码 1 结束；Overfull 只统计，不算失败。没有 pdftoppm / ImageMagick 时照常运行，只是不生成缩略图。biblatex、examples 和 manual 变体需要 biber；macOS 上 biber 不能运行时，脚本（通过 `scripts/biber-shim.sh`）会在 `build/biber-<架构>/` 里做一份能运行的副本并临时放到 PATH 最前面。

## 持续集成与发布

`.github/workflows/build.yml` 在 push 到 `main` 或 `nju-v2`、推送 `v*` 标签、每个 pull request 以及手动触发时，于 `texlive/texlive:latest` 容器中编译模板、示例和手册，运行 `make test`，再执行 `make dist ctan`，把 PDF、两个 zip 和测试结果作为 artifact 上传。推送 `v*` 标签时，另建一个 GitHub Release，附上 PDF 和两个 zip，说明取自 `CHANGELOG.md` 中对应版本的一节；不会提交到 CTAN。CI 镜像里没有霞鹜文楷等字体，所以 CI 生成的 PDF 用 TeX Live 回退字体，与预览图略有不同。

**版本**：版本号遵循[语义化版本](https://semver.org/lang/zh-CN/)，每个版本的变化记在 `CHANGELOG.md`。五个 `.sty` 的 `\ProvidesPackage` 写着同一个日期和版本（当前为 `2026/11/28 v2.0.1`），编译日志里可以看到，例如 `Package: beamerthemeGroupReport 2026/11/28 v2.0.1 Group meeting presentation theme`。发布新版本时，同时改五个 `\ProvidesPackage`、`Makefile` 的 `VERSION` 和 `CHANGELOG.md`，再打 `v<版本号>` 标签。

## 从 v1 迁移

- **保持旧外观**：`\usetheme[font=serif,math=default]{GroupReport}` 使用 v1 的字体和数学字体，单行页面标题和紫线的位置与 v1 相同。主要差别：
  - 封面换成了新设计；
  - 右下角页码从 `n` 变为 `n / N`；页脚区域略高，用主题页脚的页面正文整体上移不到 1pt；
  - 没有标题的 `[plain]` 页不再画校徽和紫线（v1 每页都画）；两行的页面标题会把紫线往下推，不再压线；
  - block、定理、目录、图表标题、参考文献、脚注和代码改用主题自己的样式（v1 用 beamer 的默认样式）；
  - 页面副标题现在会显示；主色从 `#660361` 微调为 VI 标准色 `#630360`（肉眼几乎看不出）；
  - 中文 `\emph` 现在会换用楷体显示（v1 中看不出效果）；宋体正文的标点仍是 v1 的全角样式。
- **`make logo` 已删除**：校徽改由 njuvisual 绘制。v1 下载的 `assets/nju-emblem-purple.pdf` 不再使用，可以删掉；想继续用它时写 `\setreportlogo{assets/nju-emblem-purple.pdf}`。
- **`\setreportlogo{文件}` 照常可用**：除了角上的校徽，封面和结束页左上角的“校徽 + 书法校名”也换成这个文件（不显示水印）；`\setreportlogo{}` 去掉校徽。
- **报告自己定义的 `\transition`、`\inserttransition` 和页脚照常有效**：主题只在 `\begin{document}` 时、`\transition` 尚未定义的情况下才提供自己的版本，报告重设的页脚模板也优先于主题。
- **封面上的英文副标题**：v1 模板写成 `\title{报告题目\\Subtitle in English}`，现在请改成 `\title{报告题目}` 加 `\subtitle{Subtitle in English}`。
- **主题文件**：v1 只有 `beamerthemeGroupReport.sty`，v2 分成五个 `beamer*GroupReport.sty`，复制主题时要全部复制。
- **总页数**：强调页（`[standout]`）和 `\closingframe` 不计入 N，`\appendix` 之后的页面编号为 A1、A2……

## 许可

代码以 MIT 许可发布。校徽、校名、校训和院系标志是南京大学及其院系的标识，本仓库不包含这些图形文件：它们在编译时由 TeX Live 中的 njuvisual 宏包（南京大学 Linux 用户组，LPPL 1.3c）绘制。主题还会加载 xsavebox、appendixnumberbeamer、truncate 等宏包，但不包含它们的代码。
