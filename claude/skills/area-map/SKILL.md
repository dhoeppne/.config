---
name: area-map
description: Build a short mental map of one area of a codebase (a folder, package, module or feature) before work starts there. Output is a plain-language summary, 1-3 Mermaid diagrams with every node cited to a file, and a ranked list of files to read first. Use when the user is new to part of a codebase, starts a ticket in unfamiliar code, or asks to "map", "explain the area", "give me a mental model of" or "orient me in" some code.
---

# area-map

Give the reader a map of one area of code that they can hold in mind. The map answers four questions:

1. What does this area do, and for whom?
2. What are its main parts?
3. How does data or control move through it?
4. Where does the reader start reading?

The map is short. The reader reads it in 3 minutes before a ticket. It is not a wiki.

## Input

The argument names the area. It can be one of these:

- A path: `apps/api/src/billing`
- A package or module name: `@acme/auth`, `payments`
- A feature or ticket text: "invoice retry", or a pasted ticket description

If there is no argument, ask one question: "Which area do you want mapped?" If a feature name matches more than one area, list the matches (at most 5) and ask the user to pick one.

## Rules

- **Cite or delete.** Every node, edge and claim has a `path:line` that you read in this session. If you cannot cite it, delete it or move it to "Not verified". Never infer a call, a data store or a caller from a name alone.
- **Code for behaviour, docs for rules.** A claim about what the code does needs a code citation. A doc line (`README`, `AGENTS.md`, ADR) is a valid citation only for terms, conventions and rules. A behaviour claim that only a doc supports goes in "Not verified", with the doc line.
- **One area.** Map the area and its direct neighbours only: who calls it and what it calls. Show a neighbour as one node. Do not open the neighbour. For a step inside a neighbour, cite the call site in the area. If a claim depends on how the neighbour works inside, put it in "Not verified".
- **Small diagrams.** At most 15 nodes per diagram. Group nodes in subgraphs by folder or package. If you need more nodes, the scope is too large: split the map, or show the larger parts as one node each.
- **Read, do not write.** Do not change files in the repo. Do not write output files unless the user asks.
- **Use the repo's own words.** Use the names that the code and local docs use. Define each domain term once, at first use.

## Procedure

### 1. Find the area

1. Resolve the argument to a set of files. Use file search and content search.
2. Count the files and lines (`tokei` or `wc -l`). If the area has more than about 60 source files, use a search subagent to survey it. Keep only the subagent's conclusions.
3. Read the local docs in the area and in its parent folders: `README*`, `AGENTS.md`, `CLAUDE.md`, ADRs that mention the area. Docs can be out of date. Check each doc claim against the code before you use it.

### 2. Find the edges

1. **Entry points.** Find how other code reaches the area: package `exports`, public index files, routes, handlers, CLI commands, jobs, event subscribers, UI pages.
2. **Callers.** Search for imports of the area from outside it. Record the 3-5 most important callers.
3. **Dependencies.** Record what the area calls outside itself: other packages, databases, queues, caches, external APIs, environment config.
4. **Core types.** Find the 2-4 types or tables that carry the area's main data.

### 3. Trace the main flow

1. Pick the one flow that most work in this area touches. Usually this is the main request, job or user action.
2. Read the code along that flow from the entry point to the data store or external call. Record each step with `path:line`.
3. If the area has a state machine (a status field with transitions), record the states and the code that changes them.

### 4. Draw the diagrams

Draw 1-3 diagrams. Draw only the diagrams that add information.

| Diagram | When | Mermaid type |
|---|---|---|
| Context | Always | `flowchart LR`: callers on the left, the area's parts in the middle, dependencies on the right |
| Main flow | When the flow has 3 or more steps across files | `sequenceDiagram` |
| States or data | When the area has a status lifecycle or 3 or more related tables | `stateDiagram-v2` or `erDiagram` |

Node shapes in flowcharts:

- `([name])` stadium: entry point
- `[name]` rectangle: module, service or component
- `[(name)]` cylinder: data store
- `{{name}}` hexagon: external system or other team's package

Label each node with the name in the code. Label each edge with a verb: "calls", "reads", "writes", "emits", "renders". Give each node a short id (`A`, `B`, ...) for the legend.

### 5. Verify

Do these checks before you send the map:

1. Each cited path exists, and each cited line shows the thing claimed.
2. Each edge matches a call, import, query or message that you read.
3. Each diagram has 15 nodes or fewer and is valid Mermaid. If `mmdc` is available, render each diagram to check it. If `mmdc` is not available, add one line to "Not verified": "Diagrams not rendered: `mmdc` is not installed."
4. The summary contains no claim that the diagrams and legend do not support.

Move each item that fails to "Not verified", or delete it.

## Output

Send the map in the reply, in this order. Keep the prose below about 40 lines. Diagrams, legend tables and step lists do not count toward this limit. Keep each legend to one row per node and each step list to 10 steps or fewer.

```markdown
# Map: <area name>

<Summary: at most 120 words. What the area does, who uses it, its main parts, the one thing that surprises newcomers.>

## Terms
| Term | Meaning |
<2-5 domain terms from this area. Omit the section if there are none.>

## Context
<mermaid flowchart>

| Id | Node | Where |
| A | <name> | `path:line` |

## Main flow: <flow name>
<mermaid sequenceDiagram, then a numbered list of the steps, each with path:line>

## <States or Data> (only if drawn)

## Start reading here
1. `path:line`: <why this file first, one line>
<3-5 files, ranked. The first file is the best entry point for most tickets.>

## Watch out
<At most 3 items: non-obvious coupling, a known trap, a test that is slow or needs setup. Each with path:line.>

## Not verified
<Claims you could not confirm, and the reason. Omit the section if it is empty.>
```

If the harness has a tool that renders diagrams or HTML pages, offer it in one line after the map. Do not use it unless the user says yes.

## Writing style

Write the summary and all prose in ASD-STE100 style:

- Use active voice and simple present tense.
- Write sentences of 25 words or fewer. Write no semicolons.
- Use one word for one thing. Do not switch between synonyms.
- Use common words. Use verbs, not noun forms ("validates", not "performs validation").
- Do not use idioms or marketing adjectives.
- Keep real uncertainty. "May" stays "may".

## Done when

- [ ] The summary has 120 words or fewer and answers "what" and "for whom".
- [ ] Each diagram has 15 nodes or fewer and every node has a `path:line` in a legend or step list.
- [ ] "Start reading here" has 3-5 ranked files.
- [ ] Each unconfirmed claim is in "Not verified" or deleted.
- [ ] No file in the repo changed.
