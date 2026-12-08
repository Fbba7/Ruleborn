# Vault, round 21: a tipped star gem

- **What changed:**
  - The top gem is a tipped five-point star, in a pink that parts from the purple roof (gem palette `#FFE0F6`, `#FF5ECB`, `#9A1880`).
  - It glows a little (emission 0.48).
- **Measures** (`tools/render/audit.py`, heist_play and heist_close):
  - **D29 area**, vault against hearth: 1.51 at play, 1.68 at close (at least 1.5).
  - **Heads seen:**
    - Play: c0 1.0, c1 0.93, c2 0.06, g0 1.0, g1 1.0.
    - Close: c0 1.0, c1 0.08, c2 0.99, g1 0.97.
    - Main's audit (2ca4e6d3) has the same low lines (c2 0.06 at play, c1 0.08 at close), so the vault adds no new cover.
  - **Budget at heist_play:** 58,718 triangles and 89 calls (main 59,158 and 91).
- **Score:** about 14/20 at play, 15/20 at close.
  - The star is the accent the sheet asks for (line 6).
