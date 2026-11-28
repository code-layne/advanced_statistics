# Root Makefile — delegates to unit sub-makes and stitches the full curriculum.
#
# Targets:
#   all        build all five work products for every lesson, across all units
#   student    build + merge per-unit student packets, then curriculum_student.pdf
#   key        build + merge per-unit key packets,     then curriculum_key.pdf
#   clean      remove compiled output for all units
#   distclean  clean + remove all build artifacts (target/, .stamps/)
#   check-names  fail if any document that loads grading.sty carries a name line
#              (also run by every `make manifest` and `make roster-packets`)
#   roster-packets  a lesson's packets, one per student, from the root:
#                 make roster-packets LESSON=unit03/lesson01 ROSTER=~/Mathematics/rosters/roster-map.csv [SECTION=…]
#              or a test or quiz: COMP=unit02/tests/actual_test in place of LESSON
#   manifest   make manifest COMP=unit03/lesson01/homework (or COMP=unit02/tests/actual_test)
#   package    make package UNIT=unit02 → build the unit's teacher kit into target/release/ (zip)
#   release    make release UNIT=unit02 → package + publish as GitHub Release unit02-vN (public)
#
# Only the student and key packets aggregate to this level. Each lesson's other
# three products — lessonYY_plan.pdf, lessonYY_slides.pdf and lessonYY_slides.pptx —
# stay in target/compiled/unitXX/; they are per-lesson teacher artifacts, not
# something to bind into one document.

COMPILED_DIR := target/compiled

UNITS := $(patsubst %/Makefile,%,$(sort $(wildcard unit*/Makefile)))

.PHONY: all student key full clean distclean check-names manifest roster-packets package release $(UNITS)

all: $(UNITS)

$(UNITS):
	$(MAKE) -C $@

student:
	@for u in $(UNITS); do $(MAKE) -C $$u student || exit 1; done
	@mkdir -p $(COMPILED_DIR)
	@pdfs=$$(ls $(COMPILED_DIR)/unit*_student.pdf 2>/dev/null | sort); \
	if [ -n "$$pdfs" ]; then \
	  pdfunite $$pdfs $(COMPILED_DIR)/curriculum_student.pdf; \
	  echo "✓  Curriculum student → target/compiled/curriculum_student.pdf"; \
	fi

key:
	@for u in $(UNITS); do $(MAKE) -C $$u key || exit 1; done
	@mkdir -p $(COMPILED_DIR)
	@pdfs=$$(ls $(COMPILED_DIR)/unit*_key.pdf 2>/dev/null | sort); \
	if [ -n "$$pdfs" ]; then \
	  pdfunite $$pdfs $(COMPILED_DIR)/curriculum_key.pdf; \
	  echo "✓  Curriculum key     → target/compiled/curriculum_key.pdf"; \
	fi

full:
	@echo "!  \`make full\` was removed — the curriculum builds two packets:" >&2
	@echo "     make student  → curriculum_student.pdf" >&2
	@echo "     make key      → curriculum_key.pdf     (replaces \`full\`)" >&2
	@echo "   Lesson plans and decks are now standalone per-lesson products:" >&2
	@echo "     target/compiled/unitXX/lessonYY_plan.pdf" >&2
	@echo "     target/compiled/unitXX/lessonYY_slides.pdf" >&2
	@exit 1

package release:
	@test -n "$(UNIT)" || { echo "!  make $@ UNIT=unitXX"; exit 1; }
	@shared/release.sh $(UNIT) $(if $(filter release,$@),--publish)

check-names:
	@python3 shared/check_namelines.py $(UNITS) && echo "✓  No name line on any graded document"

# ── Grading, from the root ────────────────────────────────────────────────────
# LESSON (unitXX/lessonYY) or COMP (unitXX/<path below the unit>) names what to
# build; the call goes to that unit's Makefile, which hands it on. ROSTER may
# start with ~/ and may be relative to this directory.
ROSTER_ABS = $(abspath $(patsubst ~/%,$(HOME)/%,$(ROSTER)))
GRADING_TARGET_PATH = $(patsubst %/,%,$(or $(LESSON),$(COMP)))
GRADING_UNIT = $(firstword $(subst /, ,$(GRADING_TARGET_PATH)))
GRADING_REST = $(patsubst $(GRADING_UNIT)/%,%,$(GRADING_TARGET_PATH))

manifest roster-packets:
	@test -n "$(GRADING_TARGET_PATH)" || { echo "!  set LESSON=unitXX/lessonYY (roster-packets) or COMP=unitXX/<component>, e.g."; \
	  echo "     make roster-packets LESSON=unit03/lesson01 ROSTER=~/Mathematics/rosters/roster-map.csv"; \
	  echo "     make manifest COMP=unit03/lesson01/homework"; exit 1; }
	@test "$(GRADING_REST)" != "$(GRADING_TARGET_PATH)" -a -f "$(GRADING_UNIT)/Makefile" \
	  || { echo "!  $(GRADING_TARGET_PATH) is not unitXX/<something> with a unit Makefile"; exit 1; }
	@$(MAKE) --no-print-directory -C $(GRADING_UNIT) $@ $(if $(LESSON),LESSON,COMP)=$(GRADING_REST) \
	    $(if $(ROSTER),ROSTER="$(ROSTER_ABS)") $(if $(SECTION),SECTION="$(SECTION)")

clean:
	@for u in $(UNITS); do $(MAKE) -C $$u clean; done
	rm -f $(COMPILED_DIR)/curriculum_student.pdf $(COMPILED_DIR)/curriculum_key.pdf \
	      $(COMPILED_DIR)/curriculum_full.pdf

distclean: clean
	rm -rf target .stamps
