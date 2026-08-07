---
name: report-craft
description: Structure, evidence, and layout rules for standalone report documents that people read top to bottom, such as HTML report pages, design docs, and analysis write-ups. MUST use before writing or restructuring any such document. Sentence-level style is governed by the plain-prose skill; this skill governs what a section is made of and how evidence is shown.
---

# Report Craft

Applies to any standalone document a person reads top to bottom: HTML report pages, design docs, analysis write-ups, postmortems. Follow the plain-prose skill for every sentence inside the document.

## Opening

- Scene first. Open by showing the problem as a concrete moment a reader can picture, before any number or term appears. Numbers follow the scene to size it.
  - GOOD: "로봇이 횡단을 마치고 다시 출발하려는 찰나에 정체 알림이 울립니다."
  - BAD: "본 문서는 오탐 억제 게이트의 설계와 검증 결과를 정리합니다."
- Promise. Close the opening with what the document answers: what it looks at, in what order it decides, and what it guarantees.
- No orphan numbers. A stat tile or headline number may appear in the opening only after the scene has given it meaning.

## Structure

- Headings argue. Write each section heading as the claim the section proves or the question it answers. Reading only the headings must summarize the document.
  - GOOD: "판정 결과는 네 가지입니다", "두 게이트는 보는 시점이 반대입니다"
  - BAD: "검증 결과", "구현 상세"
- One rhythm per section: one short claim paragraph, then the evidence as a card, table, figure, flow list, or log excerpt, then at most one aside that records a reason or a boundary. Do not stack two claims before showing evidence for the first.
- End with what remains. The last section names the open risks and the judgment calls that data did not settle, including where the decision rested on policy rather than measurement.
- Footer states provenance: how the numbers were produced, and what change invalidates them.

## Evidence

- Draw the concept, not decoration. Every figure must render the concept itself: a ratio as a segmented bar, a decision order as a numbered flow with a per-step verdict badge, a time relation as a tick strip, a spatial rule as a top-down sketch. Delete any figure that does not replace sentences.
- Same kind, same frame. Present mechanisms of one kind as identical cards: name, verdict chip, one sentence, and a definition list of threshold and input. Never describe one member in prose and another in a card.
- One real trace. Ground at least one claim in a verbatim excerpt of real data (log lines, frames) with the decisive line marked. A document with only aggregate tables reads as unverified.
- Honest measurement. Define what counts as a hit, a miss, a delay, and a separate event before showing results, and state the trap the definition avoids.
- Guarantees as numbers. State worst-case bounds in a table: what must happen by when, under which branch. Distinguish structural bounds from observed maxima.
- No pseudocode walls. Express a decision procedure as a numbered flow list with an outcome badge per step, grouped by phase markers. Reserve code blocks for actual identifiers, data records, and formulas that lose precision as prose.

## Layout floor

- Body text column at or under 40rem inside a wider shell (about 70rem); only tables, cards, and figures use the full width.
- Line height 1.7 or higher for body text, generous vertical gaps between sections.
- Three text tones only: heading ink, body, muted. Emphasis inside body text uses the heading ink, not a new color.
- One semantic color trio (proceed, stop, hold) shared by chips, badges, bars, and figures. No color used for decoration alone.
- Asides are left-bordered notes with a small uppercase label naming what kind of aside it is.
- Numbers right-aligned with tabular figures; monospace only for code, numbers, and labels.
- Both color schemes styled; respect prefers-color-scheme and the data-theme override.

## Checklist before publishing

- Read only the headings: do they tell the story alone?
- Does the opening show a scene before any number?
- Does every section follow claim, evidence, aside?
- Is there at least one verbatim trace from real data?
- Is there a table that states guarantees or worst-case bounds?
- Is any figure decorative rather than conceptual? Delete it.
- Does the footer say how to reproduce the numbers and what invalidates them?
