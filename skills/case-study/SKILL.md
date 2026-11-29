---
name: case-study
description: Write a client-facing Benmore Technologies case study in Markdown for benmore.tech, in the house style of the published case studies (Profectus, Astra, The 357 Company, Metior Pro). Use when the user asks for a case study, client story, success story, project write-up for the website, or to rewrite or audit one. Plain language, mobile-friendly Markdown, every number and quote sourced, sections flex to the evidence (impact, problem, how we solved it).
---

# Benmore case study

A case study is a sales document read on a phone by a business owner who is not technical. It has one job: make the
reader think "they could do that for me". Write it like a good magazine feature: concrete, calm, specific, and
proud without bragging.

## 1. Gather before writing

Read every source in full before drafting. Record where each fact came from; a fact with no source is cut.

| Source | What to take from it |
|---|---|
| The user's notes and the questionnaire below | Client, users, goals, timeline claims |
| Client messages (Slack, email, meeting notes) | The client's own words, real moments, decisions |
| Public reviews (Trustpilot) | Quotable testimonial, verbatim |
| The repo, PRs, issues | What was built, counts, dates, who built what |
| Earlier case studies for the same client | Continuity: build on them, do not repeat them |
| benmore.tech/case-studies | House style; check one or two before each new piece |

Questionnaire (fill what the evidence supports; leave the rest empty, never invent):

1. **Basics:** project name, client name and title, client website, live URL, one-sentence description, user types.
2. **Before us:** how they worked, what triggered the search, each pain point, who felt it.
3. **Scoping:** original vision, what was prioritised, the one thing it had to do well.
4. **What we built:** each major feature, what it does, why it matters to the client.
5. **How:** the hard problems and how they were solved (in business terms; no tech stack unless the user asks).
6. **Results:** what launched, what changed, numbers, quotes, revenue or time impact.
7. **Lessons:** two to four honest takeaways.

## 2. Structure (flex it)

Default order. Drop any section the evidence cannot fill; merge thin ones. Never pad.

1. **One `#` title** (the only H1; a CMS uses it as the page title) **+ an italic subtitle** that tells the result as a
   tiny story: who, what they did, what happened ("The owner asked ChatGPT what he could pay for each lot. He bought 2
   loads on its advice."). Never a feature description.
2. **Meta line:** `Industry · City, State · N min read` (about 230 words per minute).
3. **Byline:** `A Benmore Technologies case study, in partnership with <Client> (<City, ST>).`
4. **At a glance:** 2-column table with a real header row (`| Project | Details |`, never `| | |`), 5 to 8 rows.
5. **Key results:** 3 to 4 bold numbers, each with a short label.
6. **The situation before us** (the problem).
7. **What we built** (how we solved it), with the core idea as one bold-lead blockquote.
8. **How it works** (optional): numbered steps.
9. **Results and impact:** before/after table, the client's words, what it is worth.
10. **What comes next** (optional).
11. **Lessons learned** (optional, 2 to 4 bullets).
12. **More from <industry>** (optional): 1 to 3 links to related benmore.tech case studies, each with a one-line
    description that states only what the linked page itself says.
13. **Closing CTA:** `### Building something like this?` then one or two lines and a link to https://benmore.tech.

Impact first: if the strongest thing is a result, lead with it in the subtitle and At a glance.

## 3. Mobile-friendly Markdown rules

- Plain CommonMark/GFM only: headings, paragraphs, bold, lists, tables, blockquotes, links. No HTML, Mermaid,
  emoji, footnotes or code blocks (code blocks scroll sideways on phones and look technical).
- Tables: at most **2 columns** (3 only when every cell is a few words). Cells under about 15 words.
- Paragraphs: 1 to 3 sentences. One idea per paragraph.
- Headings: `##` for sections, `###` for subsections. No numbered headings beyond what the page already does.
- Numbers as numerals with units: 186, $40,000, 10 hours, 1,400 head.
- Links: descriptive text, full https URLs.
- "Charts": present numbers as bold stat lines or a ranked 2-column table. Never draw ASCII charts.
- At most 6 tables in a piece and never 3 in a row; turn a short table into bullets.
- No double colons, no empty header rows, no headings that repeat the sentence right under them.

## 4. Voice and language

- Third person for the client ("Trevin", "Meridian"), "we" for Benmore.
- No jargon. Replace technical words with what they do for the reader:

| Instead of | Write |
|---|---|
| MCP, API, endpoint, integration | connector, link, connects to |
| tools, functions | abilities, things it can do |
| deploy, ship, PR, commit | launch, release, improvement |
| RBAC, permissions model | who can see what |
| idempotent, retry-safe | safe to try again |
| read-back, verification | double-check |
| database, backend, sync | records, system, kept up to date |
| LLM, model | AI assistant (name it: ChatGPT, Claude) |

- No hype words: revolutionary, seamless, cutting-edge, game-changer, leverage, robust, unlock (unless quoted).
- Prefer the client's own words over our adjectives. One great quote beats three claims.
- Short and long sentences mixed. Active voice. No rhetorical questions in a row.
- No unsourced absolutes ("never", "always", "every", "seconds", "from day one") unless the source says it.
- Never phrase a safeguard as a denial ("customers are never told something that didn't happen"); say what it does
  ("customers hear about a change only after it is saved").
- Use the same names and spellings as the client's public pages and earlier case studies (feedlot vs feedyard,
  product spelling); quotes keep the speaker's own spelling.

## 5. Evidence rules (non-negotiable)

- Every number has a source (message, review, repo count, client statement). Keep a source list for the user.
- Quotes are verbatim. Trim with an ellipsis only at sentence boundaries; never change words or names. Link the
  public source when there is one.
- Private messages (Slack, email) are quoted publicly only with the client's permission: say so to the user.
- Savings claims: use the client's own wording ("in the thousands") unless there is a measured figure.
- Credit people accurately. If the user wants a personal byline, match it to what the record shows (who led, who
  built which parts); do not write anything a public review or the repo contradicts.
- Speed and effort claims (hours, days) come from the user; state them as given and make sure nothing else in the
  piece contradicts them.
- Never name a third party (other clients, prospects, auction houses, vendors) without the user's say-so; describe them
  instead ("a national video auction").
- Dates: tie each event to the date the source gives, and check relative words ("tomorrow", "the night before")
  against the message timestamp.
- Attribute a public review to the name the review page shows. If it differs from the client contact, attribute to the
  company ("Meridian Cattle, on Trustpilot") and tell the user.
- Facts about the client's past must agree with earlier published case studies; read them, do not paraphrase from
  memory.
- Key results: each bullet restates a source, nothing added (not "at prices from his breakevens" unless he said so).
- Counts come from the current source of truth (the live registry or data), not an older planning doc; if the count
  is moving or unclear, say "hundreds of" instead of a stale exact number.
- Scope every capability exactly as the product's own rules do ("each extracted claim", "where the study covers it"),
  never "every" or "all" by default.
- Avoid wording that implies endorsement by a firm, association or study named in the piece ("market reference", not
  "built on"; "documents she wrote for it", not "her firm's documents"); add a no-affiliation line when it applies.
- Respect the client's own product rules (a PRODUCT.md or brand guide may forbid time-saving or accuracy claims
  without measured evidence; then claim capabilities, not outcomes).

## 6. Writer workflow

1. Gather (section 1) and write a source list: fact -> where it came from.
2. Ask the user, in one interactive batch, only what the sources cannot answer: impact numbers, quote permissions,
   credit, links to related case studies, anything a rule above blocks.
3. Draft to the structure and rules above.
4. **Cold audit:** hand the file, this SKILL.md and the source list to a separate reviewer agent (strongest model
   available, e.g. Fable or Opus) told to refute it: factual errors and contradictions first, then overreach,
   jargon, mobile rendering, polish. It returns findings with exact replacement text and a verdict.
5. Apply every blocking finding; apply polish findings unless they fight a user decision. Re-run the checklist.
6. Hand over: file path, the source list, and what the user must confirm.

## 7. Audit before handing over

Run this checklist and fix every miss:

- [ ] Subtitle states an outcome a business owner cares about.
- [ ] A reader skimming only headings, bold text and tables gets the whole story.
- [ ] No table wider than 2 columns (3 only if every cell is tiny); no code blocks; no HTML.
- [ ] Zero words from the jargon list; zero hype words.
- [ ] Every number and quote is in the source list; quotes match the source exactly.
- [ ] Nothing contradicts a public source (reviews, the client's site, earlier case studies).
- [ ] Sections with no evidence were removed, not padded.
- [ ] Ends with the CTA and a link to https://benmore.tech.
- [ ] One H1; the subtitle is a result told as a story.
- [ ] Every date, name and review attribution matches its source; no third party named without approval.
- [ ] No more than 6 tables and never 3 in a row.
- [ ] Related-link descriptions say only what the linked page says.
- [ ] Read time in the meta line matches the word count.

Deliver: the Markdown file path, the source list (fact -> source), and anything the user must confirm (quote
permissions, claims you could not verify).
