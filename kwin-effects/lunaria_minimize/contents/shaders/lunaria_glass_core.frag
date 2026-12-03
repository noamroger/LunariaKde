#version 140

// Lunaria "frosted glass" reveal. glass = 1: the window is a blurred,
// milky, see-through pane; glass = 0: the window as it is.
#include "colormanagement.glsl"
#include "saturation.glsl"

uniform sampler2D sampler;
uniform vec4 modulation;
uniform float glass;

in vec2 texcoord0;
out vec4 fragColor;

const int TAPS = 32;

void main()
{
    vec4 tex = texture(sampler, texcoord0);
    if (glass > 0.001) {
        // Vogel disk: evenly spread samples, radius up to 28 px
        vec2 px = 1.0 / vec2(textureSize(sampler, 0));
        float radius = 28.0 * glass;
        vec4 sum = tex;
        for (int i = 1; i < TAPS; i++) {
            float r = sqrt(float(i) / float(TAPS)) * radius;
            float a = float(i) * 2.39996323;
            sum += texture(sampler, texcoord0 + vec2(cos(a), sin(a)) * r * px);
        }
        tex = sum / float(TAPS);
        // milky white tint and see-through body (premultiplied alpha)
        float milk = 0.38 * glass;
        tex.rgb = mix(tex.rgb, vec3(tex.a), milk);
        tex *= 1.0 - 0.45 * glass;
    }
    tex = sourceEncodingToNitsInDestinationColorspace(tex);
    tex = adjustSaturation(tex);
    tex *= modulation;
    fragColor = nitsToDestinationEncoding(tex);
}
