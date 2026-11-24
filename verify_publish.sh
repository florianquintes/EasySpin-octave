#!/usr/bin/env bash
set -u
cd "$(git rev-parse --show-toplevel)"
p(){ printf '%-46s %s\n' "$1" "$2"; }

git fetch origin  --quiet
git fetch upstream --tags --quiet 2>/dev/null

# 1 — Tracking korrekt gesetzt?
tr=$(git rev-parse --abbrev-ref octave@{upstream} 2>/dev/null || echo "-")
[ "$tr" = "origin/octave" ] && p "Tracking octave" "OK" || p "Tracking octave" "FEHLT ($tr)"

# 2 — lokal == remote?
[ -z "$(git rev-list octave...origin/octave)" ] \
  && p "octave lokal == origin/octave" "OK" || p "octave lokal == origin/octave" "ABWEICHUNG"

# 3 — Arbeitsverzeichnis sauber?
[ -z "$(git status --porcelain)" ] \
  && p "Arbeitsverzeichnis sauber" "OK" || p "Arbeitsverzeichnis sauber" "DIRTY"

# 4 — main unverändert gegenüber Upstream?
git merge-base --is-ancestor upstream/main main \
  && [ "$(git rev-parse main)" = "$(git rev-parse upstream/main)" ] \
  && p "main == upstream/main" "OK" || p "main == upstream/main" "ABWEICHUNG"

# 5 — octave baut auf main auf?
git merge-base --is-ancestor main octave \
  && p "octave basiert auf main" "OK" || p "octave basiert auf main" "KEIN VORFAHRE"

# 6 — eigene Commits auf octave
p "eigene Commits (main..octave)" "$(git rev-list --count main..octave)"

# 7 — vollständige Dateiliste importiert?
a=$(git ls-tree -r upstream/main --name-only | wc -l)
b=$(git ls-tree -r octave        --name-only | wc -l)
[ "$a" -eq "$b" ] && p "Dateianzahl ($b)" "OK" || p "Dateianzahl" "$b vs upstream $a"

# 8 — echter .m-Quellcode, kein p-code?
n=$(git ls-files '*.p' | wc -l)
[ "$n" -eq 0 ] && p "keine .p-Dateien" "OK" || p "keine .p-Dateien" "$n GEFUNDEN"

# 9 — MEX-Binaries nicht eingecheckt?
n=$(git ls-files '*.mex*' | wc -l)
[ "$n" -eq 0 ] && p "keine .mex im Repo" "OK" || p "keine .mex im Repo" "$n getrackt"

# 10 — Tags vorhanden?
p "Tags" "$(git tag | wc -l) (upstream: $(git ls-remote --tags upstream | grep -vc '\^{}'))"
