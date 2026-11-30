vec4 animation(vec2 uv) {
  float vis = umbriel_direction > 0.0 ? umbriel_clamped_progress : 1.0 - umbriel_clamped_progress;
  // Grow evenly from just under the top edge, where the bar sits, and fade in.
  // Both axes scale together, so the surface never folds.
  vec2 origin = vec2(0.5, 0.0);
  float scale = mix(0.94, 1.0, vis);
  float drop = (1.0 - vis) * 0.04;
  vec2 at = (uv - origin - vec2(0.0, -drop)) / scale + origin;
  float inside = step(0.0, at.y) * step(at.y, 1.0) * step(0.0, at.x) * step(at.x, 1.0);
  return umbriel_sample(at) * inside * smoothstep(0.0, 0.7, vis);
}
