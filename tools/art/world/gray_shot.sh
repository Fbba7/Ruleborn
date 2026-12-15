#!/usr/bin/env bash
# A world model in plain gray (gray_shot.gd), for judging form apart from paint.
#
#   bash tools/art/world/gray_shot.sh client/art/world/vault.glb out.png close|low [AIM_Y]
set -euo pipefail
cd "$(dirname "$0")/../../.."
glb=$(realpath "$1")
out=$(realpath -m "$2")
godot=${RULEBORN_GODOT:-$HOME/.cache/ruleborn/Godot_v4.7.2-stable_linux.x86_64}
GLB=$glb SHOT=$out VIEW=${3:-close} AIM_Y=${4:-1.0} timeout 300 xvfb-run -a -s "-screen 0 900x900x24" \
  "$godot" --rendering-driver opengl3 --path client -s "$(realpath tools/art/world/gray_shot.gd)" 2>&1 | grep -v "^$" | tail -5
[ -s "$out" ] && echo "wrote $out"
