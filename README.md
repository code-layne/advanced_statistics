# AP Statistics Curriculum

A LaTeX-based curriculum for AP Statistics, organized by unit and lesson. Includes slides, notes, activities, homework, exit tickets, and answer keys — all built from source into print-ready PDFs.

## Status

As of November 2026 the first semester is written, built, and released.

| Unit | Title | Lessons | Assessments | State |
| --- | --- | ---: | --- | --- |
| 1 | Exploring One-Variable Data | 8 (1.0–1.7) | mid-unit quiz, unit test | authored · released `unit01-v1` |
| 2 | Exploring Two-Variable Data | 5 (2.1–2.5) | unit test, review extras | authored · released `unit02-v1` |
| 3 | Collecting Data | 5 (3.1–3.5) | unit test | authored · released `unit03-v1` |
| — | Semester 1 cumulative final | — | final + practice final | authored, PDFs in `semester1/built/` |
| 4–9 | Probability through Inference for Slopes | 54 | sample tests (no Unit 4 test yet) | scaffolded in the original shape, not yet authored |

Units are deliberately shorter than the CED: the live `lessonYY/` directories are the truth, and
`COURSE_OUTLINE.md` still carries the original plan for the later units.

## How a lesson is taught

Course policy lives in [`LESSON_SHAPE.md`](LESSON_SHAPE.md); the skeletons and per-component
spec live in [`templates/lesson/`](templates/lesson/). Lessons are authored with the shared
`lesson-planning` skill, which reads that profile before writing anything — change
`LESSON_SHAPE.md` first when a convention changes.

Every authored lesson is a **gradual release (I do → we do → you do)** sized for one 55-minute
period:

| Phase | Minutes | Component |
| --- | --- | --- |
| Warm-up | 5 | `warmup` (one page) |
| Guided notes & practice, row by row, then Guided Practice together | 34 | `notes` |
| Whole-class debrief | 8 | in the plan only |
| Start the homework alone, teacher circulating | 8 | `homework` |

- **Guided notes** are a vocabulary box plus one *Main Ideas / Notes* table: each row a short
  definition to complete and a grid of short problems (the teacher works the first, the class
  the rest). The last row is Guided Practice. Target 12–14 problems on 1–4 pages, usually 2.
  `unit01/lesson03` is the exemplar.
- **AP Practice** is a graded, AP-style component with square choice boxes and 2-inch rubric
  boxes; it and the homework have no page limit.
- **Homework is on paper** and due after two study halls, never "next class".
- **The cover is a contents list** with a *Keep in Mind* box of the lesson's ideas (never its
  process). There is no group activity: the notes carry the whole release. One-off handouts
  outside the packet are allowed (`unit03/lesson02/table_activity`).

Unit 1 was authored before the compact page budget and runs longer; it is left as is.

## Structure

Each lesson lives in `unitXX/lessonYY/`, with the lesson plan in `main.tex` at the lesson root
and one subdirectory per component:

- `cover` (lesson cover sheet — contents list)
- `warmup` / `warmup_key`
- `notes` / `notes_key` (Guided Notes & Practice)
- `ap_practice` / `ap_practice_key` (graded)
- `homework` / `homework_key` (graded)
- `slides` (Beamer deck)
- `rubrics/` (one YAML rubric per free-response part, read by the grading system)

A two-day lesson adds `warmup_day2` / `warmup_day2_key`. Units 4–9 still use the original
scaffold (`activity`, `exit_ticket`, objective box) and will be regenerated in the current shape
as they are authored.

Each unit also holds:

| Directory | What it is |
| --- | --- |
| `unit_cover/`, `binder_cover/` | unit packet cover and binder spine/cover |
| `tests/` | `actual_test`, `practice_test`, `study_guide`; keys in `test_keys/` |
| `quizzes/` | mid-unit quiz (Unit 1): `actual_quiz`, `sample_quiz`, `study_guide`; keys in `quiz_keys/` |
| `sample_test/`, `sample_test_key/` | the practice test as published to students |
| `rubrics/` | rubrics for the unit's tests and quizzes |
| `extras/`, `warmups/` | standalone handouts outside the packet (Unit 2: review warm-up, test cheat sheet, parent-visit sheet, a day-2 warm-up) |

`semester1/` is laid out like a unit's assessments and holds the **Semester 1 cumulative final**
(Units 1–3): a 100-point scored final (20 multiple choice, 5 short numeric, 3 five-part
free-response questions, one per unit, weighted like the AP exam), a parallel practice final, a
four-page study guide, both keys, and 30 College Board–style rubrics. Its built PDFs are
committed in `semester1/built/`. It is reached by the grading targets but kept out of every
packet.

Shared machinery lives in `shared/` (style packages `apstats-*.sty`, the `lesson.mk` / `unit.mk`
/ `tests.mk` build includes, the cover and pagination scripts, `pdf2pptx.py`, and `release.sh`).
The College Board CED is in `spec/`.

## Work products

A lesson builds five files into `target/compiled/unitXX/`:

| File | What it is |
| --- | --- |
| `lessonYY_plan.pdf` | the lesson plan |
| `lessonYY_slides.pdf` | the deck printed — 3 slides per page with a ruled note column |
| `lessonYY_slides.pptx` | the deck projected — one full-page slide image each (Google Slides imports this) |
| `lessonYY_student.pdf` | cover + blank components, numbered packet-wide, components starting on a recto |
| `lessonYY_key.pdf` | the same packet answered, page for page with the student one |

Both slide files come from the one Beamer deck in `slides/main.tex` — edit that and rebuild,
never the products.

Units aggregate the student and key packets into `unitXX_student.pdf` / `unitXX_key.pdf`, renumbered
unit-wide; the root does the same into `curriculum_student.pdf` / `curriculum_key.pdf`.

## Getting the Source

`math-shared/` is a git submodule, [code-layne/math-shared](https://github.com/code-layne/math-shared),
which holds the grading package shared across the courses. It sits at the project root, not under
`shared/`: the build searches `shared/` recursively, and `math-shared/examples` holds `main.tex`
files a component build would pick up. Clone with it:

```bash
git clone --recurse-submodules https://github.com/code-layne/advanced_statistics
```

In a clone made without `--recurse-submodules`, run `git submodule update --init` once. Ordinary
builds still work without the submodule. Only the grading targets below need it.

## Building from Source

Requires [XeLaTeX](https://tug.org/xetex/), `latexmk`, poppler (`pdfunite`, `pdftoppm`,
`pdfinfo`), and Python 3. The `.pptx` writer uses only the standard library.

```bash
make                              # all five products for every lesson
make -C unit01/lesson03 all       # just one lesson
make -C unit01/lesson03 slides    # both slide forms (PDF + PPTX)
make -C unit01 student            # unit01_student.pdf (+ the keys it aligns against)
make -C semester1/tests all && make -C semester1/test_keys all   # Semester 1 final + keys
make student                      # curriculum_student.pdf
make key                          # curriculum_key.pdf
make check-names                  # fail if any graded document carries a name line
make clean | make distclean
```

Output lands in `target/`: per-component PDFs under `target/unitXX/lessonYY/<comp>/`,
products and packets under `target/compiled/`.

### Grading

The graded components (AP Practice, homework, quizzes and tests) mark each answer with
`\gradedblank` from `math-shared/grading.sty`. `manifest` works on one graded component at a
time; a lesson's `roster-packets` covers every graded component in its packet. Both run from the
root, a unit, or the component's own directory, and `ROSTER` may start with `~/`:

```bash
make -C unit01/lesson03 manifest COMP=homework           # blank + key, manifest.json, blank/key check
make roster-packets LESSON=unit01/lesson03 ROSTER=~/Mathematics/rosters/roster-map.csv SECTION="Advanced Statistical Analysis"
make roster-packets COMP=semester1/tests/actual_test ROSTER=~/Mathematics/rosters/roster-map.csv SECTION="Advanced Statistical Analysis"
make roster-packets COMP=unit01/tests/actual_test ROSTER=~/Mathematics/rosters/roster-map.csv SECTION="Advanced Statistical Analysis"
make manifest COMP=unit01/lesson03/homework              # the first line, from the root
make -C unit01/tests manifest COMP=actual_test           # unit tests: tests/ (keys in test_keys/)
make -C unit01/quizzes manifest COMP=actual_quiz         # quizzes: quizzes/ (keys in quiz_keys/)
make -C unit01 manifest COMP=lesson03/homework           # the same, from the unit directory
```

A lesson's `roster-packets` builds one copy of the student packet per student, in roster order,
into `target/compiled/<unit>/lessonYY_roster.pdf`: the student's name is preprinted on the lesson cover's
Name line, and every graded component in the packet (AP Practice, homework, or both) is their
personalized copy, whose QR codes and id strip carry only their tracking id. Each component starts
on a fresh sheet, so the student tears the graded sheets out and turns them in without a name; the
cover stays in the packet. Lesson packets have no separate name sheet. `roster-packets`, for a
lesson or a test, also builds each graded component's `manifest.json`, the answer key
`grading ingest` reads, so after `make distclean` the packet build is the only grading step
needed.
Tests and quizzes do: their first page is a name cover sheet that is torn off and fed into the
grading system, and is never scanned with the work. The roster
PDFs carry student names on the covers; `target/` is never committed, and `roster-map.csv` lives
outside the repository (see math-shared's README).

## Downloading Prebuilt PDFs

Each unit is published on the [Releases](../../releases) page as `unitXX-vN`; Units 1–3 are
out as `unit01-v1`, `unit02-v1`, and `unit03-v1` (November 2026). A release carries
`unitXX_student.pdf`, `unitXX_key.pdf`, and a zip of the full teacher kit: both unit packets,
every lesson's plan, slides (PDF and PPTX), student and key packets, the unit covers and sample
test, plus every standalone document the unit builds (tests, keys, quizzes, warm-ups, extras).

The repository is public, so releases are public too, answer keys and actual tests included.
Roster packets (student names) are never packaged.

To cut one (builds locally, needs `gh` signed in, HEAD committed and pushed):

    make package UNIT=unit02    # build + zip into target/release/, no upload
    make release UNIT=unit02    # same, then publish GitHub Release unit02-vN (N auto-increments)

`VERSION=3` forces the number; `NOBUILD=1` packages what is already in `target/`.

## License

TBD
