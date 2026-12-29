#!/usr/bin/env python3
"""Check that each script in scripts.wombat/ has the functions that it calls.

A script has its own functions and those of the scripts that it inherits from.
The server drops a call of any other one, and names the script in its log. A
function that no script has is taken for one of the server.

usage: ci/check-calls.py [rundir]
"""

import re
import sys
from pathlib import Path

TEXT = re.compile(r'"[^"]*"')
PARENT = re.compile(r"^inherits (\w+);", re.M)
FUNCTION = re.compile(r"^(?:function|forward) \w+ (\w+)\(", re.M)
CALL = re.compile(r"\b(\w+)\(")
# The server has these too, for the scripts that do not see those of globals.m, pet.m and orderchaos.m.
SERVERS = {"isChaosGuard", "isHumanBodyType", "isOnAnyMulti", "isOrderGuard", "isOwnedPet"}


def main():
    rundir = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parent.parent
    scripts = {f.stem: TEXT.sub('""', f.read_text("latin-1")) for f in (rundir / "scripts.wombat").glob("*.m")}
    own = {name: set(FUNCTION.findall(text)) for name, text in scripts.items()}
    anybodys = set().union(*own.values())
    missing = []
    for name in sorted(scripts):
        chain = [name]
        while (parent := PARENT.search(scripts[chain[-1]])) and parent[1] in scripts and parent[1] not in chain:
            chain.append(parent[1])
        has = SERVERS.union(*(own[script] for script in chain))
        missing += [f"{name}.m has no {call}" for call in sorted(set(CALL.findall(scripts[name])) & anybodys - has)]
    print("\n".join(missing + [f"{len(scripts)} scripts, {len(missing)} calls of a function that a script lacks"]))
    return 1 if missing or not scripts else 0


if __name__ == "__main__":
    sys.exit(main())
