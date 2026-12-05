"""Retro variants 02 and 03. Imported at the end of style_retro."""

import math

from olh_kit import cushion, cylinder, lathe, prism, rounded_rect, sphere, torus, tube
from parts import upholstered_seat, cabinet, leg_set, bed_linen, shade
from families.style_common import rug, framed, plant_in, ceiling_cord, books
from families.style_retro import _crt


def sofa(a):
    # 1960s avocado tuxedo sofa on tapered walnut legs.
    upholstered_seat(a, 2.0, 0.88, 0.74, seat_h=0.44, arm="track", arm_w=0.14, arm_h=0.74, back="cushions", seats=3, backs=3,
                     fabric="avocado", legs="tapered", leg_mat="wood_walnut", leg_h=0.16, back_d=0.18,
                     pillows=(("mustard", -0.6, 0.15), ("burnt_orange", 0.6, -0.15)))


def armchair(a):
    # 1970s vinyl bean bag in burnt orange.
    a.add(sphere(0.45, (0, 0, 0.3), scale=(1.0, 1.0, 0.68), segments=20, rings=12), "burnt_orange")
    a.add(sphere(0.3, (0, 0.18, 0.55), scale=(1.1, 0.7, 0.9), segments=16, rings=10), "burnt_orange")
    a.add(sphere(0.25, (0, -0.1, 0.48), scale=(1.2, 1.0, 0.4), segments=16, rings=10), "burnt_orange")
    for k in range(6):
        ang = 2 * math.pi * k / 6
        a.add(tube([(math.cos(ang) * 0.1, math.sin(ang) * 0.1, 0.6), (math.cos(ang) * 0.42, math.sin(ang) * 0.42, 0.2)], 0.006, 4, caps=False), "rust")


def coffee_table(a):
    # 1970s chrome frame coffee table with a smoked glass top and an ashtray.
    w, d, h = 1.2, 0.65, 0.38
    a.box("smoked_glass", (w, d, 0.012), (0, 0, h - 0.006))
    a.box("smoked_glass", (w - 0.1, d - 0.1, 0.01), (0, 0, 0.08))
    for sx in (-1, 1):
        a.add(tube([(sx * w / 2, -d / 2, 0.0), (sx * w / 2, -d / 2, h - 0.014), (sx * w / 2, d / 2, h - 0.014), (sx * w / 2, d / 2, 0.0)], 0.014, 8), "chrome")
        a.add(cylinder(0.012, d, (sx * w / 2, 0, 0.012), segments=8, axis="Y"), "chrome")
    for sy in (-1, 1):
        a.add(cylinder(0.01, w, (0, sy * d / 2, h - 0.014), segments=8, axis="X"), "chrome")
    a.add(lathe([(0.0, 0.0), (0.07, 0.0), (0.08, 0.03), (0.06, 0.03), (0.0, 0.015)], at=(0.3, 0.1, h), segments=20), "ceramic_glaze")
    books(a, -0.3, 0.0, h, 2, ("retro_yellow", "burnt_orange"), h=0.26, t=0.03)


def side_table(a):
    # 1960s pop stacking drum table in glossy red plastic with a round grip hole.
    a.add(cylinder(0.22, 0.48, (0, 0, 0.24), segments=28, bevel=0.03), "red_vinyl")
    a.add(cylinder(0.05, 0.01, (0, -0.221, 0.42), segments=14, axis="Y"), "charcoal")
    a.add(cylinder(0.22, 0.012, (0, 0, 0.48), segments=28), "laminate_white")
    a.add(lathe([(0.0, 0.0), (0.04, 0.0), (0.05, 0.08), (0.03, 0.16), (0.04, 0.18)], at=(0.06, 0.04, 0.486), segments=14), "retro_yellow")


def tv_unit(a):
    # 1990s black stand: a wide CRT, a games console, a VCR and video tapes.
    w, d, h = 1.2, 0.48, 0.55
    a.box("charcoal", (w, d, 0.03), (0, 0, h - 0.015), bevel=0.004)
    a.box("charcoal", (w, d, 0.03), (0, 0, 0.06), bevel=0.004)
    a.box("charcoal", (w, d, 0.03), (0, 0, 0.3), bevel=0.004)
    for sx in (-1, 1):
        a.box("charcoal", (0.03, d, h), (sx * (w / 2 - 0.015), 0, h / 2), bevel=0.004)
    a.box("charcoal", (w - 0.06, 0.02, h - 0.06), (0, d / 2 - 0.01, h / 2))
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(sphere(0.02, (sx * (w / 2 - 0.05), sy * (d / 2 - 0.05), 0.02), segments=8, rings=5), "rubber")
    _crt(a, 0.0, 0.0, h, s=1.25, body="charcoal")
    a.box("appliance_cream", (0.36, 0.3, 0.08), (-0.25, 0.0, 0.355), bevel=0.01)
    a.box("charcoal", (0.4, 0.3, 0.08), (0.28, 0.0, 0.355), bevel=0.006)
    a.box("screen_on", (0.08, 0.004, 0.015), (0.35, -0.151, 0.36))
    for k in range(5):
        a.box(("charcoal", "red_vinyl", "memphis_teal")[k % 3], (0.03, 0.2, 0.13), (-0.42 + 0.035 * k, 0.0, 0.14))


def bookshelf(a):
    # 1950s ladder bookshelf: black wire uprights with ball feet and walnut shelves.
    w, d, h = 1.0, 0.3, 1.5
    for sx in (-1, 1):
        for sy in (-1, 1):
            a.add(cylinder(0.01, h, (sx * (w / 2 - 0.02), sy * (d / 2 - 0.02), h / 2 + 0.03), segments=8), "charcoal")
            a.add(sphere(0.025, (sx * (w / 2 - 0.02), sy * (d / 2 - 0.02), 0.025), segments=8, rings=5), "brass")
            a.add(sphere(0.02, (sx * (w / 2 - 0.02), sy * (d / 2 - 0.02), h + 0.04), segments=8, rings=5), "brass")
        for k in range(6):
            z0 = 0.1 + k * 0.22
            a.add(tube([(sx * (w / 2 - 0.02), -d / 2 + 0.02, z0), (sx * (w / 2 - 0.02), d / 2 - 0.02, z0 + 0.22)], 0.004, 4), "charcoal")
    mats = ("burnt_orange", "retro_yellow", "memphis_teal", "red_vinyl", "cream")
    for i, z in enumerate((0.1, 0.48, 0.86, 1.24)):
        a.box("wood_walnut", (w - 0.02, d - 0.02, 0.025), (0, 0, z))
        if i < 3:
            books(a, -0.4 + 0.1 * i, 0.0, z + 0.0125, 9 - 2 * i, mats[i:] + mats[:i], h=0.26, t=0.03)
    a.add(sphere(0.08, (0.3, 0.0, 1.33), scale=(1, 1, 0.8), segments=14, rings=8), "ceramic_glaze")
    a.add(lathe([(0.04, 0.0), (0.07, 0.1), (0.03, 0.22), (0.045, 0.25)], at=(0.32, 0.0, 0.8725), segments=14), "retro_yellow")


def floor_lamp(a):
    # 1970s arc lamp: marble block base, chrome arc and a big chrome dome shade.
    a.box("marble", (0.3, 0.22, 0.2), (0, 0.5, 0.1), bevel=0.01)
    arc = [(0, 0.5, 0.2)] + [(0, 0.5 - 0.6 * math.sin(math.pi / 2 * k / 12) ** 1.2, 0.2 + 1.7 * math.sin(math.pi * k / 18)) for k in range(1, 13)]
    a.add(tube(arc, 0.013, 8), "chrome")
    end = arc[-1]
    a.add(lathe([(0.24, 0.0), (0.2, 0.08), (0.1, 0.16), (0.02, 0.18)], at=(end[0], end[1] - 0.1, end[2] - 0.34), segments=24, cap_bottom=False), "chrome")
    a.add(cylinder(0.22, 0.004, (end[0], end[1] - 0.1, end[2] - 0.33), segments=20), "lamp_glow")
    a.add(tube([end, (end[0], end[1] - 0.1, end[2] - 0.16)], 0.01, 6), "chrome")


def table_lamp(a):
    # 1960s mushroom lamp in glossy orange plastic.
    a.add(lathe([(0.0, 0.0), (0.12, 0.0), (0.12, 0.02), (0.05, 0.05), (0.04, 0.22), (0.0, 0.22)], segments=24), "burnt_orange")
    a.add(lathe([(0.0, 0.0), (0.18, 0.0), (0.17, 0.05), (0.12, 0.11), (0.0, 0.14)], at=(0, 0, 0.22), segments=28), "burnt_orange")
    a.add(cylinder(0.17, 0.004, (0, 0, 0.218), segments=24), "lamp_glow")


def rug_(a):
    # 1980s memphis rug: white field with squiggles, dots and triangles.
    rug(a, 2.2, 1.5, "laminate_white", border="charcoal")
    for row, mat in ((-0.35, "memphis_pink"), (0.35, "memphis_teal")):
        pts = [(-0.8 + 1.6 * k / 24, row + 0.07 * math.sin(k * 1.3), 0.015) for k in range(25)]
        a.add(tube(pts, 0.02, 4), mat)
    for x, y, mat in ((-0.6, 0.05, "retro_yellow"), (0.1, -0.05, "memphis_pink"), (0.6, 0.1, "memphis_teal")):
        a.add(cylinder(0.12, 0.002, (x, y, 0.0135), segments=18), mat)
    for x, y in ((-0.25, 0.1), (0.35, -0.15)):
        a.add(prism([(-0.12, -0.1), (0.12, -0.1), (0.0, 0.12)], 0.002, at=(x, y, 0.0135), axis="Z"), "charcoal")
    for k in range(18):
        a.add(cylinder(0.015, 0.002, (-0.85 + 0.1 * k, 0.55 if k % 2 else -0.55, 0.0135), segments=8), "charcoal")


def wall_art(a):
    # 1960s starburst wall clock in brass with a walnut face.
    z = 0.4
    a.add(cylinder(0.12, 0.03, (0, 0, z), segments=28, axis="Y"), "wood_walnut")
    a.add(cylinder(0.08, 0.004, (0, -0.017, z), segments=24, axis="Y"), "cream")
    for k in range(16):
        ang = 2 * math.pi * k / 16
        L = 0.36 if k % 2 == 0 else 0.26
        a.add(tube([(math.cos(ang) * 0.12, 0.0, z + math.sin(ang) * 0.12), (math.cos(ang) * L, 0.0, z + math.sin(ang) * L)], 0.005, 4), "brass")
        a.add(sphere(0.022 if k % 2 == 0 else 0.014, (math.cos(ang) * L, 0.0, z + math.sin(ang) * L), segments=8, rings=5), ("brass", "wood_walnut")[k % 2])
    a.add(tube([(0, -0.022, z), (0.0, -0.022, z + 0.06)], 0.003, 4), "charcoal")
    a.add(tube([(0, -0.024, z), (0.045, -0.024, z - 0.01)], 0.003, 4), "charcoal")


def plant(a):
    # 1960s white fibreglass planter on tapered legs with a fiddle-leaf fig.
    leg_set(a, "wood_walnut", 0.3, 0.3, 0.2, style="tapered", inset=0.02, thick=0.03, splay=0.03)
    import bmesh
    from mathutils import Vector
    start = len(a.parts)
    plant_in(a, "fiddle", "laminate_white", seed=17, scale=0.8, pot_shape="cylinder", pot_r=0.17, pot_h=0.34)
    for bm, _ in a.parts[start:]:
        bmesh.ops.translate(bm, vec=Vector((0, 0, 0.2)), verts=bm.verts)


def dining_table(a):
    # 1960s round white pedestal table with a flared cast foot.
    a.add(cylinder(0.6, 0.035, (0, 0, 0.74), segments=40, bevel=0.01), "laminate_white")
    a.add(lathe([(0.32, 0.0), (0.3, 0.02), (0.15, 0.05), (0.06, 0.12), (0.045, 0.3), (0.05, 0.6), (0.12, 0.72), (0.0, 0.72)], segments=32), "laminate_white")
    a.add(lathe([(0.04, 0.0), (0.07, 0.06), (0.05, 0.14), (0.06, 0.16)], at=(0, 0, 0.7575), segments=14), "burnt_orange")
    for k in range(3):
        a.add(sphere(0.035, (math.cos(k * 2.1) * 0.03, math.sin(k * 2.1) * 0.03, 0.95), segments=8, rings=5), ("flower_yellow", "flower_orange")[k % 2])


def dining_chair(a):
    # 1960s moulded shell chair in white on tapered walnut legs with a red seat pad.
    leg_set(a, "wood_walnut", 0.44, 0.42, 0.42, style="tapered", inset=0.04, thick=0.03, splay=0.04)
    for sx in (-1, 1):
        a.add(tube([(sx * 0.15, -0.14, 0.2), (sx * 0.15, 0.14, 0.2)], 0.006, 4), "chrome")
    shell = [(-0.22, 0.0), (0.22, 0.0), (0.24, 0.3), (0.2, 0.42), (0.0, 0.45), (-0.2, 0.42), (-0.24, 0.3)]
    a.add(prism(shell, 0.02, at=(0, 0.2, 0.44), axis="Y", rot=(-0.15, 0, 0)), "laminate_white")
    a.add(cushion((0.46, 0.44, 0.04), (0, -0.01, 0.44), round_=0.06, crown=0.2), "laminate_white")
    a.add(cushion((0.38, 0.36, 0.03), (0, -0.02, 0.465), round_=0.04, crown=0.3), "red_vinyl")


def sideboard(a):
    # 1970s walnut credenza with burnt orange sliding doors, round pulls and a record player.
    w, d, h = 1.7, 0.46, 0.72
    cabinet(a, w, d, h, body="wood_walnut", front="burnt_orange", top="wood_walnut", columns=(("door",), ("door",), ("drawer", "drawer", "drawer"), ("door",)),
            leg_h=0.16, legs="tapered", leg_mat="wood_walnut", handle="cutout", top_t=0.03)
    a.box("wood_walnut", (0.44, 0.34, 0.1), (-0.45, 0.0, h + 0.05), bevel=0.008)
    a.add(cylinder(0.15, 0.006, (-0.5, 0.0, h + 0.103), segments=28), "charcoal")
    a.add(cylinder(0.04, 0.008, (-0.5, 0.0, h + 0.107), segments=14), "red_vinyl")
    a.add(tube([(-0.29, 0.12, h + 0.11), (-0.3, -0.04, h + 0.11), (-0.4, -0.08, h + 0.11)], 0.004, 4), "chrome")
    a.add(sphere(0.09, (0.5, 0.0, h + 0.09), scale=(1, 1, 1.1), segments=14, rings=8), "ceramic_glaze")


def pendant_lamp(a):
    # 1960s space-age globe pendant: opal globe split by a chrome band.
    ceiling_cord(a, 1.0, 0.62, canopy="chrome", cord="charcoal")
    a.add(sphere(0.22, (0, 0, 0.4), segments=24, rings=14), "lampshade")
    a.add(torus(0.222, 0.012, at=(0, 0, 0.4), segments=28, minor_segments=5), "chrome")
    a.add(cylinder(0.05, 0.05, (0, 0, 0.62), segments=14), "chrome")


def bed_double(a):
    # 1980s memphis bed: black frame with a colour-block headboard.
    w, l = 1.6, 2.1
    a.box("charcoal", (w + 0.04, l, 0.28), (0, 0, 0.18), bevel=0.01)
    a.box("charcoal", (w - 0.2, l - 0.3, 0.06), (0, 0, 0.03))
    bed_linen(a, w - 0.04, l - 0.1, 0.56, duvet="laminate_white", sheet="laminate_white", pillows=("memphis_pink", "memphis_teal"),
              throw="retro_yellow", extra_pillows=())
    a.box("charcoal", (w + 0.04, 0.06, 1.0), (0, l / 2 + 0.03, 0.5), bevel=0.01)
    a.box("memphis_teal", (0.6, 0.03, 0.4), (-0.42, l / 2 - 0.005, 0.95))
    a.add(cylinder(0.2, 0.03, (0.05, l / 2 - 0.008, 0.95), segments=24, axis="Y"), "memphis_pink")
    a.add(prism([(-0.2, 0.0), (0.2, 0.0), (0.0, 0.32)], 0.03, at=(0.5, l / 2 - 0.006, 0.78), axis="Y"), "retro_yellow")
    a.add(tube([(-0.75 + 1.5 * k / 20, l / 2 - 0.02, 1.08 + 0.04 * math.sin(k * 1.4)) for k in range(21)], 0.012, 4), "charcoal")


def nightstand(a):
    # 1970s walnut cube bedside with an orange drawer and a smoked glass dome lamp.
    w, d, h = 0.46, 0.4, 0.5
    a.box("wood_walnut", (w, d, h - 0.04), (0, 0, 0.04 + (h - 0.04) / 2), bevel=0.02)
    a.box("charcoal", (w - 0.08, d - 0.08, 0.04), (0, 0, 0.02))
    a.box("burnt_orange", (w - 0.06, 0.02, 0.16), (0, -d / 2 - 0.004, h - 0.12), bevel=0.01)
    a.add(cylinder(0.03, 0.01, (0, -d / 2 - 0.018, h - 0.12), segments=14, axis="Y"), "wood_walnut")
    a.box("wood_walnut", (w - 0.06, d - 0.04, 0.012), (0, 0, 0.18))
    a.add(cylinder(0.06, 0.02, (0.08, 0.04, h + 0.01), segments=16), "chrome")
    a.add(lathe([(0.14, 0.0), (0.13, 0.05), (0.09, 0.11), (0.0, 0.13)], at=(0.08, 0.04, h + 0.2), segments=24, cap_bottom=False), "smoked_glass")
    a.add(cylinder(0.008, 0.2, (0.08, 0.04, h + 0.11), segments=8), "chrome")
    a.add(sphere(0.04, (0.08, 0.04, h + 0.22), segments=10, rings=6), "lamp_glow")


def wardrobe(a):
    # 1970s walnut wardrobe with burnt orange lacquer panels and round cut-out pulls.
    w, d, h = 1.3, 0.6, 1.95
    cabinet(a, w, d, h, body="wood_walnut", front="wood_walnut", columns=(("door",), ("door",)), leg_h=0.1, legs="plinth",
            leg_mat="charcoal", handle="none", top_t=0.03)
    for sx in (-1, 1):
        for k, zc in enumerate((0.55, 1.35)):
            a.box("burnt_orange", (w / 2 - 0.12, 0.006, 0.6), (sx * w / 4, -d / 2 - 0.02, zc))
        a.add(cylinder(0.035, 0.008, (sx * 0.06, -d / 2 - 0.024, 0.95), segments=16, axis="Y"), "charcoal")


def dresser(a):
    # 1980s black lacquer chest with chrome strip pulls, a round mirror and a pink lamp.
    w, d, h = 1.1, 0.46, 0.8
    cabinet(a, w, d, h, body="charcoal", front="charcoal", columns=(("drawer", "drawer", "drawer"), ("drawer", "drawer", "drawer")),
            leg_h=0.06, legs="plinth", leg_mat="chrome", handle="bar", handle_mat="chrome", top_t=0.03)
    a.add(cylinder(0.32, 0.02, (0, 0.18, h + 0.36), segments=36, axis="Y"), "chrome")
    a.add(cylinder(0.3, 0.006, (0, 0.165, h + 0.36), segments=36, axis="Y"), "mirror")
    a.add(cylinder(0.06, 0.03, (0, 0.18, h + 0.02), segments=12), "chrome")
    a.add(prism([(-0.09, 0.0), (0.09, 0.0), (0.0, 0.2)], 0.12, at=(0.38, -0.08, h), axis="Y"), "memphis_pink")
    a.add(sphere(0.05, (0.38, -0.08, h + 0.25), segments=10, rings=6), "lamp_glow")


def desk(a):
    # 1970s walnut desk with a typewriter, a rotary phone and a mustard drawer pedestal.
    w, d, h = 1.3, 0.62, 0.75
    a.box("wood_walnut", (w, d, 0.035), (0, 0, h - 0.0175), bevel=0.006)
    a.box("mustard", (0.42, d - 0.04, h - 0.035), (w / 2 - 0.23, 0, (h - 0.035) / 2), bevel=0.01)
    for k in range(3):
        a.add(cylinder(0.03, 0.01, (w / 2 - 0.23, -d / 2 + 0.014, 0.14 + k * 0.22), segments=14, axis="Y"), "wood_walnut")
    leg_set(a, "wood_walnut", 0.12, d - 0.06, h - 0.035, style="tapered", inset=0.02, thick=0.04)
    for bm, _ in a.parts[-4:]:
        import bmesh
        from mathutils import Vector
        bmesh.ops.translate(bm, vec=Vector((-(w / 2 - 0.08), 0, 0)), verts=bm.verts)
    a.box("burnt_orange", (0.42, 0.34, 0.08), (-0.1, 0.0, h + 0.04), bevel=0.02)
    a.add(prism([(-0.17, 0.0), (0.17, 0.0), (0.17, 0.06), (-0.17, 0.02)], 0.15, at=(-0.1, -0.1, h + 0.08), axis="X", rot=(0, 0, 0)), "charcoal")
    a.add(cylinder(0.03, 0.4, (-0.1, 0.1, h + 0.14), segments=12, axis="X"), "charcoal")
    a.box("cream", (0.25, 0.003, 0.2), (-0.1, 0.12, h + 0.24), rot=(-0.2, 0, 0))
    a.box("red_vinyl", (0.2, 0.18, 0.08), (0.3, 0.12, h + 0.04), bevel=0.03)
    a.add(cylinder(0.07, 0.01, (0.3, 0.1, h + 0.085), segments=18, rot=(-0.3, 0, 0)), "laminate_white")
    a.add(tube([(0.2, 0.2, h + 0.11), (0.3, 0.22, h + 0.14), (0.4, 0.2, h + 0.11)], 0.02, 8), "red_vinyl")


def desk_chair(a):
    # 1970s swivel chair: brown leather shell on a chrome four-star base.
    for k in range(4):
        ang = 2 * math.pi * k / 4 + math.pi / 4
        a.add(tube([(0, 0, 0.12), (math.cos(ang) * 0.3, math.sin(ang) * 0.3, 0.05)], 0.018, 6), "chrome")
        a.add(sphere(0.03, (math.cos(ang) * 0.3, math.sin(ang) * 0.3, 0.03), segments=8, rings=5), "rubber")
    a.add(cylinder(0.025, 0.28, (0, 0, 0.26), segments=10), "chrome")
    a.add(cylinder(0.24, 0.06, (0, 0, 0.42), segments=24, bevel=0.02), "chrome")
    a.add(cushion((0.52, 0.5, 0.12), (0, -0.02, 0.5), round_=0.05, crown=0.3), "leather_tan")
    for k in range(4):
        a.add(cushion((0.5, 0.1, 0.14), (0, 0.22, 0.6 + 0.14 * k), round_=0.05, crown=0.2, rot=(-0.12, 0, 0)), "leather_tan")
    for sx in (-1, 1):
        a.add(cushion((0.08, 0.4, 0.2), (sx * 0.28, 0.02, 0.62), round_=0.035, crown=0.2), "leather_tan")


MORE = {
    "sofa": [(sofa, "60s tuxedo sofa", "Avocado tuxedo sofa on tapered walnut legs."),
             (("v1", {"burnt_orange": "mustard", "mustard": "burnt_orange", "rust": "wood_dark"}), "70s modular sofa, mustard", "The modular sofa in mustard corduroy.")],
    "armchair": [(armchair, "70s bean bag", "Burnt orange vinyl bean bag."),
                 (("v1", {"red_vinyl": "burnt_orange"}), "60s pod chair, orange", "The pod chair with an orange lining.")],
    "coffee_table": [(coffee_table, "70s smoked glass table", "Chrome frame table with smoked glass shelves."),
                     (("v1", {"memphis_pink": "memphis_teal", "memphis_teal": "memphis_pink"}), "80s memphis table, swapped", "The memphis table with a teal drum and pink cube.")],
    "side_table": [(side_table, "60s pop drum table", "Glossy red plastic drum table with a grip hole."),
                   (("v1", {"memphis_teal": "memphis_pink"}), "50s kidney table, pink", "The kidney table in pink.")],
    "tv_unit": [(tv_unit, "90s TV stand", "Black stand with a wide CRT, a console, a VCR and tapes."),
                (("v1", {"burnt_orange": "avocado"}), "70s TV cabinet, avocado", "The TV cabinet with avocado doors.")],
    "bookshelf": [(bookshelf, "50s ladder shelf", "Black wire ladder shelf with walnut shelves and brass balls."),
                  (("v1", {"burnt_orange": "memphis_teal"}), "Cube shelves, teal", "The cube shelves with teal cubes.")],
    "floor_lamp": [(floor_lamp, "70s arc lamp", "Chrome arc lamp on a marble block."),
                   (("v1", {"red_vinyl": "burnt_orange", "memphis_teal": "avocado"}), "Atomic tripod lamp, 70s", "The tripod lamp in orange, yellow and avocado.")],
    "table_lamp": [(table_lamp, "60s mushroom lamp", "Glossy orange mushroom lamp."),
                   (("v2", {"burnt_orange": "retro_yellow"}), "60s mushroom lamp, yellow", "The mushroom lamp in yellow.")],
    "rug": [(rug_, "80s memphis rug", "White rug with squiggles, dots and triangles."),
            (("v1", {"wood_dark": "avocado"}), "70s ring rug, avocado", "The ring shag rug on avocado.")],
    "wall_art": [(wall_art, "60s starburst clock", "Brass starburst wall clock with a walnut face."),
                 (("v1", {"memphis_pink": "memphis_teal", "memphis_teal": "memphis_pink"}), "Memphis print, swapped", "The memphis print with colours swapped.")],
    "plant": [(plant, "60s planter on legs", "Fiddle-leaf fig in a white planter on walnut legs."),
              (("v1", {"burnt_orange": "avocado"}), "Snake plant, avocado pot", "The snake plant in an avocado pot.")],
    "dining_table": [(dining_table, "60s pedestal table", "Round white table on a flared pedestal."),
                     (("v1", {"red_vinyl": "memphis_teal"}), "50s diner table, turquoise", "The diner table in turquoise.")],
    "dining_chair": [(dining_chair, "60s shell chair", "White moulded shell chair on walnut legs."),
                     (("v1", {"red_vinyl": "memphis_teal"}), "50s diner chair, turquoise", "The diner chair in turquoise vinyl.")],
    "sideboard": [(sideboard, "70s credenza", "Walnut credenza with orange doors and a record player."),
                  (("v1", {"memphis_pink": "red_vinyl", "memphis_teal": "charcoal"}), "Memphis sideboard, red", "The memphis sideboard in red, black and yellow.")],
    "pendant_lamp": [(pendant_lamp, "60s globe pendant", "Opal globe with a chrome band."),
                     (("v1", {"burnt_orange": "avocado"}), "70s dome pendant, avocado", "The dome pendant in avocado.")],
    "bed_double": [(bed_double, "80s memphis bed", "Black bed with a colour-block headboard."),
                   (("v1", {"burnt_orange": "avocado", "mustard": "cream"}), "70s platform bed, avocado", "The platform bed with avocado padding.")],
    "nightstand": [(nightstand, "70s cube bedside", "Walnut cube with an orange drawer and a glass dome lamp."),
                   (("v1", {"red_vinyl": "memphis_teal"}), "60s pop bedside, teal", "The pop bedside with teal drawers.")],
    "wardrobe": [(wardrobe, "70s panel wardrobe", "Walnut wardrobe with orange panels and round pulls."),
                 (("v1", {"ceramic_glaze": "memphis_teal", "memphis_pink": "retro_yellow"}), "90s wardrobe, teal", "The laminate wardrobe with teal and yellow doors.")],
    "dresser": [(dresser, "80s lacquer chest", "Black lacquer chest with chrome pulls and a round mirror."),
                (("v1", {"ceramic_glaze": "memphis_pink"}), "50s chest, pink", "The pastel chest with pink drawers.")],
    "desk": [(desk, "70s typewriter desk", "Walnut desk with a typewriter and a red telephone."),
             (("v1", {"memphis_teal": "memphis_pink", "memphis_pink": "memphis_teal"}), "90s computer desk, swapped", "The computer desk with colours swapped.")],
    "desk_chair": [(desk_chair, "70s swivel chair", "Tan leather swivel chair on a chrome base."),
                   (("v1", {"memphis_teal": "red_vinyl"}), "80s office chair, red", "The office chair in red.")],
}
