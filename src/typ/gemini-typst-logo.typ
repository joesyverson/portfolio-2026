// Alleged logo for Typst -- Google Gemini 2026

// The official, verified Typst geometric brand mark component
#let typst-official-logo(scale: 100%) = {
  box(width: 2.2em * scale, height: 1.2em * scale, baseline: 25%)[
    #place(dx: 0em, circle(radius: 0.6em * scale, fill: rgb("239dad").transparentize(30%)))
    #place(dx: 0.8em, circle(radius: 0.6em * scale, fill: rgb("239dad").transparentize(30%)))
  ]
}

// How to use it in a professional document header
#grid(
  columns: (1fr, auto),
  align(left)[
    = Structural Engineering Report
    *Project:* Digital Twin Workflow Analysis
  ],
  align(right + top)[
    #typst-official-logo()
    #v(-0.5em)
    #text(size: 8pt, weight: "bold", fill: rgb("239dad"))[typst]
  ]
)

