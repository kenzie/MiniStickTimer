#!/usr/bin/env python3
"""Generate tvOS 3-layer parallax app icon from mst-{background,middle,foreground}.png.

Uses ImageMagick (magick) for alpha channel work. Layers:
  Layer0 (back):   mst-background.png  — opaque, living-room scene
  Layer1 (middle): mst-middle.png      — white background removed, scoreboard floating
  Layer2 (front):  mst-foreground.png  — white background removed, hockey sticks
"""

import subprocess
import os
import shutil

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
DOWNLOADS = os.path.expanduser("~/Downloads")
SOURCES = {
    "back": os.path.join(DOWNLOADS, "mst-background.png"),
    "middle": os.path.join(DOWNLOADS, "mst-middle.png"),
    "front": os.path.join(DOWNLOADS, "mst-foreground.png"),
}

BRAND_ASSETS = os.path.join(
    SCRIPT_DIR, "MiniStickTimer", "Resources", "Assets.xcassets",
    "App Icon & Top Shelf Image.brandassets"
)

# tvOS icon sizes
ICON_SIZES = {
    "App Icon - App Store": (1280, 768),
    "App Icon": (400, 240),
}

TOP_SHELF_SIZES = {
    "Top Shelf Image": (1920, 720),
    "Top Shelf Image Wide": (2320, 720),
}


def run(cmd):
    """Run command, raise on failure."""
    result = subprocess.run(cmd, capture_output=True, text=True)
    if result.returncode != 0:
        print(f"Command failed: {' '.join(cmd)}")
        print(result.stderr)
        raise SystemExit(1)
    return result


def resize_crop(source, output, width, height, remove_white=False):
    """Resize source to cover target dimensions and center-crop to exact size.

    If remove_white=True, replaces white/near-white pixels with transparent.
    """
    cmd = ["magick", source]

    if remove_white:
        # Replace near-white (threshold 10%) with transparent
        cmd += ["-fuzz", "10%", "-transparent", "white"]

    # Resize to cover (^ = fill), then center crop
    cmd += [
        "-resize", f"{width}x{height}^",
        "-gravity", "center",
        "-extent", f"{width}x{height}",
        output,
    ]
    run(cmd)


def make_opaque(input_path, output_path, width, height):
    """Resize background image to exactly fill the target size (must be opaque)."""
    run([
        "magick", input_path,
        "-resize", f"{width}x{height}^",
        "-gravity", "center",
        "-extent", f"{width}x{height}",
        "-alpha", "off",
        output_path,
    ])


def write_json(path, content):
    with open(path, "w") as f:
        f.write(content)


def setup_imagestack(stack_name, width, height):
    """Create a 3-layer imagestack."""
    stack_dir = os.path.join(BRAND_ASSETS, f"{stack_name}.imagestack")
    if os.path.exists(stack_dir):
        shutil.rmtree(stack_dir)

    layers = [
        ("Layer0", SOURCES["back"], "back.png", False, True),   # opaque bg
        ("Layer1", SOURCES["middle"], "middle.png", True, False),
        ("Layer2", SOURCES["front"], "front.png", True, False),
    ]

    print(f"{stack_name} ({width}x{height}):")
    for layer_name, source, filename, remove_white, is_back in layers:
        layer_dir = os.path.join(stack_dir, f"{layer_name}.imagestacklayer")
        img_dir = os.path.join(layer_dir, "Content.imageset")
        os.makedirs(img_dir, exist_ok=True)

        out_path = os.path.join(img_dir, filename)
        if is_back:
            make_opaque(source, out_path, width, height)
            print(f"  {layer_name}: {filename} (opaque)")
        else:
            resize_crop(source, out_path, width, height, remove_white=remove_white)
            print(f"  {layer_name}: {filename} (alpha)")

        write_json(os.path.join(img_dir, "Contents.json"),
                   IMAGESET_JSON.format(filename=filename))
        write_json(os.path.join(layer_dir, "Contents.json"), LAYER_JSON)

    # Imagestack root
    write_json(os.path.join(stack_dir, "Contents.json"), IMAGESTACK_JSON)


def setup_top_shelf(name, width, height):
    """Top shelf = opaque background image only (no layers)."""
    img_dir = os.path.join(BRAND_ASSETS, f"{name}.imageset")
    if os.path.exists(img_dir):
        shutil.rmtree(img_dir)
    os.makedirs(img_dir, exist_ok=True)

    img_path = os.path.join(img_dir, "shelf.png")
    make_opaque(SOURCES["back"], img_path, width, height)
    print(f"{name}: {width}x{height}")

    write_json(os.path.join(img_dir, "Contents.json"),
               IMAGESET_JSON.format(filename="shelf.png"))


# JSON templates
IMAGESET_JSON = """\
{{
  "images" : [
    {{
      "filename" : "{filename}",
      "idiom" : "tv",
      "scale" : "1x"
    }}
  ],
  "info" : {{
    "author" : "xcode",
    "version" : 1
  }}
}}
"""

LAYER_JSON = """\
{
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
"""

IMAGESTACK_JSON = """\
{
  "info" : {
    "author" : "xcode",
    "version" : 1
  },
  "layers" : [
    {
      "filename" : "Layer2.imagestacklayer"
    },
    {
      "filename" : "Layer1.imagestacklayer"
    },
    {
      "filename" : "Layer0.imagestacklayer"
    }
  ]
}
"""

BRANDASSETS_JSON = """\
{
  "assets" : [
    {
      "filename" : "App Icon - App Store.imagestack",
      "idiom" : "tv",
      "role" : "primary-app-icon",
      "size" : "1280x768"
    },
    {
      "filename" : "App Icon.imagestack",
      "idiom" : "tv",
      "role" : "primary-app-icon",
      "size" : "400x240"
    },
    {
      "filename" : "Top Shelf Image Wide.imageset",
      "idiom" : "tv",
      "role" : "top-shelf-image-wide",
      "size" : "2320x720"
    },
    {
      "filename" : "Top Shelf Image.imageset",
      "idiom" : "tv",
      "role" : "top-shelf-image",
      "size" : "1920x720"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
"""


def main():
    # Verify sources exist
    for name, path in SOURCES.items():
        if not os.path.exists(path):
            print(f"ERROR: missing {name} at {path}")
            raise SystemExit(1)

    os.makedirs(BRAND_ASSETS, exist_ok=True)
    write_json(os.path.join(BRAND_ASSETS, "Contents.json"), BRANDASSETS_JSON)

    for name, (w, h) in ICON_SIZES.items():
        setup_imagestack(name, w, h)

    print()
    for name, (w, h) in TOP_SHELF_SIZES.items():
        setup_top_shelf(name, w, h)

    print("\nDone.")


if __name__ == "__main__":
    main()
