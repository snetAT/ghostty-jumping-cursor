# Ghostty Jumping Cursor

A GLSL shader that makes the Ghostty cursor bounce when it moves. The rounded
blue block squashes and stretches with each bounce, then pulses between two
shades of blue at rest. A soft glow outlines the block, and detected text beneath
it is darkened for contrast. The default colors are tuned for dark backgrounds.

## Installation

Requires Ghostty 1.2.0 or later for the cursor uniforms. No build step is needed.

1. Keep [`jumping-cursor.glsl`](jumping-cursor.glsl) somewhere Ghostty can read it.
2. Add the following to your Ghostty configuration (typically
   `~/.config/ghostty/config.ghostty`, or `~/.config/ghostty/config` on older versions).
   Replace the example path with the actual absolute path to the shader.

   ```ini
   custom-shader = /absolute/path/to/jumping-cursor.glsl
   custom-shader-animation = true
   cursor-opacity = 0
   ```

   `cursor-opacity = 0` hides Ghostty's built-in cursor so only the shader's
   cursor is visible.
3. Reload the configuration (`Ctrl+Shift+,` on Linux or `Cmd+Shift+,` on macOS)
   and move the cursor in a focused terminal to see it bounce.

To disable the effect, remove the shader entry and restore your previous
`cursor-opacity` setting, then reload the configuration.

## Customization

Edit the constants at the top of `jumping-cursor.glsl` and reload the configuration.

| Settings | What they control |
| --- | --- |
| `DURATION`, `JUMP_HEIGHT`, `BOUNCES`, `DECAY` | Animation length, bounce height, bounce count, and damping |
| `SQUASH_AMOUNT`, `CORNER_RADIUS` | Squash-and-stretch strength and corner rounding |
| `COLOR_A`, `COLOR_B`, `PULSE_SPEED` | Cursor colors and idle pulse speed |
| `GLOW_RADIUS`, `GLOW_INTENSITY` | Glow size and brightness |
| `TEXT_THRESH_LOW`, `TEXT_THRESH_HIGH`, `TEXT_INVERT` | Text detection thresholds and the color applied to detected text |
