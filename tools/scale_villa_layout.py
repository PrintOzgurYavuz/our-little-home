"""Scale the villa plan by S (walls, rooms, furniture positions, galleries,
site) while keeping door widths, furniture sizes and wall gaps of pieces
standing against walls. Run once; writes both layout copies."""
import json, sys

S = float(sys.argv[1]) if len(sys.argv) > 1 else 1.25
PATHS = ["content/architecture/villa_layout.json", "villa_layout.json"]
d = json.load(open(PATHS[0], encoding="utf-8"))
old = json.loads(json.dumps(d))

def r(v):
    return round(v, 4)

# Wall lines per floor in the OLD plan: (axis, coordinate, span_min, span_max, half_thickness)
def wall_lines(floor_key):
    lines = []
    for w in old["walls"][floor_key]:
        (x0, y0), (x1, y1) = w["from"], w["to"]
        half = float(w.get("thickness", 0.15)) / 2.0
        if abs(x0 - x1) < 1e-6:
            lines.append(("x", x0, min(y0, y1), max(y0, y1), half))
        else:
            lines.append(("y", y0, min(x0, x1), max(x0, x1), half))
    return lines

# Walls and openings.
for fk, walls in d["walls"].items():
    for w in walls:
        (x0, y0), (x1, y1) = w["from"], w["to"]
        w["from"] = [r(x0 * S), r(y0 * S)]
        w["to"] = [r(x1 * S), r(y1 * S)]
        for o in w.get("openings", []):
            c = (o["start"] + o["end"]) / 2.0
            half = (o["end"] - o["start"]) / 2.0
            o["start"], o["end"] = r(c * S - half), r(c * S + half)

for fk, rooms in d["rooms"].items():
    for room in rooms:
        for k in ("x0", "y0", "x1", "y1"):
            room[k] = r(room[k] * S)

# Furniture: keep size; if an edge stood within 0.35 m of a wall face, keep that gap.
for item in d["furniture"]:
    fk = str(int(item["floor"]))
    lines = wall_lines(fk) if fk in old["walls"] else []
    for axis, lo, hi, other_lo, other_hi in (("x", "x0", "x1", "y0", "y1"), ("y", "y0", "y1", "x0", "x1")):
        a0, a1 = item[lo], item[hi]
        size = a1 - a0
        center = (a0 + a1) / 2.0 * S
        best = None
        for (wa, coord, smin, smax, half) in lines:
            if wa != axis or item[other_hi] < smin - 0.05 or item[other_lo] > smax + 0.05:
                continue
            for edge, sign in ((a0, -1), (a1, 1)):
                face = coord - half if sign == 1 else coord + half
                gap = (face - edge) if sign == 1 else (edge - face)
                if -0.3 <= gap <= 0.35 and (best is None or abs(gap) < abs(best[0])):
                    best = (gap, sign, coord * S, half)
        if best is not None:
            gap, sign, new_coord, half = best
            gap = max(gap, 0.03)  # never inside the wall
            if sign == 1:
                new_a1 = new_coord - half - gap
                item[lo], item[hi] = r(new_a1 - size), r(new_a1)
            else:
                new_a0 = new_coord + half + gap
                item[lo], item[hi] = r(new_a0), r(new_a0 + size)
        else:
            item[lo], item[hi] = r(center - size / 2.0), r(center + size / 2.0)

for g in d["gallery_walls"]:
    for k in ("fixed", "from", "to"):
        g[k] = r(g[k] * S)

# Site: plot coordinates; the house sits at house_origin_on_plot.
site = d["site"]
ox, oy = site["house_origin_on_plot"]
hw = max(max(w["from"][0], w["to"][0]) for w in old["walls"]["0"])
hd = max(max(w["from"][1], w["to"][1]) for w in old["walls"]["0"])
def map_pt(x, y):
    nx = ox + (x - ox) * S if x > ox else x
    ny = oy + (y - oy) * S if y > oy else y
    return nx, ny
def shift_rect(rect):
    x0, y0, x1, y1 = rect
    cx, cy = map_pt((x0 + x1) / 2, (y0 + y1) / 2)
    return [r(cx - (x1 - x0) / 2), r(cy - (y1 - y0) / 2), r(cx + (x1 - x0) / 2), r(cy + (y1 - y0) / 2)]
px, py = old["site"]["plot"]
site["plot"] = [r(map_pt(px, py)[0] + 0.5), r(map_pt(px, py)[1] + 0.5)]
x0, y0, x1, y1 = old["site"]["terrace"]
site["terrace"] = [x0, y0, r(ox + hw * S), y1]
for k in ("pool_deck", "pool", "picnic_pergola", "picnic_table"):
    site[k] = shift_rect(old["site"][k])
# Keep pool deck and pool aligned as one block (shift both by the deck's shift).
dx = site["pool_deck"][0] - old["site"]["pool_deck"][0]
site["pool"] = [r(old["site"]["pool"][0] + dx), old["site"]["pool"][1], r(old["site"]["pool"][2] + dx), old["site"]["pool"][3]]
site["pool_deck"][1], site["pool_deck"][3] = old["site"]["pool_deck"][1], old["site"]["pool_deck"][3]
site["trees"] = [[r(v) for v in map_pt(*t)] for t in old["site"]["trees"]]
site["path"] = [[r(v) for v in map_pt(*p)] for p in old["site"]["path"]]
# Driveway centred on the front door (wall along y = house depth with a 'door').
front = [w for w in d["walls"]["0"] if abs(w["from"][1] - hd * S) < 1e-3 and abs(w["to"][1] - hd * S) < 1e-3][0]
door = [o for o in front["openings"] if o["kind"] == "door"][0]
door_center = ox + min(front["from"][0], front["to"][0]) + (door["start"] + door["end"]) / 2.0
dw = old["site"]["driveway"][2] - old["site"]["driveway"][0]
site["driveway"] = [r(door_center - dw / 2), r(oy + hd * S), r(door_center + dw / 2), site["plot"][1]]

d["notes"] = [n for n in d["notes"] if not n.startswith("Stair:")] + [
    "Plan scaled x%.2f from the original 14 x 10 m layout (tools/scale_villa_layout.py); stair, void and lobby follow the 'stair'/'void' rooms." % S
]
text = json.dumps(d, indent=1, ensure_ascii=False) + "\n"
for p in PATHS:
    open(p, "w", encoding="utf-8", newline="\n").write(text)
print("plot", site["plot"], "driveway", site["driveway"], "door centre", door_center)
