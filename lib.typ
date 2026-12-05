// USED IN THE LIB
#import "@preview/headcount:0.1.1":*
#import "@preview/tschich:0.2.0": *
#import "@preview/outrageous:0.4.1"
#import "@preview/faboxyst:0.1.0":*  // FOR THM BOXES
#show: faboxyst.with(theme: themes.notebook)

// USED IN THE BODY
#import "@preview/physica:0.9.8": *

// https://github.com/dogeystamp/mousse-notes/tree/main

// THINGS TO ADD
// - Being able to reference the thms
// - 


// #let gv_heading_font = state("heading_font", "testVal")
// #let gv_non_heading_font = state("non_heading_font", "testVal")
// #let gv_thm_level = state("thm_level", "testVal")
// 
// 
#let gv_heading_font = state("heading_font", ("New Computer Modern",))
#let gv_non_heading_font = state("non_heading_font", ("New Computer Modern",))
#let gv_thm_level = state("thm_level", 2) 











// ==========================================
// THEOREM NUMBERING AND REFERENCES
// Adapted from Obelisk Lite
// ==========================================

#let thm-counter = counter("theorem")

#let theorem-rules(it, base-level: 2, pattern: "1.1.1") = {

    // Initialise shared theorem counter.
    thm-counter.update((1,))

    // Reset theorem numbering when relevant headings change.
    show heading: heading-element => {
        heading-element

        if heading-element.numbering != none and heading-element.level <= base-level {
            context {
                thm-counter.update(counter(heading).get() + (1,))
            }
        }
    }

    // Reference formatting.
    show ref: reference => {
        let el = reference.element

        let theorem-kinds = (
            "theorem",
            "definition",
            "proposition",
            "lemma",
            "corollary",
            "example",
            "law",
            "principal",
            "properties",
            "proof",
        )

        // Only process our custom theorem figures.
        if el == none or el.func() != figure or el.kind not in theorem-kinds {
            return reference
        }

        let location = el.location()

        // Reference by title: @thm:name[!]
        if reference.supplement == [!] {
            if el.caption != none {
                return link(location, el.caption.body)
            }
        }

        // Reference by number: @thm:name
        return link(
            location,
            [
                #el.supplement
                #numbering(pattern, ..thm-counter.at(location))
            ],
        )
    }

    it
}


// ==========================================
// ARGUMENT HANDLING
// ==========================================

#let split-thm-arguments(args, name) = {
    if args.len() == 1 {
        (none, args.at(0))
    } else if args.len() == 2 {
        (args.at(0), args.at(1))
    } else {
        panic(name + " expects 1 or 2 positional arguments.")
    }
}


// ==========================================
// MAIN THEOREM TEMPLATE
// ==========================================

#let maths_block_template(
    label_text,
    figure_kind,
    box_outline: none,
    box_clean: false,
    box_colour: black,
    show_number: true,
    ..args
) = {

    let (block_name, body) = split-thm-arguments(
        args.pos(),
        label_text
    )

    figure(
		// kind: "theorem",
        kind: lower(label_text),
        supplement: label_text,
        caption: block_name,
        outlined: false,
    )[

        #context {

            // Obelisk counter mechanism.
            thm-counter.step(level: gv_thm_level.get() + 1)

            // Generate X.X.n.
            let number = if show_number {
                numbering("1.1", ..thm-counter.get())
            } else {
                none
            }

            // Obtain the existing font.
            let current_non_heading_font = gv_non_heading_font.get()

            // ----------------------------------
            // CLEAN BOXES
            // ----------------------------------

            if box_clean {

                if label_text == "Example" {
					align(left)[
                    #line(length: 100%)
                    #v(-0.5em)

                    
                        #text(fill: box_colour, weight: "bold")[
                            #label_text
                            #if number != none { [ #number] }
                            #if block_name != none {
                                text(style: "italic", weight: "regular")[
                                    #block_name 
                                ] 
                            }
                        ]
					

                    #v(-0.4em)

                    // pad(left: 1em)[
					
                    //     #text(font: current_non_heading_font)[
                    //         #body 
                    //     ]
                    // ]
					#body

                    #v(-0.5em)
                    #line(length: 100%)
					]

                } else {

                    [
                        #text(fill: box_colour, weight: "bold")[
                            #label_text
                            #if number != none { [ #number] }
                            #if block_name != none {
                                text(style: "italic", weight: "regular")[
                                    #block_name
                                ]
                            }
                        ]
                    ]

                    v(-0.4em)

                    pad(left: 1em)[
                        #text(font: current_non_heading_font)[
                            #body
                        ]
                    ]

                    v(0.5em)
                }

            } else {

                // ----------------------------------
                // FABOXY BOXES
                // ----------------------------------

                fabox(
                    title: [
                        #label_text
                        #if number != none { [ #number] }
                        ~~~
                        #if block_name != none {
                            text(style: "italic")[#block_name]
                        }
                    ],
                    colour: box_colour,
                    ..if box_outline != none {
                        (frame: box_outline,)
                    },
                )[
                    #body
                ]
            }
        }
    ]
}


// COLOURED BOXES

// ==========================================
// COLOURED BOXES
// ==========================================

#let theorem(..args) = maths_block_template(
    "Theorem",
    "theorem",
    box_outline: white,
    box_colour: rgb(0, 111, 41),
    ..args
)

#let proposition(..args) = maths_block_template(
    "Proposition",
    "proposition",
    box_colour: rgb(159, 184, 37),
    ..args
)

#let definition(..args) = maths_block_template(
    "Definition",
    "definition",
    box_colour: rgb(168, 69, 0),
    ..args
)

#let law(..args) = maths_block_template(
    "Law",
    "law",
    box_colour: rgb(255, 45, 60),
    ..args
)

#let principal(..args) = maths_block_template(
    "Principal",
    "principal",
    box_colour: rgb(255, 150, 0),
    ..args
)

#let properties(..args) = maths_block_template(
    "Properties",
    "properties",
    box_colour: rgb(70, 200, 240),
    ..args
)


// ==========================================
// UNCOLOURED BOXES
// ==========================================

#let corollary(..args) = maths_block_template(
    "Corollary",
    "corollary",
    ..args
)

#let lemma(..args) = maths_block_template(
    "Lemma",
    "lemma",
    ..args
)

#let proof(..args) = maths_block_template(
    "Proof",
    "proof",
    ..args
)


// ==========================================
// CLEAN BOXES
// ==========================================

#let example(..args) = maths_block_template(
    "Example",
    "example",
    box_clean: true,
    ..args
)




































#let LaTeXNotes(
    // course_name only accepts {maths, physics, science, astro, and nothing} 
    // in future will need to formulate a better way of assigning these colours 

	author: [],
	title: [],
    date: [],
    year: [],
    course_name: [],
    thm_level: 2,

    heading_type: "1.1",
    text_size: 10pt,
    heading_font: ("New Computer Modern", "New Computer Modern Sans", "Libertinus Serif"),
    non_heading_font: ("New Computer Modern", "Libertinus Serif"),
	


  	body
) = {
    // GOLBAL VARIABLE DEFINED
    gv_heading_font.update(heading_font)
	gv_non_heading_font.update(non_heading_font)
    gv_thm_level.update(thm_level)
    // show heading: it => {set text(font: heading_font)}
    set heading(numbering: heading_type)
    show heading: set text(font: heading_font)
    show heading.where(numbering: none): it => none

					// Install theorem numbering and referencing.
					show: theorem-rules.with(base-level: thm_level)
// 					show figure.where(
//     kind: kind => kind in (
//         "theorem",
//         "definition",
//         "proposition",
//         "lemma",
//         "corollary",
//         "example",
//         "law",
//         "principal",
//         "properties",
//         "proof",
//     )
// ): it => {
//     it.body
// }
show figure.caption: none

    set heading(numbering: heading_type)
    set text(font: non_heading_font, size: text_size)
    show outline.entry.where(level: 1): set block(above: 1.2em)

    show outline.entry: outrageous.show-entry.with(
    ..outrageous.presets.typst,
        fill: (none, auto)
    )



    align(center)[
        #v(6cm)
        #text(size: 25pt, weight: "bold")[#title]
        #v(0.5cm)
        #text(size: 15pt, weight: "regular")[#author]
        
        #text(size: 10pt, weight: "regular")[#date]
    ]
    pagebreak()

    set page(
        //margin: tschich(210mm, 297mm),
        margin: (top: 3cm, bottom: 3cm, left: 2cm, right: 2cm),
        numbering: "1",
        footer: context {
            if counter(page).get().first() !=1 {
                //author 
                h(1fr) 
                counter(page).display() 
                h(1fr)
                //course_name
            }
        }
        )

    page(
        margin: (top: 3cm, bottom: 4cm, left: 4cm, right: 4cm),
        )[
            #outline(
            title: [Outline], 
            // depth: 5
            )]
    [Copyright © #author #year] 
	[\  \ No GenAI was used in the researching, writing, or editing of this text.]
	[\  No part of this book may be used or reproduced in any manner for the purposes of training artificial intelligence technologies or systems.]
    
    pagebreak()
    body
}




// SPECIAL HEADINGS 

#let big_1(level:1, showline:true, body, bodytext) = {
    pagebreak()
    heading(level: level, numbering: none, [
    #h(-1em) #text(weight: "bold", size: 15pt)[#body]
       ]) 
    v(3cm)
    align(left)[
        #text(size: 30pt, weight: "bold")[#body]
        // #v(1cm)
    ]
    if showline == true {[
            #line(length: 100%)
            #bodytext
            #line(length: 100%)
    ]} else {
        [#bodytext]
        }
    
    }

#let medium_1(level: 1, body) = {
    pagebreak()
    heading(level: level, numbering: none, [
       #h(-1em)  #text(size: 13pt)[#body]
    ])

    align(left)[
        #v(3cm)
        #text(size: 20pt, weight: "bold")[#body]
        #v(3cm)

    ]
    }

#let small_1(level: 1, body) = {
    heading(level: level, numbering: none, [
        #text(style: "italic")[#body]
        ])
        align(left)[
            #text(size: 17pt, style: "italic")[#body]
            #v(0.5cm)
        ]
        }

#let sub_part(level: 1, body) = {
  heading(level: level, [
    #text()[#body]
  ])
}

#let unnum_heading(level: 1, body) = heading(level: level, numbering: none, body) 
#let TODO(body) = {
	text(fill: red)[*TODO:* #body]
}

// #let math-counter = counter("theorem")
// #show heading: reset-counter(math-counter, levels: current_thm_level)
// #let math_number() = context math-counter.display(dependent-numbering("1.1", levels: current_thm_level))












// #let math-counter = counter("theorem")
// #show heading: it => context { reset-counter(math-counter, levels: gv_thm_level.get())}
// #let math_number() = context math-counter.display(dependent-numbering("1.1", levels: gv_thm_level.get()))


// #let maths_block_template(
//     // The label of the box (like "Theorem")
//     label_text,    
//     // The subname of the box (like "Pythagorean Theorem")
//     block_name,    
//     // self explanatory lmao      
//     body,              
//     // The outline of the box 
//     box_outline: none,  
//     // Wether the box wants the special box, or just the non-boxed section only used for example
//     box_clean: false,   
//     // The colour of the box
//     box_colour: black,
//     // Wether the box uses the numbering system
//     show_number: true,
		

// ) = context { 
//     math-counter.step() 
//     let number = if show_number { math_number() } else { "" }
//     let current_heading_font = gv_heading_font.get()
//     let current_non_heading_font = gv_non_heading_font.get()
    

//     if box_clean {
//         if label_text == "Example"  {
//             line(length: 100%)
//             v(-0.5em)
//             [
//             #text(fill: box_colour, weight: "bold")[#label_text #number #if block_name != none {text(style: "italic", weight: "regular")[#block_name]}]
//             ]
//             v(-0.4em)
//             pad(left: 1em)[#text(font: current_non_heading_font)[#body]]
//             v(-0.5em)
//             line(length: 100%)
//         } else {
//             [
//             #text(fill: box_colour, weight: "bold")[#label_text #number #if block_name != none {text(style: "italic", weight: "regular")[#block_name]}]
//             ]
//             v(-0.4em)
//             pad(left: 1em)[#text(font: current_non_heading_font)[#body]]
//             v(0.5em)
//         }
    
    
//     } else {
//         [      
//             #fabox(
//                 title: [#label_text #number~~~#text(style: "italic")[#block_name]], 
//                 colour: box_colour, 
//                 ..if box_outline != none {(frame: box_outline,)},
//             )[#body]
//         ]
//     } 
// }
// // COLOURED BOXES
// #let theorem(block_name, title: none, body) = maths_block_template("Theorem", block_name, body, box_outline: white, box_colour: rgb(0, 111, 41))
// #let proposition(block_name, title: none, body) = maths_block_template("Proposition ", block_name, body, box_colour: rgb(159,184,37))
// #let definition(block_name, title: none, body) = maths_block_template("Definition", block_name, body, box_colour: rgb(168,69,0))
// #let law(block_name, title: none, body) = maths_block_template("Law", block_name, body, box_colour: rgb(255,45,60))
// #let principal(block_name, title: none, body) = maths_block_template("Principal", block_name, body, box_colour: rgb(255, 150, 0))
// #let properties(block_name, title: none, body) = maths_block_template("Properties", block_name, body, box_colour: rgb(70,200,240))

// // UNCOLOURED BOXES
// #let corollary(block_name, title: none, body) = maths_block_template("Corollary", block_name, body)
// #let lemma(block_name, title: none, body) = maths_block_template("Lemma", block_name, body)
// #let proof(block_name, title: none, body) = maths_block_template("Proof", block_name,body)

// // CLEAN BOXES (i.e not in a box)
// #let example(block_name, title: none, body) = maths_block_template("Example", block_name, body, box_clean: true )





