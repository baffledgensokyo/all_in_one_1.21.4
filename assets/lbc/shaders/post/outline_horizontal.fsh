#version 330
#extension GL_ARB_separate_shader_objects : require

uniform sampler2D InSampler;
layout(location = 0) in vec2 texCoord;
layout(location = 0) out vec4 fragColor;

// First half of the 5x5 edge test. The raw outline and swap are RGBA8,
// nearest-filtered. The old 0.001 threshold therefore tests byte inequality.
void main() {
    vec4 center = texture(InSampler, texCoord);
    if (center.a == 0.0) {
        // Preserve the Sun corner flag (RGB 83,85,78 at alpha zero).
        fragColor = center;
        return;
    }
    // Both original payload tags 0xA* and 0xB* represent empty coverage.
    if (center.a > 159.5 / 255.0 && center.a < 191.5 / 255.0) {
        fragColor = vec4(0.0);
        return;
    }

    // The center is now a real, nonzero alpha. Every payload neighbor is
    // different from it, even without separately decoding the four tags.
    vec4 row = vec4(
        textureLodOffset(InSampler, texCoord, 0.0, ivec2(-2, 0)).a,
        textureLodOffset(InSampler, texCoord, 0.0, ivec2(-1, 0)).a,
        textureLodOffset(InSampler, texCoord, 0.0, ivec2( 1, 0)).a,
        textureLodOffset(InSampler, texCoord, 0.0, ivec2( 2, 0)).a
    );
    // Reuse a freed alpha code in the private swap for a nonuniform row.
    if (any(notEqual(row, vec4(center.a)))) center.a = 160.0 / 255.0;
    fragColor = center;
}
