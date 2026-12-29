// 南通大学本科毕业设计 / 毕业论文 Typst 模板
// 版式严格对齐学校官方 Word 模板 docs/ntugraduatedesign.doc。

#let _platform = sys.inputs.at("ntu-platform", default: "auto")
#assert(
  _platform in ("auto", "darwin", "windows", "linux"),
  message: "ntu-platform 仅支持 auto、darwin、windows 或 linux",
)
#let _latin = (
  if _platform == "linux" { ("Liberation Serif",) }
  else if _platform == "auto" { ("Times New Roman", "Liberation Serif") }
  else { ("Times New Roman",) }
)
#let _fonts(official, mac, linux) = (
  .._latin,
  ..(
    if _platform == "windows" { (official,) }
    else if _platform == "darwin" { (mac,) }
    else if _platform == "linux" { (linux,) }
    else { (official, mac, linux) }
  ),
)
#let song = _fonts("SimSun", "Songti SC", "FandolSong")
#let hei = _fonts("SimHei", "Heiti SC", "FandolHei")
#let kai = _fonts("KaiTi", "Kaiti SC", "FandolKai")

// 官方 Word 模板文档网格为 15.6pt（linePitch = 312 twips）：
// 1.5 倍行距 = 23.4pt，0.5 行段间距 = 7.8pt，2 倍行距 = 31.2pt，参考文献固定行距 = 19pt。
#let _line-body = 23.4pt
#let _line-decl = 31.2pt
#let _line-ref = 19pt
#let _heading-gap = 7.8pt
#let _margins = (top: 2cm, bottom: 2cm, left: 2.5cm, right: 2cm)
#let _line-box(h) = (top-edge: 0.8 * h, bottom-edge: -0.2 * h)
#let _small-text = (font: song, size: 10.5pt, top-edge: 0.8em, bottom-edge: -0.2em)
#let _small-par = (first-line-indent: 0pt, leading: 0.35em, spacing: 0.35em)

#let _section-defaults = (
  declaration: true,
  abstract: true,
  abstract-en: true,
  toc: true,
  references: true,
  acknowledgement: true,
  appendix: true,
)

#let _sections-state = state("ntu-sections", _section-defaults)
#let _appendix-counter = counter("ntu-appendix")
#let _appendix-prefix = state("ntu-appendix-prefix", none)
#let _table-uid = counter("ntu-table-uid")

#let _resolve-names(kind, cover-title, header-title) = {
  let k = sys.inputs.at("kind", default: kind)
  let noun = (design: "毕业设计", thesis: "毕业论文").at(k, default: none)
  assert(noun != none, message: "kind 只能是 \"design\"（毕业设计）或 \"thesis\"（毕业论文）")
  (
    noun: noun,
    cover: sys.inputs.at("cover-title", default: if cover-title == none { "本科" + noun } else { cover-title }),
    header: sys.inputs.at("header-title", default: if header-title == none { "南通大学" + noun } else { header-title }),
  )
}

#let _resolve-sections(overrides) = {
  for (name, enabled) in overrides {
    assert(name in _section-defaults, message: "未知的文档部分：" + name)
    assert(type(enabled) == bool, message: "sections." + name + " 须为布尔值")
  }
  let res = _section-defaults + overrides
  for name in res.keys() {
    let val = sys.inputs.at("show-" + name, default: none)
    if val != none {
      assert(val in ("true", "false"), message: "show-" + name + " 只能是 true 或 false")
      res.at(name) = val == "true"
    }
  }
  res
}

#let _chapter-prefix(loc) = {
  let prefix = _appendix-prefix.at(loc)
  if prefix != none { prefix }
  else {
    let nums = counter(heading).at(loc)
    str(if nums.len() > 0 { nums.first() } else { 1 })
  }
}

#let _chapter-numbering(..nums) = {
  let pos = nums.pos()
  if pos.len() == 1 { [第#numbering("一", pos.first())章] }
  else { numbering("1.1.1", ..pos) }
}

#let _scoped-numbering(n) = context [#_chapter-prefix(here()).#n]

#let _reset-chapter-counters() = {
  counter(figure.where(kind: image)).update(0)
  counter(figure.where(kind: table)).update(0)
  counter(figure.where(kind: raw)).update(0)
  counter(math.equation).update(0)
}

/// 根据 sections 开关条件输出内容，避免关闭部分时正文交叉引用悬空。
#let when-section(name, body, otherwise: []) = context {
  if _sections-state.get().at(name) { body } else { otherwise }
}

/// 致谢（另起一页，小三黑体加粗居中，纳入目录）。
#let acknowledgement(body) = when-section("acknowledgement", {
  heading(level: 1, numbering: none, supplement: none, outlined: true)[致#h(1em)谢]
  body
})

/// 附录（另起一页，重置图表、代码与公式计数并以 A/B/... 编号，纳入目录）。
#let appendix(title: none, body) = when-section("appendix", {
  _appendix-counter.step()
  context _appendix-prefix.update(numbering("A", .._appendix-counter.get()))
  _reset-chapter-counters()
  heading(level: 1, numbering: none, supplement: none, outlined: true)[附#h(1em)录]
  if title != none and title != "" {
    heading(level: 2, numbering: none, outlined: false, title)
  }
  body
})

#let _date-text(date) = {
  if type(date) == str { date }
  else { str(date.year) + "年" + str(date.month) + "月" + str(date.day) + "日" }
}

#let _cover-field(label, value) = {
  grid(
    columns: (3.2cm, 6.2cm),
    column-gutter: 0.25em,
    align: (left + horizon, center + horizon),
    text(font: hei, size: 18pt, weight: "bold", label),
    box(
      width: 100%,
      stroke: (bottom: 0.75pt),
      inset: (bottom: 2pt),
      align(center, text(font: song, size: 16pt, cjk-latin-spacing: none, value)),
    ),
  )
  v(0.7em)
}

#let _cover(meta, names) = {
  set page(header: none, footer: none, numbering: none)
  set align(center)
  set text(top-edge: 0.8em, bottom-edge: -0.2em)
  set par(leading: 0.45em, spacing: 0.45em, first-line-indent: 0pt)
  block(width: 100%, height: 100%)[
    #v(1fr)
    #image("assets/ntu-logo.png", width: 10.42cm)
    #v(0.63cm)
    #image("assets/ntu-badge.png", width: 3.31cm, height: 3.31cm)
    #v(0.65cm)
    #text(font: hei, size: 42pt, weight: "bold", names.cover)
    #v(0.7cm)
    #table(
      columns: (1.12cm, 12.53cm),
      rows: (auto,),
      stroke: 0.5pt,
      inset: (x: 8pt, y: 6pt),
      align: center + horizon,
      block(height: 2.15cm, align(center + horizon)[
        #set text(font: hei, size: 18pt)
        #set par(leading: 0.2em)
        题
        #v(0.45em, weak: true)
        目
      ]),
      {
        set text(font: hei, size: 18pt)
        set par(leading: 0.45em, justify: false)
        meta.title
        if meta.subtitle != none [
          #linebreak()
          #meta.subtitle
        ]
      },
    )
    #v(2.6cm)
    #_cover-field("学生姓名：", meta.author)
    #_cover-field([专#h(2em)业：], meta.major)
    #_cover-field("指导教师：", meta.advisor)
    #_cover-field("完成日期：", _date-text(meta.date))
    #v(1.6fr)
  ]
}

#let _sign-line(label, width: 6em) = [#label#box(width: width, stroke: (bottom: 0.75pt))[]]

#let _declaration(names) = {
  set page(header: none, footer: none, numbering: none)
  set text(font: song, size: 14pt, .._line-box(_line-decl))
  set par(justify: true, first-line-indent: (amount: 2em, all: true), leading: 0pt, spacing: 0pt)
  v(2em)
  align(center, text(size: 22pt, weight: "bold")[诚#h(0.5em)信#h(0.5em)承#h(0.5em)诺#h(0.5em)书])
  v(1.2em)
  [#("本人承诺：所呈交的" + names.noun + "是本人在导师指导下进行的研究成果。除了文中特别加以标注和致谢的地方外，其中不包含其他人已发表或撰写过的研究成果。参与同一工作的其他同志对本研究所做的任何贡献均已在文中作了明确的说明并表示了谢意。")]
  v(2.2em)
  align(right)[
    #set par(first-line-indent: 0pt)
    #_sign-line([签#h(0.5em)名：])
    #h(0.8em)
    #_sign-line([日#h(0.5em)期：])
    #h(1em)
  ]
  v(3.2em)
  align(center, text(size: 22pt, weight: "bold")[本论文使用授权说明])
  v(1.2em)
  [本人完全了解南通大学有关保留、使用学位论文的规定，即：学校有权保留论文及送交论文复印件，允许论文被查阅和借阅；学校可以公布论文的全部或部分内容。]
  v(0.5em)
  [（#strong[保密的论文在解密后应遵守此规定]）]
  v(2.2em)
  pad(left: 2em)[
    #set par(first-line-indent: 0pt, justify: false)
    #_sign-line("学生签名：", width: 4.5em)
    #h(0.6em)
    #_sign-line("指导教师签名：", width: 4.5em)
    #h(0.6em)
    #_sign-line("日期：", width: 4.5em)
  ]
}

#let _keywords(label, items, font: song, gap: 0pt) = {
  v(_line-body)
  set par(first-line-indent: 0pt, leading: 0pt, spacing: 0pt, justify: false)
  grid(
    columns: (auto, 1fr),
    column-gutter: gap,
    align: left + top,
    text(font: font, size: 14pt, weight: "bold", label),
    text(font: font, size: 12pt, items),
  )
}

#let _render-table-figure(it) = {
  if it.body.func() != table { return it }
  _table-uid.step()
  context {
    let repeats = counter("ntu-table-repeat-" + str(_table-uid.get().first()))
    let tbl = it.body
    let fields = tbl.fields()
    let raw-children = fields.remove("children")
    let cols = fields.at("columns", default: 1)
    let ncols = if type(cols) == int { cols } else { cols.len() }
    let head-idx = raw-children.position(c => c.func() == table.header)
    let custom-stroke = "stroke" in fields
    let num = it.counter.display(it.numbering)
    let caption-line = if it.caption != none { [表#num#h(0.5em)#it.caption.body] }

    set text(.._small-text)
    set par(.._small-par)

    layout(size => {
      let page-h = page.height - _margins.top - _margins.bottom
      let is-long = head-idx != none and measure(tbl, width: size.width).height + 28pt > page-h
      let items = raw-children
      let rule-heavy = table.hline(stroke: 1pt)
      let rule-light = table.hline(stroke: 0.5pt)

      if head-idx != none {
        let header = items.at(head-idx)
        let hfields = header.fields()
        let hcells = hfields.remove("children")
        assert(not is-long or hfields.at("repeat", default: true), message: "跨页长表的 table.header 不可设置 repeat: false")
        let cap-cell = if is-long {
          (table.cell(colspan: ncols, stroke: none, fill: none, inset: (x: 0pt, top: 0pt, bottom: 5pt))[
            #repeats.step()
            #context {
              set par(justify: false)
              if repeats.get().first() == 1 { if caption-line != none { align(center, caption-line) } }
              else { align(right)[续表#num] }
            }
          ],)
        } else { () }
        let wrapped = if custom-stroke { (..cap-cell, ..hcells) }
          else { (..cap-cell, rule-heavy, ..hcells, rule-light) }
        items.at(head-idx) = table.header(..hfields, ..wrapped)
        if not custom-stroke {
          if is-long and not items.any(c => c.func() == table.footer) {
            items.push(table.footer(repeat: true, rule-heavy, table.cell(colspan: ncols, stroke: none, inset: 0pt)[]))
          } else if not is-long {
            items.push(rule-heavy)
          }
        }
      } else if not custom-stroke {
        items = (rule-heavy, ..items, rule-heavy)
      }

      let built = if custom-stroke { pad(x: 0.5pt, table(..fields, ..items)) }
        else { table(stroke: none, ..fields, ..items) }
      let content = if is-long { built } else {
        align(center)[
          #if caption-line != none { block(width: 100%, above: 0pt, below: 5pt, caption-line) }
          #built
        ]
      }
      block(width: 100%, above: 10pt, below: 10pt, breakable: is-long, content)
    })
  }
}

#let _render-ref(it) = context {
  let el = it.element
  if el == none or it.form == "page" { return it }
  let is-fig = el.func() == figure and el.numbering == _scoped-numbering
  let is-eq = el.func() == math.equation and el.numbering != none
  if not (is-fig or is-eq) { return it }
  let loc = el.location()
  let prefix = _chapter-prefix(loc)
  let ctr = if is-fig { el.counter } else { counter(math.equation) }
  let n = ctr.at(loc).first()
  let sup = if it.supplement == auto { el.supplement }
    else if type(it.supplement) == function { it.supplement(el) }
    else { it.supplement }
  link(loc)[#sup#if is-fig [#prefix.#n] else [（#prefix.#n）]]
}

/// 南通大学本科毕业设计 / 毕业论文模板主入口。
#let ntu-bachelor(
  kind: "design",
  cover-title: none,
  header-title: none,
  sections: (:),
  title: "",
  subtitle: none,
  author: "",
  major: "",
  advisor: "",
  date: (year: 2026, month: 6, day: 1),
  abstract: [],
  keywords: (),
  abstract-en: [],
  keywords-en: (),
  body,
) = {
  let names = _resolve-names(kind, cover-title, header-title)
  let sections = _resolve-sections(sections)
  _sections-state.update(sections)

  if sections.abstract {
    assert(keywords.len() >= 3 and keywords.len() <= 5, message: "中文关键词须为 3–5 个")
  }
  if sections.abstract-en {
    assert(keywords-en.len() >= 3 and keywords-en.len() <= 5, message: "英文关键词须为 3–5 个")
  }
  if sections.abstract and sections.abstract-en {
    assert(keywords-en.len() == keywords.len(), message: "中英文关键词数量须一致")
  }

  set document(title: title, author: author)
  set page(
    paper: "a4",
    binding: left,
    margin: _margins,
    header-ascent: 0pt,
    footer-descent: 0pt,
    numbering: none,
  )
  set text(
    font: song,
    fallback: false,
    size: 12pt,
    lang: "zh",
    region: "cn",
    hyphenate: false,
    overhang: false,
    .._line-box(_line-body),
  )
  set par(
    justify: true,
    leading: 0pt,
    spacing: 0pt,
    first-line-indent: (amount: 2em, all: true),
  )
  set heading(numbering: _chapter-numbering)
  set math.equation(
    supplement: [式],
    numbering: n => context text(font: song, size: 12pt)[（#_chapter-prefix(here()).#n）],
  )
  set figure(gap: 0.6em)
  set table(inset: (x: 6pt, y: 4pt))
  set bibliography(title: [参考文献], style: "assets/gb-t-7714-2015-numeric.csl")

  show ref: _render-ref
  show cite: it => if sections.references { it + "\u{2060}" } else { [] }
  show math.equation.where(block: true): set block(above: 10pt, below: 10pt)

  // 代码块按源文件行编号，折行不另计。
  show raw: set text(font: ("DejaVu Sans Mono", ..song), size: 0.9em, cjk-latin-spacing: none)
  show raw.where(block: true): it => {
    set text(size: 10.5pt, .._line-box(1em))
    set par(.._small-par, justify: false)
    show regex("\S{32}"): token => token + box([]) // 允许长标识符折行
    block(
      spacing: 10pt, inset: (x: 10pt, y: 8pt), fill: white, stroke: 0.5pt,
      grid(
        columns: (auto, 1fr), align: (right, left),
        column-gutter: 1em, row-gutter: _small-par.leading,
        ..it.lines.map(row => (str(row.number), row.body)).flatten(),
      ),
    )
  }

  // 代码清单：标题置顶，按章独立编号，允许跨页。
  show figure.where(kind: raw): set figure(supplement: [代码], numbering: _scoped-numbering)
  show figure.where(kind: raw): set figure.caption(position: top)
  show figure.where(kind: raw): set block(spacing: 10pt, breakable: true)

  // 插图：五号宋体居中，图题位于图下方，图号与图题空一格。
  show figure.where(kind: image): set figure(supplement: [图], numbering: _scoped-numbering)
  show figure.where(kind: image): set block(above: 10pt, below: 10pt)
  show figure.where(kind: image): set text(.._small-text)
  show figure.where(kind: image): set par(.._small-par)

  // 插图和代码清单共用题注格式。
  show figure.caption: it => {
    set text(.._small-text)
    set par(.._small-par, justify: false)
    let prefix = if it.numbering != none [#it.supplement#it.counter.display(it.numbering)#h(0.5em)]
    align(center)[#prefix#it.body]
  }

  // 表格：默认三线表，表题位于表上方居中，长表自动跨页并重复表头与底线。
  show figure.where(kind: table): set figure(supplement: [表], numbering: _scoped-numbering)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set block(breakable: true)
  show figure.where(kind: table): _render-table-figure

  // 参考文献：另起一页，五号宋体/Times New Roman，固定行距 19pt，续行对齐正文。
  show bibliography: it => if sections.references {
    set text(font: song, size: 10.5pt, .._line-box(_line-ref))
    set par(first-line-indent: 0pt, hanging-indent: 0pt, leading: 0pt, spacing: 0pt, justify: false)
    show grid: set grid(column-gutter: 0.5em)
    // CSL 1.0 默认中文 locale 会将外文多作者省略为“等”，此处按学校规范替换为“et al”。
    show regex("([A-Za-z]), 等\."): m => m.text.replace(", 等.", ", et al.")
    it
  } else { [] }

  // 一级标题：小三黑体加粗居中，另起一页，段前段后 0.5 行，1.5 倍行距（目录为 3 倍行距）。
  show heading.where(level: 1): it => {
    let is-en = it.body == [ABSTRACT]
    let is-toc = it.body == [目#h(2em)录]
    set text(font: if is-en { _latin } else { hei }, size: 15pt, weight: "bold", .._line-box(_line-body))
    set par(first-line-indent: 0pt, leading: 0pt, justify: false)
    pagebreak(weak: true)
    if it.numbering != none { _reset-chapter-counters() }
    block(
      width: 100%,
      above: _heading-gap,
      below: _heading-gap,
      inset: if is-toc { (y: 11.7pt) } else { 0pt },
      sticky: true,
      breakable: false,
      align(center)[
        #if it.numbering != none {
          context numbering(it.numbering, ..counter(heading).at(it.location()))
          h(1em)
        }
        #it.body
      ],
    )
  }

  // 二、三级标题：宋体加粗顶格，1.5 倍行距；二级四号段前段后 0.5 行，三级小四段前段后 0 行。
  show heading.where(level: 2).or(heading.where(level: 3)): it => {
    let is-l2 = it.level == 2
    let gap = if is-l2 { _heading-gap } else { 0pt }
    set text(font: song, size: if is-l2 { 14pt } else { 12pt }, weight: "bold", .._line-box(_line-body))
    set par(first-line-indent: 0pt, leading: 0pt, justify: false)
    block(width: 100%, above: gap, below: gap, sticky: true, breakable: false)[
      #if it.numbering != none {
        context numbering(it.numbering, ..counter(heading).at(it.location()))
        h(0.5em)
      }
      #it.body
    ]
  }

  // 目录条目：1.5 倍行距；一级四号宋体顶格，二级小四宋体缩进 2 字，三级小四楷体缩进 4 字。
  set outline.entry(fill: box(width: 1fr, repeat(gap: 0.16em)[.]))
  show outline.entry: it => {
    set text(
      font: if it.level >= 3 { kai } else { song },
      size: if it.level == 1 { 14pt } else { 12pt },
      .._line-box(_line-body),
    )
    set par(leading: 0pt, spacing: 0pt, first-line-indent: 0pt, justify: false)
    pad(left: (it.level - 1) * 24pt, block(width: 100%, above: 0pt, below: 0pt)[
      #it.indented(it.prefix(), it.inner())
    ])
  }

  // 封面与诚信承诺书
  _cover(
    (title: title, subtitle: subtitle, author: author, major: major, advisor: advisor, date: date),
    names,
  )
  pagebreak()
  if sections.declaration {
    _declaration(names)
    pagebreak()
  }

  // 前置部分（摘要、目录）：页眉小五宋体左对齐，页脚大写罗马页码居中。
  set page(
    numbering: "I",
    header: block(width: 100%, height: _margins.top, inset: (top: 1.2cm))[
      #set text(font: song, size: 9pt, top-edge: 0.8em, bottom-edge: -0.2em)
      #set par(first-line-indent: 0pt, leading: 0pt, spacing: 0pt)
      #align(top + left)[
        #names.header
        #v(2pt)
        #line(length: 100%, stroke: 0.75pt)
      ]
    ],
    footer: block(width: 100%, height: _margins.bottom, inset: (bottom: 1.5cm))[
      #set text(font: song, size: 9pt, top-edge: "bounds", bottom-edge: "bounds")
      #set par(first-line-indent: 0pt, leading: 0pt, spacing: 0pt)
      #align(center + bottom)[#context counter(page).display()]
    ],
  )
  counter(page).update(1)

  if sections.abstract {
    heading(level: 1, numbering: none, supplement: none, outlined: true)[摘#h(2em)要]
    abstract
    _keywords([关键词：], keywords.join("；"), font: song)
  }

  if sections.abstract-en {
    heading(level: 1, numbering: none, supplement: none, outlined: true)[ABSTRACT]
    set text(font: _latin, size: 12pt, lang: "en")
    set par(leading: 0pt, first-line-indent: (amount: 2em, all: true))
    abstract-en
    _keywords([Keywords:], keywords-en.join(", "), font: _latin, gap: 0.3em)
  }

  if sections.toc {
    heading(level: 1, numbering: none, outlined: false, bookmarked: true)[目#h(2em)录]
    set par(leading: 0pt, spacing: 0pt, first-line-indent: 0pt)
    outline(title: none, depth: 3, indent: 0em)
  }

  // 正文从阿拉伯数字 1 开始连续编页。
  pagebreak(weak: true)
  set page(numbering: "1")
  counter(page).update(1)
  body
}
