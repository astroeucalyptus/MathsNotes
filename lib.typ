// USED IN THE LIB
#import "@preview/headcount:0.1.1":*
#import "@preview/tschich:0.2.0": *
#import "@preview/outrageous:0.4.1"
#import "@preview/headcount:0.1.1": *
#import "@preview/faboxyst:0.1.0":*  // FOR THM BOXES
#show: faboxyst.with(theme: themes.notebook)

// USED IN THE BODY
#import "@preview/physica:0.9.8": *

// https://github.com/dogeystamp/mousse-notes/tree/main

// THINGS TO ADD
// - Being able to reference the thms
// - 

#let gv_course_type = state("course_type", "testVal")
#let gv_heading_font = state("heading_font", "testVal")
#let gv_non_heading_font = state("non_heading_font", "testVal")
#let gv_thm_level = state("thm_level", "testVal")

#let course_colour(course_type) = {
	if course_type == [maths] {
		rgb("#006f29")//mm_green
	} else if course_type == [physics] {
		rgb("#df0021")// mm_red
	} else if course_type == [science] {
		rgb("#c90095") // mm_fuchsia
    }else if course_type == [astro] {
        rgb("ffb638")
	} else if  course_type == [testCourseType] {
	    rgb("#00ffff")
	} else {
		rgb("000000")}
}

#let LaTeXNotes(
    // course_name only accepts {maths, physics, science, astro, and nothing} 
    // in future will need to formulate a better way of assigning these colours 

	author: [],
	title: [],
    date: [],
    year: [],
    course_type: [],
    course_name: [],
    thm_level: 5,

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
        margin: (top: 3cm, bottom: 3cm, left: 3cm, right: 3cm),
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





#let course_type_update(course_type_update) = {
    gv_course_type.update(course_type_update)
}

// #let math-counter = counter("theorem")
// #show heading: reset-counter(math-counter, levels: current_thm_level)
// #let math_number() = context math-counter.display(dependent-numbering("1.1", levels: current_thm_level))

#let math-counter = counter("theorem")
#show heading: it => context { reset-counter(math-counter, levels: gv_thm_level.get())}
#let math_number() = context math-counter.display(dependent-numbering("1.1", levels: gv_thm_level.get()))


#let maths_block_template(
		label_text, 
		block_name, 
		body, 
    box_outline: none, 
    box_clean: false,

    show_number: true,
		//show-number: true, 

) = context { 
    math-counter.step() 
    let number = if show_number { math_number() } else { "" }
    let current_type = gv_course_type.get()
    let current_colour = course_colour(current_type)
    let current_heading_font = gv_heading_font.get()
    let current_non_heading_font = gv_non_heading_font.get()
    

    if box_clean {
    [
        #text(fill: current_colour, weight: "bold")[#label_text #number #if block_name != none {text(style: "italic", weight: "regular")[#block_name]}]
    ]
    v(-0.4em)
    pad(left: 1em)[#text(font: current_non_heading_font)[#body]]
    v(0.5em)
    
    } else {
        [      
            #fabox(
                title: [#label_text #number~~~#text(style: "italic")[#block_name]], 
                colour: current_colour, 
                ..if box_outline != none {(frame: box_outline,)},
            )[#body]
        ]
    } 
}

#let theorem(block_name, title: none, body) = maths_block_template("Theorem", block_name, body, box_outline: white)
#let corollary(block_name, title: none, body) = maths_block_template("Corollary", block_name, body)
#let lemma(block_name, title: none, body) = maths_block_template("Lemma", block_name, body)
#let proposition(block_name, title: none, body) = maths_block_template("Proposition ", block_name, body)

#let definition(block_name, title: none, body) = maths_block_template("Definition", block_name, body)
#let proof(block_name, title: none, body) = maths_block_template("Proof", block_name,body)
#let law(block_name, title: none, body) = maths_block_template("Law", block_name, body)
#let principal(block_name, title: none, body) = maths_block_template("Principal", block_name, body)
#let properties(block_name, title: none, body) = maths_block_template("Properties", block_name, body)

#let example(block_name, title: none, body) = maths_block_template("Example", block_name, body, box_clean: true )
 