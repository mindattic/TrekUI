# assets/ - generated graphics and test media

Everything in this folder except this README and `.gitignore` is **generated** and **not committed**.
Every image is a PNG.

```
assets/
  brand/<app>/icon-512x512.png               Play app icon (512 x 512, <= 1 MB)
  brand/<app>/featured-1024x500.png          Play feature graphic (1024 x 500)
  store/<app>/<section>/NN-<name>.png        Play screenshots, upload-ready, in upload order
  captures/<app>/<section>/NN-<name>.png     the raw emulator captures the store shots are made from
  devices/<device>-api<N>[-<orientation>]/   the instrumented scenarios on every emulator of the matrix
```

- `<app>` is `launcher`, `messages`, `keyboard` or `lockscreen`.
- `<section>` is the Play Console's screenshot section: `phone`, `foldable`, `tablet-7in` or `tablet-10in`.

## What Play wants and what each section holds

| Section | Play's rule | Here |
|---|---|---|
| App icon | PNG, 512 x 512, <= 1 MB | `brand/<app>/icon-512x512.png` |
| Feature graphic | PNG, 1024 x 500, <= 15 MB | `brand/<app>/featured-1024x500.png` |
| Phone | 2-8, 9:16 or 16:9, sides 320-3840; 4+ at >= 1080 px to be promotable | Pixel 7 portrait, padded to 9:16 (1350 x 2400) |
| Foldable | 3-8, sides 960-3840: one 1:1 unfolded, one 4:3 unfolded, one 10:16 folded outer | Pixel Fold inner screens alternately 1:1 and 4:3, then the outer screen at 10:16 |
| 7-inch tablet | up to 8, 9:16 or 16:9, sides 320-3840 | 7-inch tablet (1200 x 1920), padded to 9:16 / 16:9 |
| 10-inch tablet | up to 8, 9:16 or 16:9, sides 1080-7680 | Pixel Tablet (2560 x 1600), padded to 16:9 |

Padding is black (the TrekUI background); nothing is cropped.

## How to rebuild

| Step | Command | Writes |
|---|---|---|
| Captures, all four apps (one emulator per section) | `pwsh scripts/capture/store-shots.ps1 -Avd trekui_pixel_7_api37.0 -Kind phone`, then `-Avd trekui_pixel_fold_api37.0 -Kind fold`, `-Avd trekui_tablet_7in_api37.0 -Kind tablet7`, `-Avd trekui_pixel_tablet_api37.0 -Kind tablet10` | `captures/<app>/<section>/` |
| Store shots and brand art | `python scripts/release/build-store-assets.py` | `brand/`, `store/` |
| File them into the Play listing | `python scripts/release/fill-store-shots.py` | `fastlane/metadata/<app>/android/en-US/images/` |

Store captures come from the production release APKs (build them first), with demo data and a clean
10:47 status bar. On the fold, `90-outer*.png` is the folded outer screen (`adb emu fold`).
The `devices/` matrix shots are test media, never store material.

Device file names: `<Class>_<scenario>[-<step>]__<device>__api<N>__<portrait|landscape>.png`.
CI publishes its own emulator runs to GitHub Pages; see scripts/capture/README.md.
