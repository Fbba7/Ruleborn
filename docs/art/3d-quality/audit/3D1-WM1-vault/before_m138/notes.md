# Before for M138 (round 11 onward)

Rendered on 15 December 2026 from main 8a5a2085 (after 61797e4f, so GR1's
relief is in): the whole of main's `client/` was checked out over the branch
for the run (`git checkout 8a5a2085 -- client`), so `audit.json`'s `head` is
the branch's commit but every model, script and ground is main's.

| Still | Mesh triangles (main) |
| --- | --- |
| heist_play | 58,932 |
| heist_close | 53,820 |
| heist_dusk | 58,718 |
| realm_home | 25,582 |

`vault_measure.json`: area 32,448 against the hearth's 20,606 (ratio 1.575),
drum lower-half luma 69.5.

The gray views of main's vault (left half of each round's `gray_close.jpg`
and `gray_low.jpg`) come from `tools/art/world/gray_shot.sh` on main's
`client/art/world/vault.glb`, node `Shut`.
