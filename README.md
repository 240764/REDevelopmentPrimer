# Real Estate Development: A Primer

Pat McAllister, Department of Real Estate and Planning, University of Reading.

A living textbook built with [Quarto](https://quarto.org). The website and a
downloadable PDF are rebuilt automatically whenever a change is pushed.

**Read it online:** <https://240764.github.io/REDevelopmentPrimer/>

## How the book is organised

| File | Chapter |
|---|---|
| `index.qmd` | Introduction |
| `chapters/01-development-process.qmd` | 1. Development, Developers and Models of the Development Process |
| `chapters/02-sector-structure.qmd` | 2. The Structure of the Real Estate Development Sector |
| `chapters/03-cycles.qmd` | 3. Booms, Busts, Bubbles and Building Cycles |
| `chapters/04-land-market.qmd` | 4. The Development Land Market |
| `chapters/05-development-finance.qmd` | 5. Financing Real Estate Development: Raising Equity and Debt |
| `chapters/06-development-appraisal.qmd` | 6. An Introduction to Development Appraisal |
| `chapters/07-debt-and-promote.qmd` | 7. Modelling Debt and Promote Structures in Development Appraisal |
| `chapters/08-risk.qmd` | 8. Risk in Real Estate Development |

- `_quarto.yml` holds the book settings (title, chapter order, website and PDF options).
- `images/` holds the chapter covers and figures.
- `.github/workflows/publish.yml` rebuilds and publishes the book.

## Making changes

**In the browser:** open a chapter file on GitHub, click the pencil icon, edit
and commit. The site updates a few minutes later (progress is shown on the
**Actions** tab). Each page of the website also has an "Edit this page" link.

**On your own computer:** install Quarto, then run `quarto preview` in this
folder to see the book update live as you edit.

Chapter text is written in Markdown: `**bold**`, `*italic*`, `## Heading`,
`- bullet`, and footnotes as `[^1]`. Chapters are numbered automatically;
section numbers inside each chapter are typed into the headings.
