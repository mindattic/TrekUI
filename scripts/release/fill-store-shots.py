#!/usr/bin/env python3
"""Files every app's store screenshots and art into the Play listing (fastlane/metadata/<app>/).

    python -I scripts/release/fill-store-shots.py

Same as `build-store-assets.py --fastlane`: it rebuilds assets/brand/ and assets/store/ from
assets/captures/ (and the launcher's picks from assets/devices/), then copies them into
fastlane/metadata/<app>/android/en-US/images/. See build-store-assets.py for the layout and Play's rules.
"""
import os
import runpy
import sys

sys.argv = [sys.argv[0], '--fastlane'] + sys.argv[1:]
runpy.run_path(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'build-store-assets.py'), run_name='__main__')
