# MathNotes
A Typst package for my mathematics notes. 

## Setup
To use MathsNotes in a typst document
```
#show: MathsNotes.with(
    author: [],
	title: [],
    thm_level: 2,
    heading_type: "1.1",
    text_size: 10pt,
    heading_font: ("New Computer Modern", "New Computer Modern Sans", "Libertinus Serif"),
    non_heading_font: ("New Computer Modern", "Libertinus Serif"),
)
```
`thm_level` defines the level that the Theorem Boxes numbering level is. The first (in this case) 2 are derived from the heading level, and the third as the $n$th overall theorem box in the specific level.
## Theorem Boxes

```
#theorem[Some Important Theorem][Statement of said important theorem. $ 2 + 2 = 4 $ ]
```
Renders the following in the same style
- Proposition
- Definition
- Law
- Principal
- Properties
- Corollary
- Lemma
- Proof
And `example` as a toned done version.

## Referencing  
For the example 
```
#theorem[Some Important Theorem][Statement of said important theorem. $ 2 + 2 = 4 $]<thm:some_important>
```
Referencing it with `@thm:some_important` would display the Theorem (or whatever kind is) and then its number. `@thm:some_important[!]` would display the title given to that box, so in this case 'Some Important Theorem' would be rendered. 

Outlines of theorems and the like are also possible with 
```
#outline(
    title: [List of Theorems],
    target: figure.where(kind: "theorem"),
)
```

Used Typst packages
- [physica](https://github.com/Leedehai/typst-physics/) for the ease of use derivatives
- [outrageous](https://github.com/RubixDev/typst-outrageous) for manipulation of the outline
- [faboxyst](https://github.com/fergousA/faboxyst) for the Theorem boxes
I also drew inspiration the package [obelisk](https://typst.app/universe/package/obelisk) for the theorem numbering code. 
