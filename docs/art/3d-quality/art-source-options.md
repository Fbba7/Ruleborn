# Where the art comes from: the options

The overseer, 8 December 2026, at the owner's request ("Write the comparison
of other ways to make the art"), after order 10 and the stop of the same
day. Nothing here is decided: spending money is the owner's alone (order 9).
Prices are rough ranges from general market knowledge, not quotes; check
them before buying.

## Why the question

- **Today the art is written as code.** Agents sculpt and paint every
  building, prop and creature with scripts (`tools/art/`), and a verifier
  compares pictures blind.
- **It improves, but slowly.** From 7 to 8 December: 13 reviews, 3 merges,
  10 send-backs, most for "only slight" gains. The owner's whole-screen
  score went from 4 to 5 of 20; the bar is about 16.
- **It is not cheap.** The builder sessions of 8 December cost about $11
  to $30 each at API prices, so one day of four builders and the lead
  came to a few hundred dollars of usage.
- **What is left to make:**
  - 17 building kinds, each with four levels: 68 models;
  - 43 creature kinds, rigged and animated;
  - props and ground for six realms.

Agents are good at the parts that are rules and code: lighting, ground
shaders, effects, layout, markers, tests, performance. They are weakest at
hand-made finish (painted detail, appealing shapes, characters), which is
exactly what the owner's bar asks for.

## The options

| Option | What it is | Rough cost | Time to first result | Quality ceiling | Main risks |
|---|---|---|---|---|---|
| **A. Keep going as is** (order 10: two builders) | Agents keep sculpting in code | Usage only, about a third of 8 December's rate | Now | Uncertain; so far about 5 to 6 of 20 on the owner's scale | Many rounds for small gains; the bar may never be met |
| **B. Buy a stylised asset kit** | Ready-made fantasy village or town packs (Fab, Unity Asset Store, itch.io, Synty and similar) imported into Godot | About $30 to $300 for several packs | 1 to 3 days to try one | Good, but someone else's look; hard to match 68 upgrade levels and Ruleborn's own buildings | The style is not Ruleborn's own. Licences usually forbid publishing the source files, and **this repository is public**: the files must stay out of git or the repository must go private |
| **C. A freelance 3D artist for the key pieces** | Commission the hero pieces in the right style, then agents fit them into the game | Roughly $150 to $600 per building model, $400 to $1,500 per rigged character. Example: vault, house and 8 key buildings at one level ≈ $2,000 to $5,000; all 68 building levels ≈ $10,000 to $30,000 | 1 to 3 weeks for the first pieces | Highest: a skilled artist can reach that game's level of finish | Finding the right artist; a style guide and reviews from the owner; slower turnaround; budget grows with 43 creatures |
| **D. AI 3D-model tools** | Text or image to textured 3D model (Meshy, Tripo, Rodin and similar), then cleaned up and fitted by agents | About $20 to $120 a month in subscriptions | 1 day to test on 2 or 3 props | Good for props and simple buildings; weaker and less consistent on hero buildings and characters; messy meshes need clean-up | Uneven style from piece to piece; check each tool's licence for commercial use; the mesh budget on phones |
| **E. Hybrid (the overseer's recommendation)** | Artist or kit for the hero art (C or B); AI tools for props (D); agents keep the light, ground shaders, effects, integration and checks (where they do well) | About $2,000 to $6,000 to start (concept sheet, vault, house, 4 to 6 key buildings, 2 or 3 characters), plus a small monthly tool fee | 1 to 3 weeks | High, and in Ruleborn's own style | Needs the owner's reviews of the artist's work; the files must be kept out of the public repository |

## The overseer's recommendation

1. **Try D first, because it is cheap.** For one day, generate 2 or 3
   props and one building with an AI 3D tool, fit them into the heist
   scene, and score them blind against today's main on the same sheet.
   If they clearly beat the code-made pieces, use the tool for props and
   simple buildings.
2. **Then decide on C for the hero art.** Commission a style sheet plus
   the vault and the house. If the owner scores them near the bar, extend
   to the key buildings and the main creatures.
3. **Keep agents on what they do well.** The light, ground shaders,
   effects, markers, integration, performance and the blind checks; drop
   them from hand-sculpting hero art.
4. **Decide the repository first.** Bought or commissioned art must not be
   published in a public repository unless its licence allows it. Either
   make the repository private, or keep art files in private storage that
   the build pulls in.

## What the owner decides

- Whether to spend money, and how much (none of B, C or D is free).
- Whether the repository stays public.
- Which option, if any, to try first. With no decision, the program stays
  stopped. At a restart it would follow option A under order 10.

**Decided, 14 December 2026.** The owner restarted the program
("Continue") and then chose, in the chat of the overseer session: "I want
to keep going as is, option A". The agents keep making the art under
order 10. Nothing is spent, and the repository's visibility is not
changed. Options B to E stay closed unless the owner reopens them.
