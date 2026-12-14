// Localized strings for English ("en") and Simplified Chinese ("zh-Hans").
// Structured as a plain dictionary so additional languages can be added cleanly.

#let strings = (
  en: (
    outline: [Outline],
    contents: [Contents],
    summary: [Summary],
    abstract: [Abstract],
    keywords: [Keywords],
    references: [References],
    appendix: [Appendix],
    figure: [Figure],
    table: [Table],
    equation: [Equation],
    date: [Date],
    to: [To],
    from: [From],
    cc: [cc],
    subject: [Subject],
    enclosure: [Enclosure],
    closing: [Sincerely,],
    contact: [Contact],
    acknowledgments: [Acknowledgments],
    thanks: [Thank you],
    questions: [Questions?],
    caption-sep: [. ],
    sep: [ · ],
    months: (
      "January", "February", "March", "April", "May", "June",
      "July", "August", "September", "October", "November", "December",
    ),
    date-fmt: (d, m, y) => d + " " + m + " " + y,
  ),
  zh-Hans: (
    outline: [目录],
    contents: [目录],
    summary: [摘要],
    abstract: [摘要],
    keywords: [关键词],
    references: [参考文献],
    appendix: [附录],
    figure: [图],
    table: [表],
    equation: [式],
    date: [日期],
    to: [收件人],
    from: [发件人],
    cc: [抄送],
    subject: [主题],
    enclosure: [附件],
    closing: ([此致], [敬礼！]),
    contact: [联系方式],
    acknowledgments: [致谢],
    thanks: [谢谢],
    questions: [欢迎提问],
    caption-sep: [　],
    sep: [ · ],
    months: none,
    date-fmt: (d, m, y) => y + "年" + m + "月" + d + "日",
  ),
)

/// Normalize a language tag to "en" or "zh-Hans".
#let lang-key(lang) = {
  let l = lower(lang)
  if l in ("zh", "zh-hans", "zh-cn", "zh-sg", "zh-sc") { "zh-Hans" }
  else if l.starts-with("en") { "en" }
  else { panic("sci-propos: lang must be \"en\" or \"zh-Hans\", got " + repr(lang)) }
}

/// Text language/region arguments for Typst `set text(...)`.
#let text-lang(key) = (
  en: (lang: "en"),
  zh-Hans: (lang: "zh", region: "cn"),
).at(key)

/// Look up a localized string, falling back to English.
#let word(key, name) = strings.at(key, default: strings.en).at(name, default: strings.en.at(name))

/// Format a `datetime` in the given language. Content passes through unchanged.
#let format-date(key, date) = {
  if type(date) != datetime { return date }
  let months = word(key, "months")
  let m = if months == none { str(date.month()) } else { months.at(date.month() - 1) }
  (word(key, "date-fmt"))(str(date.day()), m, str(date.year()))
}
