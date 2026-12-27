# Microorganisms

A Qt Quick (QML) animation of microscopic organisms — diatoms and
parameciums — drawn as continuously-evolving white line art on a pastel
lavender background.

Built against **Qt 5.15** using the classic `qmake` project format.

## What's in here

- `organisms.pro` — qmake project file
- `main.cpp` — minimal `QGuiApplication` / `QQmlApplicationEngine` bootstrap
- `qml.qrc` — Qt resource file bundling the QML into the binary
- `qml/main.qml` — the actual scene: a `Canvas` that redraws every frame,
  procedurally animating a handful of diatoms (radial, pulsing, striated
  shapes) and parameciums (slipper-shaped bodies with a beating-cilia wave
  and a wandering swim path)

## Building

### Qt Creator (recommended to start)

Open `organisms.pro` in Qt Creator, pick a Qt 5.15 kit, and hit Run.

### Command line

```
mkdir build && cd build
qmake ../organisms.pro
# then, depending on platform:
nmake          # MSVC on Windows
mingw32-make   # MinGW on Windows
make           # Linux/macOS
```

## Tuning the animation

Everything about the scene lives in `qml/main.qml`:

- `diatoms` / `parameciums` — arrays of per-organism parameters (position,
  size, speed, phase). Add entries to add more organisms.
- `bodyRadius()` — the parametric shape function behind each paramecium's
  wobbling outline.
- The `Timer` at the bottom drives a 60fps redraw loop by incrementing a
  `t` (time) property and calling `requestPaint()`.
