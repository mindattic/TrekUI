#!/usr/bin/env python3
"""Builds every Google Play graphic for all four apps into assets/, in one layout, to the Play Console's rules.

    python -I scripts/release/build-store-assets.py              # rebuild assets/brand and assets/store
    python -I scripts/release/build-store-assets.py --fastlane   # also file them into fastlane/metadata/<app>/

Layout (every file a PNG):

    assets/brand/<app>/icon-512x512.png             App icon, 512 x 512, at most 1 MB
    assets/brand/<app>/featured-1024x500.png        Feature graphic, 1024 x 500, at most 15 MB
    assets/store/<app>/<section>/NN-<name>.png      Upload-ready screenshots, in upload order
    assets/captures/<app>/<section>/NN-<name>.png   The raw emulator captures they are made from

    <app>      launcher | messages | keyboard | lockscreen
    <section>  phone | foldable | tablet-7in | tablet-10in   (the Play Console's four screenshot sections)

Play's rules, applied here (black padding, the TrekUI background; never cropped):
  phone        2-8, exactly 9:16 or 16:9, sides 320-3840; at least 4 with every side >= 1080 to be promotable
  tablet-7in   up to 8, exactly 9:16 or 16:9, sides 320-3840
  tablet-10in  up to 8, exactly 9:16 or 16:9, sides 1080-7680
  foldable     3-8, sides 960-3840: unfolded inner screens alternately 1:1 and 4:3, then the folded outer
               screen(s) (captures named 9x-outer*) at 10:16 portrait
  every screenshot at most 8 MB

Captures come from scripts/capture/store-shots.ps1, one run per section's emulator; it writes
assets/captures/<app>/<section>/ for all four apps.
Brand art comes from the committed listing art (fastlane/metadata/<app>/android/en-US/images/, made by
tools/art). Needs Pillow.
"""
import argparse
import glob
import os
import re
import shutil
import sys

try:
    from PIL import Image
except ImportError:
    sys.exit('Pillow is required: python -m pip install pillow')

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
ASSETS = os.path.join(ROOT, 'assets')
APPS = ['launcher', 'messages', 'keyboard', 'lockscreen']
SECTIONS = ['phone', 'foldable', 'tablet-7in', 'tablet-10in']
FASTLANE_FOLDER = {'phone': 'phoneScreenshots', 'foldable': 'foldableScreenshots',
                   'tablet-7in': 'sevenInchScreenshots', 'tablet-10in': 'tenInchScreenshots'}
MAX_SHOTS = 8
MAX_SHOT_BYTES = 8 * 1024 * 1024
# (min side, max side) per section
SIDES = {'phone': (1080, 3840), 'tablet-7in': (320, 3840), 'tablet-10in': (1080, 7680), 'foldable': (960, 3840)}



def pad(img, rw, rh, lo, hi):
    """Pads with black, centred, to exactly rw:rh (never crops), scaled so every side is within lo..hi.

    The result is (rw*k, rh*k) for a whole k, so the ratio is exact, as Play checks it.
    """
    w, h = img.size
    k = max(-(-w // rw), -(-h // rh))            # smallest canvas that holds the image
    s = 1.0
    if min(rw, rh) * k < lo:
        s = lo / (min(rw, rh) * k)
    if max(rw, rh) * k * s > hi:
        s = hi / (max(rw, rh) * k)
    if s != 1.0:
        img = img.resize((max(1, int(w * s)), max(1, int(h * s))), Image.LANCZOS)
        w, h = img.size
        k = max(-(-w // rw), -(-h // rh), -(-lo // min(rw, rh)))
        k = min(k, hi // max(rw, rh))
    tw, th = rw * k, rh * k
    out = Image.new('RGB', (tw, th), (0, 0, 0))
    out.paste(img.convert('RGB'), ((tw - w) // 2, (th - h) // 2))
    return out


def ratio_pad(img, lo, hi):
    """9:16 for portrait, 16:9 for landscape."""
    return pad(img, 9, 16, lo, hi) if img.height >= img.width else pad(img, 16, 9, lo, hi)


def is_outer(path):
    return re.match(r'^9\d-outer', os.path.basename(path)) is not None


def build_section(app, section):
    """Returns [(name, image)] ready for upload, from assets/captures/<app>/<section>/."""
    files = sorted(glob.glob(os.path.join(ASSETS, 'captures', app, section, '*.png')))
    lo, hi = SIDES[section]
    if section == 'foldable':
        inner = [f for f in files if not is_outer(f)]
        outer = [f for f in files if is_outer(f)]
        inner = inner[:MAX_SHOTS - min(len(outer), 2)]
        out = []
        for i, f in enumerate(inner):
            img = Image.open(f)
            out.append((os.path.basename(f), pad(img, 1, 1, lo, hi) if i % 2 == 0 else pad(img, 4, 3, lo, hi)))
        for f in outer[:MAX_SHOTS - len(out)]:
            out.append((os.path.basename(f), pad(Image.open(f), 10, 16, lo, hi)))
        return out
    return [(os.path.basename(f), ratio_pad(Image.open(f), lo, hi)) for f in files[:MAX_SHOTS]]


def save_png(img, path):
    img.save(path, optimize=True)
    if os.path.getsize(path) > MAX_SHOT_BYTES:
        img.convert('P', palette=Image.ADAPTIVE, colors=256).save(path, optimize=True)
    return os.path.getsize(path)


def check(app, section, shots):
    """Warnings for anything the Play Console would refuse."""
    n = len(shots)
    problems = []
    if section == 'phone' and n < 2:
        problems.append(f'{n} shots, Play needs 2-8')
    if section == 'phone' and sum(1 for _, im in shots if min(im.size) >= 1080) < 4:
        problems.append('fewer than 4 shots >= 1080 px, not promotable')
    if section == 'foldable':
        ratios = {(im.width * 48 // im.height) for _, im in shots if (im.width * 48) % im.height == 0}
        if n < 3 or 48 not in ratios or 64 not in ratios or 30 not in ratios:
            problems.append('needs 3-8 with a 1:1 inner, a 4:3 inner and a 10:16 outer')
    allowed = {'foldable': {(1, 1), (4, 3), (3, 4), (16, 10), (10, 16), (16, 9), (9, 16)}}.get(section, {(9, 16), (16, 9)})
    lo, hi = SIDES[section]
    for name, im in shots:
        w, h = im.size
        if not any(w * b == h * a for a, b in allowed):
            problems.append(f'{name}: {w}x{h} is not an allowed ratio')
        if min(w, h) < lo or max(w, h) > hi:
            problems.append(f'{name}: {w}x{h} outside {lo}-{hi} px')
    for p in problems:
        print(f'  WARNING {app}/{section}: {p}')
    return not problems


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--fastlane', action='store_true', help='also replace fastlane/metadata/<app>/.../images/')
    a = ap.parse_args()
    ok = True

    for app in APPS:
        images = os.path.join(ROOT, 'fastlane', 'metadata', app, 'android', 'en-US', 'images')
        brand = os.path.join(ASSETS, 'brand', app)
        os.makedirs(brand, exist_ok=True)
        for src, name, size, cap in (('icon.png', 'icon-512x512.png', (512, 512), 1024 * 1024),
                                     ('featureGraphic.png', 'featured-1024x500.png', (1024, 500), 15 * 1024 * 1024)):
            img = Image.open(os.path.join(images, src)).convert('RGBA' if src == 'icon.png' else 'RGB')
            if img.size != size:
                img = img.resize(size, Image.LANCZOS)
            n = save_png(img, os.path.join(brand, name))
            if n > cap:
                print(f'  WARNING brand/{app}/{name}: {n} bytes, over the limit')
                ok = False
        print(f'brand/{app}: icon-512x512.png, featured-1024x500.png')

        for section in SECTIONS:
            shots = build_section(app, section)
            dest = os.path.join(ASSETS, 'store', app, section)
            shutil.rmtree(dest, ignore_errors=True)
            os.makedirs(dest)
            for i, (name, img) in enumerate(shots, 1):
                stem = re.sub(r'^\d+-', '', os.path.splitext(name)[0])
                if save_png(img, os.path.join(dest, f'{i:02d}-{stem}.png')) > MAX_SHOT_BYTES:
                    print(f'  WARNING store/{app}/{section}/{i:02d}: over 8 MB')
                    ok = False
            sizes = ', '.join(sorted({'%dx%d' % im.size for _, im in shots}))
            print(f'store/{app}/{section}: {len(shots)} -> {sizes}')
            ok = check(app, section, shots) and ok
            if a.fastlane and shots:
                fl = os.path.join(images, FASTLANE_FOLDER[section])
                os.makedirs(fl, exist_ok=True)
                for old in glob.glob(os.path.join(fl, '*.png')) + glob.glob(os.path.join(fl, '*.jpg')):
                    os.remove(old)
                for i, f in enumerate(sorted(glob.glob(os.path.join(dest, '*.png'))), 1):
                    shutil.copyfile(f, os.path.join(fl, f'{i:02d}.png'))
    return 0 if ok else 1


if __name__ == '__main__':
    sys.exit(main())
