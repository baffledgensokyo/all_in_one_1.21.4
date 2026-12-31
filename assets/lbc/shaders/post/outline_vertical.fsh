#version 330
#extension GL_ARB_separate_shader_objects : require

uniform sampler2D InSampler;
layout(std140) uniform SamplerInfo {
    vec2 OutSize;
    vec2 InSize;
};
layout(location = 0) in vec2 texCoord;
layout(location = 0) out vec4 fragColor;

void main() {
    vec4 center = texture(InSampler, texCoord);
    // All four reserved corners must receive the Sun flag for either Y convention.
    if (gl_FragCoord.x >= OutSize.x - 2.0 &&
        (gl_FragCoord.y < 1.0 || gl_FragCoord.y >= OutSize.y - 1.0)) {
        ivec2 size = textureSize(InSampler, 0);
        for (int x = 1; x <= 2; x++) for (int y = 0; y < 2; y++) {
            ivec2 pos = ivec2(size.x - x, y == 0 ? 0 : size.y - 1);
            ivec4 tag = ivec4(round(texelFetch(InSampler, pos, 0) * 255.0));
            if (all(equal(tag, ivec4(83, 85, 78, 0)))) {
                fragColor = vec4(83.0 / 255.0, 85.0 / 255.0, 78.0 / 255.0, 1.0);
                return;
            }
        }
    }

    if (center.a == 0.0) {
        fragColor = vec4(0.0);
        return;
    }

    // For a nonzero center the neighborhood is flat only if all five
    // rows are uniform and have the same coverage. A zero row center always
    // differs; the reserved 160 marker can never match a real coverage byte.
    vec4 rows = vec4(
        textureLodOffset(InSampler, texCoord, 0.0, ivec2(0, -2)).a,
        textureLodOffset(InSampler, texCoord, 0.0, ivec2(0, -1)).a,
        textureLodOffset(InSampler, texCoord, 0.0, ivec2(0,  1)).a,
        textureLodOffset(InSampler, texCoord, 0.0, ivec2(0,  2)).a
    );
    bool edge = abs(center.a - 160.0 / 255.0) < 0.001 || any(notEqual(rows, vec4(center.a)));
    fragColor = vec4(center.rgb, edge ? 1.0 : center.a * 0.3);
}
