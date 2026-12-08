"""Fabric library for the characters' clothes (used by build_characters.py
and build_creator.py).

Every fabric is a small tileable pair of textures made here with numpy (no
downloaded images): a greyscale albedo pattern (close to white, multiplied
by the garment's colour) and a normal map from a height pattern, plus a
roughness. One texture covers TILE metres; meshes get box-projected UVs in
metres / TILE (box_uv), so a knit stitch or a denim twill line has the same
real size on every garment.

A garment's material keeps its colour name and adds the fabric after two
underscores ("top__knit", "jacket__denim"); the game recolours by the part
before "__" (CharacterLook.colour_key), so the colours still change at
runtime and the pattern stays.

Fabrics:
  knit      stockinette stitches in columns (jumpers, cardigans, scarves, hats)
  rib       ribbed knit (cuffs, turtlenecks, beanie bands)
  fleece    soft brushed jersey (sweatshirts, hoodies, joggers)
  cotton    fine plain weave (shirts, skirts, dresses)
  twill     diagonal chino twill (trousers)
  denim     coarse twill with slubby heather (denim jacket, overalls)
  suiting   fine worsted twill (blazers, waistcoats, ties)
  wool      felted coat wool
  leather   pebbled leather (biker jacket, shoes, boots, belts)
  nylon     ripstop shell (puffer, track top, rain jacket)
  velvet    soft pile, dark at grazing angles (corset)
"""

import math

import bpy
import numpy as np

SIZE = 256
TILE = 0.1

FABRICS = {
    # name: (roughness, normal strength)
    "knit": (0.92, 0.9),
    "rib": (0.9, 0.8),
    "fleece": (0.95, 0.35),
    "cotton": (0.82, 0.35),
    "twill": (0.85, 0.55),
    "denim": (0.88, 0.75),
    "suiting": (0.7, 0.4),
    "wool": (0.95, 0.22),
    "leather": (0.45, 0.45),
    "nylon": (0.42, 0.35),
    "velvet": (0.75, 0.3),
}


def _grid():
    y, x = np.mgrid[0:SIZE, 0:SIZE].astype(np.float64) / SIZE
    return x, y


def _noise(seed, sigma_x, sigma_y=None):
    """Tileable smooth noise (std 1): white noise low-passed in Fourier
    space; sigma in pixels, may differ across and along."""
    sigma_y = sigma_x if sigma_y is None else sigma_y
    rng = np.random.default_rng(seed)
    white = rng.standard_normal((SIZE, SIZE))
    ky = np.fft.fftfreq(SIZE)[:, None]
    kx = np.fft.fftfreq(SIZE)[None, :]
    gauss = np.exp(-2.0 * math.pi ** 2 * ((kx * sigma_x) ** 2 + (ky * sigma_y) ** 2))
    result = np.real(np.fft.ifft2(np.fft.fft2(white) * gauss))
    return (result - result.mean()) / (result.std() + 1e-9)


def _frac(a):
    return a - np.floor(a)


def pattern(name):
    """(albedo 0..1, height 0..1) arrays for a fabric."""
    x, y = _grid()
    if name in ("knit", "rib"):
        columns = 11 if name == "knit" else 16
        rows = 16
        u = x * columns
        v = y * rows
        fu = _frac(u)
        lean = np.abs(fu - 0.5) * 2.0
        if name == "knit":
            # Each stitch is a V: two legs leaning in, row after row.
            fv = _frac(v + lean * 0.5)
            height = np.sin(math.pi * fu) ** 0.7 * (0.55 + 0.45 * np.cos(2 * math.pi * fv))
        else:
            # Ribs: raised columns with fine stitches.
            height = np.sin(math.pi * fu) ** 1.5 * (0.85 + 0.15 * np.cos(2 * math.pi * _frac(v + lean * 0.5)))
        height = height + 0.06 * _noise(11, 1.2)
        albedo = 0.84 + 0.16 * np.clip(height, 0, 1) + 0.03 * _noise(12, 6)
    elif name == "fleece":
        height = 0.5 + 0.25 * _noise(21, 1.0) + 0.15 * _noise(22, 4.0)
        albedo = 0.93 + 0.04 * _noise(23, 3.0)
    elif name == "cotton":
        weave = 0.5 + 0.25 * (np.sin(2 * math.pi * x * 64) * np.sin(2 * math.pi * y * 64))
        height = weave + 0.08 * _noise(31, 1.0)
        albedo = 0.94 + 0.03 * weave + 0.02 * _noise(32, 8.0)
    elif name in ("twill", "suiting"):
        period = 30 if name == "twill" else 44
        lines = 0.5 + 0.5 * np.sin(2 * math.pi * (x + y) * period)
        height = lines + 0.1 * _noise(41, 1.0)
        albedo = 0.92 + 0.06 * lines + 0.02 * _noise(42, 10.0)
    elif name == "denim":
        lines = 0.5 + 0.5 * np.sin(2 * math.pi * (x - y) * 32)
        # Slubs: white weft flecks stretched along the threads.
        slub = np.clip(_noise(51, 0.6, 7.0), 0, None)
        height = lines + 0.15 * _noise(52, 1.0)
        albedo = 0.84 + 0.1 * lines + 0.06 * np.clip(slub, 0, 2.0) - 0.02 * _noise(53, 18.0)
    elif name == "wool":
        height = 0.5 + 0.15 * _noise(61, 1.2) + 0.05 * _noise(62, 6.0)
        albedo = 0.94 + 0.03 * _noise(63, 1.5) + 0.015 * _noise(64, 14.0)
    elif name == "leather":
        cells = 1.0 - np.abs(_noise(71, 3.0)) - 0.6 * np.abs(_noise(72, 6.0))
        height = 0.5 + 0.3 * cells
        albedo = 0.9 + 0.06 * cells + 0.03 * _noise(73, 20.0)
    elif name == "nylon":
        grid = np.maximum(np.cos(2 * math.pi * x * 20) ** 40, np.cos(2 * math.pi * y * 20) ** 40)
        height = 0.4 + 0.3 * grid + 0.05 * _noise(81, 1.0)
        albedo = 0.97 - 0.04 * grid
    elif name == "velvet":
        height = 0.5 + 0.1 * _noise(91, 1.0)
        albedo = 0.9 + 0.06 * _noise(92, 12.0)
    else:
        height = np.full((SIZE, SIZE), 0.5)
        albedo = np.ones((SIZE, SIZE))
    return np.clip(albedo, 0.0, 1.0), np.clip(height, 0.0, 1.0)


def _to_image(name, rgb, colour_space):
    image = bpy.data.images.new(name, SIZE, SIZE, alpha=False)
    image.colorspace_settings.name = colour_space
    rgba = np.ones((SIZE, SIZE, 4), dtype=np.float32)
    rgba[:, :, :3] = rgb
    image.pixels.foreach_set(rgba.ravel())
    image.file_format = "PNG"
    image.pack()
    return image


def images(name):
    """(albedo image, normal image) for a fabric, made once."""
    albedo_name, normal_name = "fabric_%s_albedo" % name, "fabric_%s_normal" % name
    if albedo_name in bpy.data.images and normal_name in bpy.data.images:
        return bpy.data.images[albedo_name], bpy.data.images[normal_name]
    albedo, height = pattern(name)
    gray = np.repeat(albedo[:, :, None], 3, axis=2)
    # Normal from the height's slope (tileable: wrap-around differences).
    strength = 4.0
    dx = (np.roll(height, -1, axis=1) - np.roll(height, 1, axis=1)) * strength
    dy = (np.roll(height, -1, axis=0) - np.roll(height, 1, axis=0)) * strength
    normal = np.stack([-dx, -dy, np.ones_like(dx)], axis=2)
    normal /= np.linalg.norm(normal, axis=2, keepdims=True)
    normal = normal * 0.5 + 0.5
    return _to_image(albedo_name, gray, "sRGB"), _to_image(normal_name, normal, "Non-Color")


def fabric_material(base, fabric):
    """The base material (its colour and name) made of a fabric: albedo
    pattern multiplied by the colour, a normal map and the roughness.
    Named <base>__<fabric>."""
    if fabric not in FABRICS:
        return base
    key = base.name + "__" + fabric
    if key in bpy.data.materials:
        # Made already for this set (clear_scene removes the previous set's).
        return bpy.data.materials[key]
    roughness, strength = FABRICS[fabric]
    colour = tuple(base.diffuse_color)
    mat = bpy.data.materials.new(key)
    mat.use_nodes = True
    mat.diffuse_color = colour
    nodes = mat.node_tree.nodes
    links = mat.node_tree.links
    bsdf = nodes.get("Principled BSDF")
    albedo_image, normal_image = images(fabric)
    tex = nodes.new("ShaderNodeTexImage")
    tex.image = albedo_image
    mix = nodes.new("ShaderNodeMix")
    mix.data_type = "RGBA"
    mix.blend_type = "MULTIPLY"
    mix.inputs["Factor"].default_value = 1.0
    mix.inputs[7].default_value = colour
    links.new(tex.outputs["Color"], mix.inputs[6])
    links.new(mix.outputs[2], bsdf.inputs["Base Color"])
    ntex = nodes.new("ShaderNodeTexImage")
    ntex.image = normal_image
    nmap = nodes.new("ShaderNodeNormalMap")
    nmap.inputs["Strength"].default_value = strength
    links.new(ntex.outputs["Color"], nmap.inputs["Color"])
    links.new(nmap.outputs["Normal"], bsdf.inputs["Normal"])
    bsdf.inputs["Roughness"].default_value = roughness
    if "Specular IOR Level" in bsdf.inputs:
        bsdf.inputs["Specular IOR Level"].default_value = 0.35 if fabric in ("leather", "nylon") else 0.2
    return mat


def base_name(material_name):
    """The colour part of a material's name ("jacket" for "jacket__denim")."""
    return material_name.split("__")[0]


def box_uv(mesh):
    """UVs in metres / TILE, projected along each face's main axis (rest
    pose), so patterns keep their real size and knit columns stand upright."""
    if mesh.uv_layers.get("UVMap") is None:
        mesh.uv_layers.new(name="UVMap")
    uv = mesh.uv_layers["UVMap"]
    verts = mesh.vertices
    for poly in mesh.polygons:
        n = poly.normal
        axis = max(range(3), key=lambda i: abs(n[i]))
        for li in poly.loop_indices:
            co = verts[mesh.loops[li].vertex_index].co
            if axis == 0:
                u, v = co.y * (1 if n.x > 0 else -1), co.z
            elif axis == 1:
                u, v = co.x * (-1 if n.y > 0 else 1), co.z
            else:
                u, v = co.x, co.y
            uv.data[li].uv = (u / TILE, v / TILE)


def dress(obj, plan):
    """Gives an object's colour materials their fabrics: plan maps a colour
    name ("top", "jacket", ...) to a fabric; slots are matched by the colour
    part of their material's name (a ready-made's "<id>_top" as well)."""
    mesh = obj.data
    box_uv(mesh)
    for index, slot_mat in enumerate(mesh.materials):
        if slot_mat is None:
            continue
        colour = base_name(slot_mat.name)
        for name, fabric in plan.items():
            if colour == name or colour.endswith("_" + name):
                mesh.materials[index] = fabric_material(slot_mat, fabric)
                break
