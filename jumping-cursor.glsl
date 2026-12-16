const float DURATION = 0.48;      // Total animation duration in seconds, including bounces
const float JUMP_HEIGHT = 12.0;   // Height scale of the first bounce in pixels
const float BOUNCES = 3.0;        // Number of bounces (whole number written with .0)
const float DECAY = 3.2;          // Damping (higher values make bounces fade faster)
const float SQUASH_AMOUNT = 0.40; // Deformation strength (0.0 = none, 0.5 = strong)
const float CORNER_RADIUS = 2.0;  // Rectangle corner radius in pixels

// Colors and contrast to match PS1 (\033[01;34m = bold blue, \e[1;40m = bold text on black)
const vec3 COLOR_A = vec3(0.28, 0.58, 1.00); // Bright, high-contrast prompt blue
const vec3 COLOR_B = vec3(0.12, 0.32, 0.78); // Deeper blue for the idle pulse
const vec3 TEXT_INVERT = vec3(0.01, 0.01, 0.02); // Near-black for maximum text contrast

// Glow settings
const float GLOW_RADIUS = 10.0;   // Glow radius in pixels
const float GLOW_INTENSITY = 0.32; // Glow brightness

// Text detection thresholds
const float TEXT_THRESH_LOW = 0.12;
const float TEXT_THRESH_HIGH = 0.28;
const float PULSE_SPEED = 2.2;

float sdRoundedBox(vec2 p, vec2 b, float r) {
    vec2 q = abs(p) - b + r;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    vec4 termColor = texture(iChannel0, uv);

    // Fall back to 10 x 20 pixels if Ghostty reports a zero size with cursor-opacity=0
    vec2 curSize = (iCurrentCursor.z > 0.0 && iCurrentCursor.w > 0.0) ? iCurrentCursor.zw : vec2(10.0, 20.0);
    vec2 prevSize = (iPreviousCursor.z > 0.0 && iPreviousCursor.w > 0.0) ? iPreviousCursor.zw : curSize;

    // Skip drawing when a program hides the cursor (\e[?25l) or when neither
    // cursor coordinate is positive (for example, at (0, 0))
    if (iCursorVisible != 0 && (iCurrentCursor.x > 0.0 || iCurrentCursor.y > 0.0)) {
        vec2 endCenter = iCurrentCursor.xy + vec2(curSize.x, -curSize.y) * 0.5;
        vec2 halfSize = curSize * 0.5;
        
        vec2 cursorPos = endCenter;
        float scaleX = 1.0;
        float scaleY = 1.0;

        float elapsed = iTime - iTimeCursorChange;
        bool isMoving = (elapsed >= 0.0 && elapsed <= DURATION && (iPreviousCursor.x > 0.0 || iPreviousCursor.y > 0.0));
        
        if (isMoving) {
            float t = elapsed / DURATION;
            vec2 startCenter = iPreviousCursor.xy + vec2(prevSize.x, -prevSize.y) * 0.5;
            
            float moveX = 1.0 - pow(1.0 - t, 2.5);
            cursorPos = mix(startCenter, endCenter, moveX);
            
            float phase = t * BOUNCES * 3.14159265;
            float bounceWave = abs(sin(phase));
            float damping = exp(-DECAY * t);
            
            float deform = cos(2.0 * phase) * SQUASH_AMOUNT * damping;
            scaleY = 1.0 + deform;
            scaleX = 1.0 / scaleY;
            
            float squashOffset = (1.0 - scaleY) * halfSize.y;
            cursorPos.y += bounceWave * damping * JUMP_HEIGHT - max(0.0, squashOffset);
        }
        
        vec2 animatedHalfSize = halfSize * vec2(scaleX, scaleY);
        float maxRadius = min(CORNER_RADIUS, min(animatedHalfSize.x, animatedHalfSize.y));
        
        float dist = sdRoundedBox(fragCoord - cursorPos, animatedHalfSize, maxRadius);
        
        float pulse = isMoving ? 0.0 : (0.5 - 0.5 * cos(iTime * PULSE_SPEED));
        vec3 activeCursorColor = mix(COLOR_A, COLOR_B, pulse);
        
        // 1. Add a subtle glow outside the rectangle
        if (dist > 0.0 && dist < GLOW_RADIUS) {
            float glowFalloff = exp(-dist * (3.5 / GLOW_RADIUS));
            float dynamicGlow = GLOW_INTENSITY * mix(1.0, 0.55, pulse);
            termColor.rgb += activeCursorColor * glowFalloff * dynamicGlow;
        }
        
        // 2. Draw the rectangle and darken detected text for contrast
        float alpha = 1.0 - smoothstep(-0.75, 0.75, dist);
        if (alpha > 0.0) {
            float luma = max(dot(termColor.rgb, vec3(0.299, 0.587, 0.114)), termColor.b * 0.65);
            float textMask = smoothstep(TEXT_THRESH_LOW, TEXT_THRESH_HIGH, luma);
            vec3 finalPixel = mix(activeCursorColor, TEXT_INVERT, textMask);
            
            termColor.rgb = mix(termColor.rgb, finalPixel, alpha);
        }
    }

    fragColor = termColor;
}

