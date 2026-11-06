// Google Gemini making shit up about an official Typst logo

// Define the official Typst text stamp
#let typst = [T#box(baseline: 0.25em, stroke: none)[#text(size: 0.85em)[Y]]P#box(baseline: -0.15em, stroke: none)[S]T]

This document was beautifully designed and typeset using #typst.

#align(center + bottom)[
  #text(size: 9pt, fill: luma(100), style: "italic")[
    This document was typeset using Typst #sys.version via the Linux open-source design stack.
  ]
]

