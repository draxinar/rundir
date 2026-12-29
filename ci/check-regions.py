#!/usr/bin/env python3
"""Check uogolddemo/regions.txt against what the server does with it.

A row gives a box and a name. The server takes the first tag of
bank/templatestable.dat that begins the name and ends there or at an
underscore, and makes the creatures of that tag in the box.

Eleven rules hold:
  1. Map:    the box lies on the map.
  2. Tag:    each row has a tag, unless QUIET has the start of its name.
  3. Longer: the first tag is the longest one, unless the row is in HIDDEN.
  4. Bank:   the box lies in one resource bank of resregions.txt. The server
             cuts it at the border and gives each part all the creatures.
  5. Once:   a box appears once for each tag.
  6. Room:   a box has a free tile for each of its people.
  7. Words:  the last column, which players read on a rune, is no number.
  8. Zoo:    the boxes ZOO_MOONGLOW cover each cage of the zoo. By that name
             monster.m keeps creatures from roaming and from being tamed.
  9. Music:  taverns, dungeons, jungles, swamps and seas play their own. The sea
             of the Lost Lands is silent, for much of its boxes is land.
 10. Kept:   the number is new, and no side of the box is below 0. The server
             drops any other row. A name of 40 letters runs into its box.
 11. Dead:   a monster has a production. The server waits 17 minutes until it
             makes a dead one again. One that produces nothing is soon back.

usage: ci/check-regions.py [rundir]
"""

import re
import struct
import sys
from collections import namedtuple
from pathlib import Path

# Rows for rules of the land, for places alone, and for further rooms of a shop.
QUIET = set("""BRITANNIA COOK COUNCIL DUNGEONS HOUSING ISLAND JUSTICE KHALDUN
LOSTLANDS MARKET MINER MINTER NO NONE PARLIAMENT TOWN WEAVER ZOO_MOONGLOW""".split())

# Rows of Origin's own, where a shorter tag comes first in Origin's table too.
HIDDEN = {1685, 2625, 3552, 5625, 5744, 6415, 8510}

# Monsters of Origin's own that produce nothing: the ghosts.
IDLE = {530}

MUSIC = {"DUNGN": 26, "JUNGLE": 29, "OCEAN": 32, "SWAMP": 33, "TAVERN": 34}

MAP_WIDTH, MAP_HEIGHT = 6144, 4096  # tiles, in blocks of 8 x 8
LAND_GROUP = 4 + 32 * 26
ITEM_GROUP = 4 + 32 * 37
IMPASSABLE, SURFACE, BRIDGE = 0x40, 0x200, 0x400
NOTHING = {2, 0x1DB} | set(range(0x1AE, 0x1B6))  # land that is a hole
HEAD = 16  # the height of a person


def read_templates(path):
    """Yield the number and the lines of each template."""
    text = path.read_text(encoding="latin-1")
    for number, body in re.findall(r"^<(\d+)>\n(.*?)^<@@@ END @@@>", text, re.M | re.S):
        yield int(number), body


def read_tags(templates):
    """Return for each tag, in the server's order, its templates as {number: (limit, human)}."""
    tags = {}
    for number, body in templates:
        region = re.search(r"^<region\s+([^>]*)>", body, re.M)
        if not region:
            continue
        limit = re.search(r"^<regionlimit\s+([^>]*)>", body, re.M)
        words = re.findall(r"[^\s{}]+", limit[1].upper()) if limit else []
        limits = dict(zip(words[::2], map(int, words[1::2])))
        human = re.search(r"^<type\s+\w+\s+40[01]\b", body, re.M) is not None
        for tag in re.findall(r"[^\s{}]+", region[1].upper())[::2]:
            tags.setdefault(tag, {})[number] = max(limits.get(tag, 1), 1), human
    return tags


Row = namedtuple("Row", "number box name music words")


def read_rows(path):
    """Yield the rows. A box is (x, y, width, height, lowest, highest)."""
    for number, line in enumerate(path.read_text(encoding="latin-1").splitlines()[1:], 2):
        fields = line.split()
        if len(fields) < 14:
            sys.exit(f"check-regions.py: {path}:{number}: a row has 14 fields and a name for players")
        yield Row(int(fields[0]), tuple(map(int, fields[1:7])), fields[8].upper(), int(fields[9]), " ".join(fields[14:]))


def read_banks(path):
    """Return the corners x1, y1, x2, y2 of each resource bank."""
    lines = re.findall(r"^Region Rect:(.*)", path.read_text(), re.M)
    return [tuple(map(int, line.split())) for line in lines]


class World:
    """The map with its statics, and what tiledata.mul says of them."""

    def __init__(self, rundir):
        data = rundir / "uogolddemo"
        self.map = (data / "map0.mul").read_bytes()
        self.index = (data / "staidx0.mul").read_bytes()
        self.statics = (data / "statics0.mul").read_bytes()
        self.tiles = (rundir / "tiledata.mul").read_bytes()

    def land(self, x, y):
        block = x // 8 * (MAP_HEIGHT // 8) + y // 8
        return struct.unpack_from("<Hb", self.map, 196 * block + 4 + 3 * (y % 8 * 8 + x % 8))

    def items(self, x, y):
        block = x // 8 * (MAP_HEIGHT // 8) + y // 8
        start, size, _ = struct.unpack_from("<iiI", self.index, 12 * block)
        if start < 0:
            return
        for tile, dx, dy, z, _ in struct.iter_unpack("<HBBbH", self.statics[start:start + size]):
            if (dx, dy) == (x % 8, y % 8):
                at = 512 * LAND_GROUP + tile // 32 * ITEM_GROUP + 4 + tile % 32 * 37
                flags = struct.unpack_from("<I", self.tiles, at)[0]
                height = self.tiles[at + 16]
                yield flags, z, z + (height // 2 if flags & BRIDGE else height)

    def floors(self, x, y):
        """Return the heights at x, y on which a person can stand."""
        solid, floors = [], []
        tile, _ = self.land(x, y)
        if tile not in NOTHING:
            east, south = min(x + 1, MAP_WIDTH - 1), min(y + 1, MAP_HEIGHT - 1)
            a, b, c, d = (self.land(*at)[1] for at in ((x, y), (east, south), (x, south), (east, y)))
            level = (a + b) // 2 if abs(a - b) <= abs(c - d) else (c + d) // 2
            solid.append((min(a, b, c, d), level))
            flags = struct.unpack_from("<I", self.tiles, tile // 32 * LAND_GROUP + 4 + tile % 32 * 26)[0]
            if not flags & IMPASSABLE:
                floors.append(level)
        for flags, bottom, top in self.items(x, y):
            if flags & (IMPASSABLE | SURFACE):
                solid.append((bottom, top))
                if not flags & IMPASSABLE:
                    floors.append(top)
        return {z for z in floors if all(top <= z or bottom >= z + HEAD for bottom, top in solid)}

    def has_room(self, box, wanted):
        """Report whether box has at least wanted free tiles."""
        x, y, width, height, lowest, highest = box
        free = 0
        for i in range(x, x + width):
            for j in range(y, y + height):
                if free >= wanted:
                    return True
                free += any(lowest <= z < highest for z in self.floors(i, j))
        return free >= wanted


def begins(tag, name):
    """Report whether the server finds tag in front of name."""
    return name == tag or name.startswith(tag + "_")


def clamp(n, low, high):
    return max(low, min(n, high))


def banks_of(box, banks):
    """Return how many banks get a part of box, by the server's reckoning."""
    x, y, width, height = box[:4]
    return sum(clamp(x, x1, x2) != clamp(x + width, x1, x2) and
               clamp(y, y1, y2) != clamp(y + height, y1, y2) for x1, y1, x2, y2 in banks)


def people(templates):
    """Return how many people come to a box. Man and woman, number and number + 1000, share a limit."""
    return sum(limit for number, (limit, human) in templates.items() if human and number - 1000 not in templates)


def tiles(box):
    """Return the set of tiles x, y in box."""
    x, y, width, height = box[:4]
    return {(i, j) for i in range(x, x + width) for j in range(y, y + height)}


def check_zoo(rows):
    """Yield a line for each cage that lies only partly in the zoo."""
    boxes = [(row, tiles(row.box)) for row in rows if row.name.startswith("ZOO_")]
    zoo = set().union(*(box for row, box in boxes if begins("ZOO_MOONGLOW", row.name)))
    if not zoo:
        yield "no row ZOO_MOONGLOW: the animals of the zoo are wild"
    for row, box in boxes:
        if box & zoo and not box <= zoo:
            yield f"row {row.number} {row.name}: the box reaches out of the boxes ZOO_MOONGLOW"


def check_monsters(templates):
    """Yield a line for each monster that a box can have and that produces nothing."""
    for number, body in templates:
        if (number not in IDLE and re.search(r"^<region\s", body, re.M) and re.search(r"^<script\s+monster>", body, re.M) and
                not re.search(r"^<resource\s+production\s", body, re.M)):
            yield f"template {number}: the monster has no production, and is soon back when it dies"


def check(rundir):
    """Yield a line for each broken rule."""
    templates = list(read_templates(rundir / "bank/templatestable.dat"))
    tags = read_tags(templates)
    banks = read_banks(rundir / "uogolddemo/resregions.txt")
    world = World(rundir)
    rows = list(read_rows(rundir / "uogolddemo/regions.txt"))
    yield from check_monsters(templates)
    yield from check_zoo(rows)
    seen, numbers = {}, set()
    for number, box, name, music, words in rows:
        row = f"row {number} {name}"
        kind = name.split("_")[0]
        want = 0 if name.startswith("OCEAN_LOSTLANDS") else MUSIC.get(kind, music)
        if music != want:
            yield f"{row}: music {music}, want {want}"
        if words.isdigit():
            yield f"{row}: the name for players is {words}"
        x, y, width, height, lowest, highest = box
        if number in numbers or min(width, height, highest - lowest) < 0:
            yield f"{row}: the server drops it, for its number or for its box"
        if len(name) >= 40:
            yield f"{row}: the name has {len(name)} letters, and the server has room for 39"
        numbers.add(number)
        if x < 0 or y < 0 or x + width > MAP_WIDTH or y + height > MAP_HEIGHT:
            yield f"{row}: the box leaves the map"
            continue
        fit = [tag for tag in tags if begins(tag, name)]
        if not fit:
            if not any(begins(word, name) for word in QUIET):
                yield f"{row}: no template has a tag that begins this name"
            continue
        tag = fit[0]
        if tag != max(fit, key=len) and number not in HIDDEN:
            yield f"{row}: the tag {tag} hides {max(fit, key=len)}"
        if banks_of(box, banks) != 1:
            yield f"{row}: the box lies in {banks_of(box, banks)} resource banks, want 1"
        if (tag, box) in seen:
            yield f"{row}: row {seen[tag, box]} has the same box and tag"
        seen[tag, box] = number
        wanted = people(tags[tag])
        if not world.has_room(box, wanted):
            yield f"{row}: fewer than {wanted} free tiles for its people"


def main():
    if len(sys.argv) > 2:
        print("usage: check-regions.py [rundir]", file=sys.stderr)
        sys.exit(2)
    rundir = Path(sys.argv[1]) if len(sys.argv) == 2 else Path(__file__).parent.parent
    broken = list(check(rundir))
    for line in broken:
        print(f"check-regions.py: {line}", file=sys.stderr)
    sys.exit(1 if broken else 0)


if __name__ == "__main__":
    main()
