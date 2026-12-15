#import "../../lib.typ": *

#show: presentation-theme.with(
  title: [高分辨率数值方法性能评估],
  author: [张明],
  institution: [计算工程研究所],
  date: datetime(year: 2026, month: 12, day: 11),
  lang: "zh-Hans",
  style: "serif",
  accent: rgb("#00561F"),
  slide-level: 3,
  outline-style: "thesis",
  section-label: "top",
  title-rule: true,
  footer-left: auto,
  footer-left-color: "accent",
  numbering: (section: true, subsection: true, title: true),
)

#title-slide()
#outline-slide()

= 方法概述

== 空间离散

=== 有限体积格式
#lead[单色机构主题仅用于标题与结构锚点，正文粗体保持纯黑]

*纯黑加粗正文*与#hl[机构强调色]清晰区分，避免整页彩色文字干扰阅读。

= 实验结果

== 并行扩展性

=== 强扩展测试
在 4 096 核规模下并行效率保持在 87%。

#closing-slide(contact: [zhangming\@example.edu.cn])
