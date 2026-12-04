// Adapted from gl-transitions "CrossZoom" by rectalogic / gre (MIT License)

const float MAX_STRENGTH = 0.12;
const float PI = 3.141592653589793;

float cz_ign(vec2 p) {
    return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715))));
}

vec4 cz_sample_tc(vec2 tc) {
    if (tc.x < 0.0 || tc.x > 1.0 || tc.y < 0.0 || tc.y > 1.0) {
        return vec4(0.0);
    }
    return texture2D(niri_tex, tc);
}

vec4 close_color(vec3 coords_geo, vec3 size_geo) {
    float p = niri_clamped_progress;
    vec2 uv = coords_geo.xy;
    float alpha = 1.0 - smoothstep(0.20, 1.0, p);

    vec2 tc_start = (niri_geo_to_tex * vec3(uv, 1.0)).xy;
    float blur = MAX_STRENGTH * 0.5 * (1.0 - cos(PI * p));
    if (blur <= 0.001) {
        return cz_sample_tc(tc_start) * alpha;
    }

    vec2 to_center = vec2(0.5) - uv;
    vec2 tc_end = (niri_geo_to_tex * vec3(uv + to_center * blur, 1.0)).xy;

    if (max(tc_start.x, tc_end.x) < 0.0 || min(tc_start.x, tc_end.x) > 1.0 ||
        max(tc_start.y, tc_end.y) < 0.0 || min(tc_start.y, tc_end.y) > 1.0) {
        return vec4(0.0);
    }

    vec2 tc_delta = tc_end - tc_start;
    float offset = cz_ign(floor(uv * size_geo.xy));

    vec4 acc = vec4(0.0);
    float total = 0.0;
    for (int i = 0; i < 14; i++) {
        float percent = (float(i) + offset) / 14.0;
        float weight = 4.0 * (percent - percent * percent);
        acc += cz_sample_tc(tc_start + tc_delta * percent) * weight;
        total += weight;
    }

    return (acc / total) * alpha;
}
