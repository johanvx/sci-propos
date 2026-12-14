// High-data-ink-ratio vector figures for the solver-benchmark example.
// All paddings scale with font size `fs`, so the same plots render cleanly
// across reports (8.5pt), slides (11.5pt), and A0 posters (24pt).

#let _ink = rgb("#141414")
#let _sec = rgb("#47484c")
#let _muted = rgb("#5e616d")
#let _subtle = rgb("#b2bbbe")
#let _rule = rgb("#c4cbcf")

/// Log-log spatial convergence plot with direct curve labels (no legend box).
#let convergence-plot(accent: _ink, w: 340pt, h: 195pt, fs: 11pt) = {
  let pad-l = fs * 4.0
  let pad-r = fs * 8.6
  let pad-t = fs * 2.1
  let pad-b = fs * 3.1
  let pw = w - pad-l - pad-r
  let ph = h - pad-t - pad-b
  let sw = fs * 0.065

  let xs = (0.0, 0.333, 0.667, 1.0)
  let x-labels = ("1/32", "1/64", "1/128", "1/256")
  let y-map(v) = (calc.log(v, base: 10) - (-5.0)) / 3.0
  let px(t) = pad-l + t * pw
  let py(v) = pad-t + (1.0 - y-map(v)) * ph

  let baseline = (6.2e-3, 3.1e-3, 1.55e-3, 7.8e-4)
  let proposed = (4.12e-3, 1.04e-3, 2.61e-4, 6.53e-5)

  box(width: w, height: h, {
    place(top + left, line(start: (pad-l, pad-t + ph), end: (pad-l + pw, pad-t + ph), stroke: sw + _sec))
    place(top + left, line(start: (pad-l, pad-t), end: (pad-l, pad-t + ph), stroke: sw + _sec))

    for (val, lab) in ((1e-2, $10^(-2)$), (1e-3, $10^(-3)$), (1e-4, $10^(-4)$), (1e-5, $10^(-5)$)) {
      let yy = py(val)
      if val > 1e-5 {
        place(top + left, line(start: (pad-l, yy), end: (pad-l + pw, yy), stroke: (paint: _rule, thickness: sw * 0.65, dash: "dotted")))
      }
      place(top + left, dx: 0pt, dy: yy - fs * 0.52,
        box(width: pad-l - fs * 0.55, align(right, text(size: fs * 0.88, fill: _muted, lab))))
    }

    for (t, lab) in xs.zip(x-labels) {
      let xx = px(t)
      place(top + left, line(start: (xx, pad-t + ph), end: (xx, pad-t + ph + fs * 0.3), stroke: sw + _sec))
      place(top + left, dx: xx - fs * 2.2, dy: pad-t + ph + fs * 0.48,
        box(width: fs * 4.4, align(center, text(size: fs * 0.88, fill: _muted, number-width: "tabular", lab))))
    }

    place(top + left, dx: pad-l, dy: pad-t + ph + fs * 1.85,
      box(width: pw, align(center, text(size: fs * 0.92, fill: _sec)[Grid spacing $h$])))
    place(top + left, dx: pad-l, dy: 0pt,
      text(size: fs * 0.92, fill: _sec)[$L_2$ error])

    let r0 = fs * 0.22
    let r1 = fs * 0.26
    for i in range(xs.len() - 1) {
      place(top + left, line(start: (px(xs.at(i)), py(baseline.at(i))), end: (px(xs.at(i + 1)), py(baseline.at(i + 1))), stroke: (sw * 2.0) + _subtle))
      place(top + left, line(start: (px(xs.at(i)), py(proposed.at(i))), end: (px(xs.at(i + 1)), py(proposed.at(i + 1))), stroke: (sw * 2.5) + accent))
    }
    for i in range(xs.len()) {
      place(top + left, dx: px(xs.at(i)) - r0, dy: py(baseline.at(i)) - r0, circle(radius: r0, fill: _subtle))
      place(top + left, dx: px(xs.at(i)) - r1, dy: py(proposed.at(i)) - r1, circle(radius: r1, fill: accent))
    }

    place(top + left, dx: px(1.0) + fs * 0.65, dy: py(baseline.last()) - fs * 0.55,
      text(size: fs * 0.9, fill: _muted)[Baseline ($p = 1.0$)])
    place(top + left, dx: px(1.0) + fs * 0.65, dy: py(proposed.last()) - fs * 0.55,
      text(size: fs * 0.9, weight: "bold", fill: accent)[Proposed ($p = 2.0$)])
  })
}

/// Horizontal wall-clock time comparison bars (direct value labels, zero axis clutter).
#let runtime-bars(accent: _ink, w: 360pt, h: 138pt, fs: 12pt) = {
  let items = (
    ("Explicit RK4", 3.2, false),
    ("BDF2 + ILU(0)", 2.4, false),
    ("BDF2 + AMG", 1.4, true),
  )
  let max-v = 3.5
  let label-w = fs * 9.2
  let val-w = fs * 3.4
  let bar-max = w - label-w - val-w
  let row-h = h / items.len()

  box(width: w, height: h, {
    for (i, (name, val, focus)) in items.enumerate() {
      let y = i * row-h
      let bh = row-h * 0.46
      let by = y + (row-h - bh) / 2
      let bw = (val / max-v) * bar-max
      place(top + left, dx: 0pt, dy: y,
        box(width: label-w - fs * 0.7, height: row-h, align(right + horizon,
          text(size: fs, weight: if focus { "bold" } else { "regular" }, fill: if focus { _ink } else { _sec }, name))))
      place(top + left, dx: label-w, dy: by,
        rect(width: bw, height: bh, fill: if focus { accent } else { _subtle }, stroke: none))
      place(top + left, dx: label-w + bw + fs * 0.6, dy: y,
        box(height: row-h, align(left + horizon,
          text(size: fs, weight: if focus { "bold" } else { "regular" }, fill: if focus { accent } else { _muted },
            number-width: "tabular", str(val) + " s"))))
    }
  })
}

/// Strong-scaling efficiency curve with direct end labels.
#let scaling-plot(accent: _ink, w: 340pt, h: 195pt, fs: 11pt) = {
  let pad-l = fs * 3.8
  let pad-r = fs * 6.8
  let pad-t = fs * 2.1
  let pad-b = fs * 3.1
  let pw = w - pad-l - pad-r
  let ph = h - pad-t - pad-b
  let sw = fs * 0.065

  let xs = (0.0, 0.25, 0.5, 0.75, 1.0)
  let x-labs = ("256", "512", "1 024", "2 048", "4 096")
  let eff-ilu = (1.00, 0.91, 0.80, 0.67, 0.52)
  let eff-amg = (1.00, 0.98, 0.95, 0.91, 0.87)

  let px(t) = pad-l + t * pw
  let py(v) = pad-t + (1.0 - (v - 0.4) / 0.65) * ph

  box(width: w, height: h, {
    place(top + left, line(start: (pad-l, pad-t + ph), end: (pad-l + pw, pad-t + ph), stroke: sw + _sec))
    place(top + left, line(start: (pad-l, pad-t), end: (pad-l, pad-t + ph), stroke: sw + _sec))

    for (val, lab) in ((1.0, "100%"), (0.8, "80%"), (0.6, "60%"), (0.4, "40%")) {
      let yy = py(val)
      if val > 0.4 {
        place(top + left, line(start: (pad-l, yy), end: (pad-l + pw, yy), stroke: (paint: _rule, thickness: sw * 0.65, dash: "dotted")))
      }
      place(top + left, dx: 0pt, dy: yy - fs * 0.5,
        box(width: pad-l - fs * 0.55, align(right, text(size: fs * 0.88, fill: _muted, number-width: "tabular", lab))))
    }
    for (t, lab) in xs.zip(x-labs) {
      let xx = px(t)
      place(top + left, line(start: (xx, pad-t + ph), end: (xx, pad-t + ph + fs * 0.3), stroke: sw + _sec))
      place(top + left, dx: xx - fs * 2.2, dy: pad-t + ph + fs * 0.48,
        box(width: fs * 4.4, align(center, text(size: fs * 0.85, fill: _muted, number-width: "tabular", lab))))
    }

    place(top + left, dx: pad-l, dy: pad-t + ph + fs * 1.85,
      box(width: pw, align(center, text(size: fs * 0.92, fill: _sec)[Processor cores])))
    place(top + left, dx: pad-l, dy: 0pt,
      text(size: fs * 0.92, fill: _sec)[Parallel efficiency])

    let r0 = fs * 0.22
    let r1 = fs * 0.26
    for i in range(xs.len() - 1) {
      place(top + left, line(start: (px(xs.at(i)), py(eff-ilu.at(i))), end: (px(xs.at(i + 1)), py(eff-ilu.at(i + 1))), stroke: (sw * 2.0) + _subtle))
      place(top + left, line(start: (px(xs.at(i)), py(eff-amg.at(i))), end: (px(xs.at(i + 1)), py(eff-amg.at(i + 1))), stroke: (sw * 2.5) + accent))
    }
    for i in range(xs.len()) {
      place(top + left, dx: px(xs.at(i)) - r0, dy: py(eff-ilu.at(i)) - r0, circle(radius: r0, fill: _subtle))
      place(top + left, dx: px(xs.at(i)) - r1, dy: py(eff-amg.at(i)) - r1, circle(radius: r1, fill: accent))
    }

    place(top + left, dx: px(1.0) + fs * 0.65, dy: py(eff-ilu.last()) - fs * 0.52,
      text(size: fs * 0.9, fill: _muted)[ILU(0) (52%)])
    place(top + left, dx: px(1.0) + fs * 0.65, dy: py(eff-amg.last()) - fs * 0.52,
      text(size: fs * 0.9, weight: "bold", fill: accent)[AMG (87%)])
  })
}
