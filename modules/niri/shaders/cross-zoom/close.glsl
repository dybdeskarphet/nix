// Adapted from gl-transitions "CrossZoom" by rectalogic / gre (MIT License)

const float MAX_STRENGTH = 0.25;
const float PI = 3.141592653589793;

float cz_ign(vec2 p) {
    return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715))));
}

vec4 cz_sample(vec2 uv) {
    vec3 tc = niri_geo_to_tex * vec3(uv, 1.0);
    if (tc.x < 0.0 || tc.x > 1.0 || tc.y < 0.0 || tc.y > 1.0) {
        return vec4(0.0);
    }
    return texture2D(niri_tex, tc.st);
}

vec4 close_color(vec3 coords_geo, vec3 size_geo) {
    float p = niri_clamped_progress;
    vec2 uv = coords_geo.xy;
    float alpha = 1.0 - smoothstep(0.20, 1.0, p);

    float blur = MAX_STRENGTH * 0.5 * (1.0 - cos(PI * p));
    if (blur <= 0.001) {
        return cz_sample(uv) * alpha;
    }

    vec2 to_center = vec2(0.5) - uv;
    float offset = cz_ign(floor(uv * size_geo.xy));

    vec4 acc = vec4(0.0);
    float total = 0.0;
    for (int i = 0; i < 24; i++) {
        float percent = (float(i) + offset) / 24.0;
        float weight = 4.0 * (percent - percent * percent);
        acc += cz_sample(uv + to_center * percent * blur) * weight;
        total += weight;
    }

    return (acc / total) * alpha;
}
