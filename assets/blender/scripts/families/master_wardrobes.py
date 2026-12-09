"""Wide wardrobes for the parents' bedroom (2.5 m long wall).

Every door is its own slab in front of the carcass, so the library can keep
the leaves apart (olh_kit.Asset.door_leaves) and the game swings them open.
"""

from olh_kit import box, cylinder, sphere, tube

W, D, H = 2.5, 0.55, 2.2


def _shell(a, body, w=W, d=D, h=H, plinth="wood_dark", crown=True, crown_mat=None, plinth_h=0.08):
    a.box(plinth, (w - 0.04, d - 0.05, plinth_h), (0, 0.01, plinth_h / 2))
    a.box(body, (w, d, h - plinth_h - (0.05 if crown else 0.0)), (0, 0, plinth_h + (h - plinth_h - (0.05 if crown else 0.0)) / 2), bevel=0.004)
    if crown:
        a.box(crown_mat or body, (w + 0.04, d + 0.03, 0.05), (0, -0.015, h - 0.025), bevel=0.008)


def _doors(a, n, mat, w=W, d=D, h=H, bottom=0.1, top_gap=0.07, handle="bar", handle_mat="brass",
           mirror=(), frame=None, inset=None, knob=False):
    """n tall doors side by side; handles meet in pairs like real wardrobes."""
    door_w = (w - 0.02) / n
    door_h = h - bottom - top_gap
    zc = bottom + door_h / 2
    y = -d / 2 - 0.011
    for i in range(n):
        x = -w / 2 + 0.01 + (i + 0.5) * door_w
        single = n % 2 == 1 and i == n // 2
        pair = i if i < n // 2 or n % 2 == 0 else i - n // 2 - 1
        side = 1 if (single or pair % 2 == 0) else -1
        a.box(mat, (door_w - 0.008, 0.022, door_h), (x, y, zc), bevel=0.003)
        if i in mirror:
            a.box("mirror", (door_w - 0.12, 0.006, door_h - 0.3), (x, y - 0.013, zc + 0.04), bevel=0.002)
            a.box(handle_mat if frame is None else frame, (door_w - 0.1, 0.004, door_h - 0.28), (x, y - 0.0105, zc + 0.04))
        elif frame is not None:
            # Shaker frame: rails and stiles proud of the door.
            fw = 0.07
            for zz in (zc - door_h / 2 + fw / 2 + 0.02, zc + door_h / 2 - fw / 2 - 0.02, zc + 0.05):
                a.box(frame, (door_w - 0.05, 0.01, fw), (x, y - 0.015, zz))
            for sx in (-1, 1):
                a.box(frame, (fw, 0.01, door_h - 0.04), (x + sx * (door_w / 2 - fw / 2 - 0.025), y - 0.015, zc))
        if inset is not None:
            a.box(inset, (door_w - 0.16, 0.006, door_h * 0.42), (x, y - 0.013, zc + door_h * 0.22))
            a.box(inset, (door_w - 0.16, 0.006, door_h * 0.36), (x, y - 0.013, zc - door_h * 0.25))
        hx = x + side * (door_w / 2 - 0.05)
        if handle == "bar":
            a.add(tube([(hx, y - 0.011, 1.0), (hx, y - 0.04, 1.0), (hx, y - 0.04, 1.32), (hx, y - 0.011, 1.32)], 0.007, 6), handle_mat)
        elif handle == "knob" or knob:
            a.add(sphere(0.017, (hx, y - 0.025, 1.12), scale=(1, 0.8, 1), segments=10, rings=6), handle_mat)
            a.add(cylinder(0.006, 0.016, (hx, y - 0.016, 1.12), segments=8, axis="Y"), handle_mat)
        elif handle == "groove":
            a.box(handle_mat, (0.02, 0.008, 0.5), (hx, y - 0.012, 1.15))


def white_mirror(a):
    _shell(a, "white_paint")
    _doors(a, 4, "white_paint", mirror=(1, 2), handle="bar", handle_mat="brass")


def oak_shaker(a):
    _shell(a, "oak", plinth="wood_dark")
    _doors(a, 4, "oak", frame="oak", handle="bar", handle_mat="metal_black")


def walnut_five(a):
    _shell(a, "wood_walnut", plinth="metal_black", crown_mat="wood_walnut")
    _doors(a, 5, "wood_walnut", mirror=(2,), handle="bar", handle_mat="brass")


def grey_handleless(a):
    _shell(a, "warm_grey", plinth="charcoal", crown=False)
    _doors(a, 4, "warm_grey", top_gap=0.02, handle="groove", handle_mat="charcoal")


def sage_classic(a):
    _shell(a, "deco_green", crown_mat="chalk_white")
    _doors(a, 4, "deco_green", inset="chalk_white", handle="knob", handle_mat="brass")


def black_glass(a):
    _shell(a, "wood_black", plinth="wood_black")
    _doors(a, 4, "wood_black", mirror=(), frame="metal_black", handle="bar", handle_mat="gold")
    # Smoked glass panes inside the frames.
    door_w = (W - 0.02) / 4
    for i in range(4):
        x = -W / 2 + 0.01 + (i + 0.5) * door_w
        a.box("smoked_glass", (door_w - 0.17, 0.004, 0.78), (x, -D / 2 - 0.024, 1.6))
        a.box("smoked_glass", (door_w - 0.17, 0.004, 0.72), (x, -D / 2 - 0.024, 0.62))


FAMILIES = [
    {"family": "wardrobe_wide", "type": "wardrobe_wide", "group": "bedroom", "category": "furniture", "room": "master",
     "replaces": "wardrobe_master", "priority": 2,
     "target": (W, 0.6, H), "tolerance": 0.1, "tri_budget": 6000, "collision": "box",
     "variants": [
         {"id": "wardrobe_wide_01", "name": "White mirror wardrobe", "build": white_mirror,
          "desc": "Four white doors, the middle two mirrored, brass bar pulls."},
         {"id": "wardrobe_wide_02", "name": "Oak shaker wardrobe", "build": oak_shaker,
          "desc": "Four oak shaker doors with black bar pulls on a dark plinth."},
         {"id": "wardrobe_wide_03", "name": "Walnut five-door wardrobe", "build": walnut_five,
          "desc": "Five walnut doors, a mirror in the middle, brass pulls on a black plinth."},
         {"id": "wardrobe_wide_04", "name": "Grey handleless wardrobe", "build": grey_handleless,
          "desc": "Four matte grey doors with dark finger grooves, no cornice."},
         {"id": "wardrobe_wide_05", "name": "Sage panelled wardrobe", "build": sage_classic,
          "desc": "Four sage doors with chalk panels, brass knobs and a white cornice."},
         {"id": "wardrobe_wide_06", "name": "Black glass wardrobe", "build": black_glass,
          "desc": "Four black framed doors with smoked glass panes and gold pulls."},
     ]},
]
