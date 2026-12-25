# Requirements for Building:
- Zig

# Building/Running for Desktop:
`zig build run` to build and run on desktop.

# Building/Running for Web:
- `zig build -Dtarget=wasm32-emscripten` to build for web.
- `cd web_build` and `python -m http.server 8000` (to serve the web build on port 8000)
