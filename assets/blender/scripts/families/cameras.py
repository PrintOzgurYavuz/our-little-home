"""Photo cameras: the object players use to pick photos (PhotoCamera).

Lens toward the front (-Y Blender / +Z Godot), origin bottom centre.
Built at the in-game placeholder's size (0.32 wide) - about 2.3x a real
camera - so they read well on a desk from standing height.
"""

import math

from olh_kit import cushion, cylinder, lathe, prism, rounded_rect, sphere, torus, box


def _lens(a, at, rings, glass_r, body_mat="charcoal", ring_mat=None, glass="lens_glass", segments=24):
    """Lens barrel from the body face (y = at.y) toward -Y. rings: profile."""
    a.add(lathe(rings, at=at, segments=segments, axis="-Y"), body_mat)
    length = rings[-1][1]
    x, y, z = at
    a.add(lathe([(glass_r, 0.0), (glass_r * 0.7, 0.006), (0.0, 0.009)], at=(x, y - length + 0.002, z),
                segments=segments, axis="-Y", cap_bottom=True), glass)
    if ring_mat:
        a.add(torus(rings[-1][0] * 0.98, 0.003, at=(x, y - length + 0.001, z), segments=segments,
                    rot=(math.pi / 2, 0, 0)), ring_mat)


def _lugs(a, w, z, mat="chrome", depth=0.0):
    for side in (-1, 1):
        a.add(torus(0.009, 0.0028, at=(side * (w / 2 + 0.004), depth, z), segments=10, minor_segments=5,
                    rot=(0, math.pi / 2, 0)), mat)


def _button(a, at, r=0.012, h=0.012, mat="chrome", collar="chrome"):
    x, y, z = at
    a.add(cylinder(r * 1.5, 0.006, (x, y, z + 0.003), segments=16), collar)
    a.add(cylinder(r, h, (x, y, z + 0.006 + h / 2), segments=16, bevel=0.002), mat)


def retro(a):
    """Retro analog SLR: chrome and black leatherette, prism hump, big lens."""
    w, d, h = 0.32, 0.10, 0.13
    a.box("chrome", (w, d, h), (0, 0, h / 2), bevel=0.012, segments=3)
    a.box("leatherette", (w + 0.003, d + 0.004, 0.078), (0, 0, 0.068), bevel=0.01, segments=2)
    # Pentaprism hump with name plate.
    a.add(prism([(-0.06, 0), (0.06, 0), (0.035, 0.065), (-0.035, 0.065)], 0.085, at=(0, 0.004, h - 0.004)), "chrome")
    a.add(prism([(-0.062, 0), (0.062, 0), (0.037, 0.03), (-0.037, 0.03)], 0.087, at=(0, 0.004, h - 0.004)), "leatherette")
    a.box("metal_black", (0.05, 0.004, 0.014), (0, -0.039, h + 0.04))
    a.box("chrome", (0.03, 0.03, 0.008), (0, 0.004, h + 0.064))  # hot shoe
    # Lens with a ridged focus ring.
    rings = [(0.064, 0.0), (0.064, 0.012), (0.058, 0.014), (0.058, 0.024)]
    z = 0.0
    for k in range(5):
        y0 = 0.026 + k * 0.009
        rings += [(0.066, y0), (0.066, y0 + 0.004), (0.061, y0 + 0.005), (0.061, y0 + 0.008)]
    rings += [(0.057, 0.072), (0.057, 0.098), (0.061, 0.1), (0.061, 0.114), (0.052, 0.118)]
    _lens(a, (0, -d / 2 + 0.002, 0.072), rings, 0.046, body_mat="metal_black", ring_mat="chrome")
    a.add(torus(0.0585, 0.003, at=(0, -d / 2 - 0.085, 0.072), segments=24, rot=(math.pi / 2, 0, 0)), "chrome")
    # Controls.
    _button(a, (0.105, 0.012, h), r=0.011)
    a.add(cylinder(0.02, 0.014, (0.06, 0.012, h + 0.007), segments=18, bevel=0.002), "chrome")  # speed dial
    a.box("chrome", (0.06, 0.012, 0.006), (0.125, 0.025, h + 0.022), rot=(0, 0, 0.45), bevel=0.002)  # advance lever
    a.add(cylinder(0.008, 0.016, (0.125, 0.012, h + 0.012), segments=10), "chrome")
    a.add(cylinder(0.019, 0.016, (-0.1, 0.012, h + 0.008), segments=18, bevel=0.002), "chrome")  # rewind knob
    a.box("leatherette", (0.012, 0.006, 0.025), (0.09, -d / 2 - 0.003, 0.09), bevel=0.002)  # timer lever
    _lugs(a, w, 0.112)


def compact(a):
    """Rounded 90s point-and-shoot: cream shell, ochre grip, stepped lens."""
    w, d, h = 0.32, 0.09, 0.165
    a.add(prism(rounded_rect(w, h, 0.055, 5), d, at=(0, 0, h / 2)), "appliance_cream")
    a.add(cushion((0.075, 0.03, 0.15), at=(0.112, -d / 2 - 0.006, h / 2), round_=0.02, crown=0.1), "ochre")
    rings = [(0.072, 0.0), (0.072, 0.012), (0.063, 0.013), (0.063, 0.034), (0.054, 0.035), (0.054, 0.056), (0.046, 0.06)]
    _lens(a, (-0.025, -d / 2 + 0.002, 0.078), rings, 0.036, body_mat="charcoal", ring_mat="chrome")
    a.box("flash_white", (0.075, 0.008, 0.032), (0.05, -d / 2, 0.135), bevel=0.004)
    a.box("lens_glass", (0.03, 0.008, 0.022), (-0.105, -d / 2, 0.138), bevel=0.003)  # viewfinder
    a.add(cylinder(0.006, 0.006, (-0.07, -d / 2 - 0.001, 0.14), segments=10, axis="Y"), "terracotta")  # AF window
    _button(a, (0.11, 0.0, h - 0.002), r=0.014, h=0.01, mat="terracotta", collar="charcoal")
    a.box("charcoal", (0.05, 0.006, 0.012), (-0.06, 0.0, h - 0.004), bevel=0.003)  # LCD strip on top
    a.add(torus(0.011, 0.003, at=(-w / 2 - 0.004, 0.0, 0.13), segments=10, minor_segments=5,
                rot=(0, math.pi / 2, 0)), "charcoal")


def rangefinder(a):
    """Classic rangefinder: flat top, window strip, compact chrome lens."""
    w, d = 0.32, 0.075
    a.add(prism(rounded_rect(w, 0.105, 0.03, 4), d, at=(0, 0, 0.0525)), "leatherette")
    a.add(prism(rounded_rect(w + 0.002, 0.05, 0.022, 4), d + 0.003, at=(0, 0, 0.115)), "chrome")
    a.add(prism(rounded_rect(w + 0.002, 0.016, 0.008, 3), d + 0.003, at=(0, 0, 0.008)), "chrome")
    a.box("lens_glass", (0.042, 0.006, 0.026), (-0.11, -d / 2 - 0.002, 0.117), bevel=0.003)
    a.box("flash_white", (0.03, 0.006, 0.02), (-0.045, -d / 2 - 0.002, 0.117), bevel=0.003)
    a.box("lens_glass", (0.024, 0.006, 0.022), (0.03, -d / 2 - 0.002, 0.117), bevel=0.003)
    rings = [(0.052, 0.0), (0.052, 0.01), (0.048, 0.011)]
    for k in range(6):
        y0 = 0.013 + k * 0.006
        rings += [(0.054, y0), (0.054, y0 + 0.003), (0.05, y0 + 0.004)]
    rings += [(0.046, 0.05), (0.046, 0.062), (0.04, 0.066)]
    _lens(a, (-0.035, -d / 2 + 0.002, 0.058), rings, 0.032, body_mat="chrome", ring_mat="metal_black")
    a.box("chrome", (0.012, 0.014, 0.02), (-0.035, -d / 2 - 0.03, 0.006), bevel=0.003)  # focus tab
    top = 0.14
    _button(a, (0.115, 0.01, top), r=0.01, h=0.012)
    a.add(cylinder(0.024, 0.012, (0.07, 0.008, top + 0.006), segments=24, bevel=0.002), "chrome")
    a.add(cylinder(0.012, 0.004, (0.07, 0.008, top + 0.014), segments=16), "metal_black")
    a.box("chrome", (0.032, 0.03, 0.007), (-0.02, 0.0, top + 0.0035), bevel=0.002)  # shoe
    a.add(cylinder(0.018, 0.014, (-0.11, 0.008, top + 0.007), segments=18, bevel=0.002), "chrome")
    a.box("chrome", (0.03, 0.006, 0.004), (-0.095, 0.008, top + 0.016), rot=(0, 0, 0.3))
    _lugs(a, w, 0.1)


def instant(a):
    """Instant-print camera: muted pink wedge body, stripe, big lens, slot."""
    w = 0.30
    side = [(-0.11, 0.0), (0.09, 0.0), (0.09, 0.15), (0.03, 0.2), (-0.075, 0.2), (-0.11, 0.165)]
    a.add(prism(side, w, at=(0, 0, 0), axis="X"), "pink_light")
    a.box("charcoal", (w + 0.004, 0.205, 0.045), (0, -0.01, 0.0225), bevel=0.008)
    a.box("screen", (0.17, 0.006, 0.008), (0, -0.115, 0.03))  # print slot
    for k, mat in enumerate(("terracotta", "ochre", "sage")):
        a.box(mat, (0.016, 0.004, 0.115), (-0.005 + k * 0.017, -0.111, 0.105))
    rings = [(0.072, 0.0), (0.072, 0.045), (0.066, 0.047), (0.066, 0.056), (0.05, 0.062)]
    _lens(a, (0.075, -0.108, 0.1), rings, 0.042, body_mat="charcoal", ring_mat="cream")
    a.box("flash_white", (0.085, 0.008, 0.032), (-0.06, -0.11, 0.145), bevel=0.004)
    a.box("lens_glass", (0.032, 0.008, 0.026), (-0.08, -0.11, 0.095), bevel=0.004)  # viewfinder
    a.add(cylinder(0.017, 0.012, (-0.085, -0.114, 0.06), segments=16, axis="Y", bevel=0.003), "terracotta")
    a.box("charcoal", (0.05, 0.03, 0.022), (-0.07, 0.05, 0.205), bevel=0.006)  # eyepiece hood
    _lugs(a, w, 0.15, mat="charcoal", depth=0.0)


def digital(a):
    """Modern compact digital: sage body, tan grip, zoom lens, rear screen."""
    w, d, h = 0.32, 0.065, 0.16
    a.add(prism(rounded_rect(w, h, 0.03, 4), d, at=(0, 0, h / 2)), "sage")
    a.add(cushion((0.07, 0.04, 0.152), at=(0.118, -d / 2 - 0.012, h / 2), round_=0.018, crown=0.1), "leather_tan")
    rings = [(0.064, 0.0), (0.064, 0.022), (0.058, 0.023), (0.058, 0.05), (0.052, 0.051), (0.052, 0.074), (0.046, 0.08)]
    _lens(a, (-0.03, -d / 2 + 0.002, 0.078), rings, 0.034, body_mat="metal_black", ring_mat="chrome")
    a.add(sphere(0.007, (0.055, -d / 2 - 0.002, 0.135), scale=(1, 0.5, 1), segments=10, rings=6), "flash_white")
    a.box("cream", (0.07, 0.04, 0.02), (-0.09, 0.0, h + 0.008), bevel=0.006)  # pop-up flash
    a.box("flash_white", (0.06, 0.004, 0.012), (-0.09, -0.021, h + 0.008))
    a.add(cylinder(0.022, 0.014, (0.045, 0.004, h + 0.007), segments=20, bevel=0.002), "chrome")  # mode dial
    _button(a, (0.115, -0.004, h), r=0.011, h=0.01, mat="chrome", collar="metal_black")
    a.add(torus(0.018, 0.003, at=(0.115, -0.004, h + 0.005), segments=16), "metal_black")  # zoom ring
    a.box("screen_on", (0.19, 0.004, 0.11), (-0.035, d / 2 + 0.001, 0.08), bevel=0.004)
    a.box("metal_black", (0.2, 0.002, 0.12), (-0.035, d / 2, 0.08), bevel=0.004)
    for k in range(3):
        a.add(cylinder(0.008, 0.004, (0.1, d / 2 + 0.002, 0.11 - k * 0.026), segments=10, axis="Y"), "chrome")
    a.add(torus(0.01, 0.003, at=(w / 2 + 0.004, 0.0, 0.13), segments=10, minor_segments=5,
                rot=(0, math.pi / 2, 0)), "metal_black")


FAMILIES = [
    {
        "family": "camera",
        "group": "cameras",
        "category": "special",
        "room": "photo cameras (kitchen, study, hall, bedrooms, upper hall, balcony)",
        "replaces": "PhotoCamera body in scenes/interaction/photo_camera.tscn",
        "priority": 1,
        "target": (0.33, None, 0.2),
        "tolerance": 0.22,
        "tri_budget": 8000,
        "collision": "keep the scene's BoxShape3D 0.36 x 0.25 x 0.32",
        "notes": "Swap into photo_camera.tscn with rotation.y = PI and position.y = -0.09 (its lens points -Z and its body is centred).",
        "variants": [
            {"id": "camera_retro_01", "name": "Retro film SLR", "build": retro,
             "desc": "Chrome and black leatherette SLR with a prism hump, ridged focus ring, speed dial, advance lever and rewind knob."},
            {"id": "camera_compact_01", "name": "Cream point-and-shoot", "build": compact,
             "desc": "Rounded cream shell, ochre grip, stepped zoom lens, flash window, viewfinder and a terracotta shutter button."},
            {"id": "camera_rangefinder_01", "name": "Classic rangefinder", "build": rangefinder,
             "desc": "Flat-topped black and chrome body, window strip, compact chrome lens with focus tab, shutter dial and shoe."},
            {"id": "camera_instant_01", "name": "Pink instant camera", "build": instant,
             "desc": "Muted pink wedge body with a terracotta-ochre-sage stripe, big lens, flash bar, viewfinder and print slot."},
            {"id": "camera_digital_01", "name": "Sage digital compact", "build": digital,
             "desc": "Slim sage body with a tan grip, zoom lens, pop-up flash, mode dial and a lit rear screen."},
        ],
    },
]
