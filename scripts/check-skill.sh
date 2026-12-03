#!/bin/sh
# Сторож навыка: каждый метод T-Invest, названный в навыке tinvest-reference
# в виде <Service>/<Method>, есть в справочнике docs/TINVEST-REFERENCE.md
# (в виде <Service>.<Method>). Печатает только провал; "OK" на успехе.
set -u
cd "$(dirname "$0")/.." || exit 2

skill=.opencode/skills/tinvest-reference/SKILL.md
ref=docs/TINVEST-REFERENCE.md
[ -f "$skill" ] && [ -f "$ref" ] || {
    echo "FAIL skill: нет $skill или $ref"
    exit 1
}

failed=0
# Методы берутся только из навыка: навык может называть меньше, чем знает
# справочник, но не больше.
for m in $(grep -oE '[A-Za-z]+Service/[A-Za-z]+' "$skill" | sort -u); do
    svc=${m%/*}
    meth=${m#*/}
    grep -qF "${svc}.${meth}" "$ref" || {
        echo "FAIL skill: $m есть в навыке, но нет в $ref"
        failed=1
    }
done
[ "$failed" -eq 0 ] && echo "OK: навык tinvest-reference соответствует справочнику"
exit "$failed"
