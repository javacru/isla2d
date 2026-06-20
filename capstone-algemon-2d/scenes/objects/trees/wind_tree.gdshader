/* 
 * =========================================================================
 *  2D Tree/Foliage Wind Sway Shader
 * =========================================================================
 *  Credits: 
 *  - Base math for the 2D wind bend adapted from GodotShaders.com templates.
 *  - Classic sine/dot hash function from standard WebGL/Book of Shaders snippets.
 * 
 *  My Modifications:
 *  - Changed how the wind direction works. Instead of using a single global 
 *    uniform that makes all trees copy each other, I modified the vertex 
 *    function to use MODEL_MATRIX. 
 *  - This pulls each tree's unique world coordinates to generate an instance 
 *    seed, making every tree sway in a random direction completely on its own.
 * =========================================================================
 */
shader_type canvas_item;

uniform float wind_strength = 4;
uniform float wind_speed = 1.5;
uniform float wind_direction = 1.0;
uniform float sway_start = 0.9;
uniform float leaf_extra = 0.0;

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void vertex() {
    vec2 pos = VERTEX;
    /* 
     * WHAT IS MODEL_MATRIX & WHY IT'S IMPORTANT:
     * MODEL_MATRIX contains the global transform (position, rotation, scale) of this specific tree.
     * By multiplying it with a zero vector, we extract the exact (X, Y) world coordinates of where 
     * this tree is placed in the level. 
     *
     * Source / Discovery: 
     * I learned this technique from the official Godot Engine documentation 
     * (docs.godotengine.org) under the Shading Reference guides for CanvasItems.
     *
     * Why it matters for our project:
     * Without it, every tree in the game would read the exact same time data 
     * and sway in perfect unison like a robot dance team. Using MODEL_MATRIX gives each tree a unique 
     * location-based seed, making them bend and sway independently for a natural environment effect.
     */
    // Use the tree's world position as a unique seed per instance
    vec2 world_pos = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xy;
    float instance_rand = hash(floor(world_pos / 16.0));

    // Random direction per tree: maps 0-1 to either -1 or +1 range
    float rand_dir = (instance_rand - 0.5) * 2.0;

    float total_height = TEXTURE_PIXEL_SIZE.y;
    float bottom = -total_height * 0.5;
    float top = total_height * 0.5;

    float norm_y = (pos.y - bottom) / (top - bottom);
    norm_y = 1.0 - clamp(norm_y, 0.0, 1.0);

    float mask = smoothstep(sway_start - 0.1, sway_start + 0.1, norm_y);
    float top_boost = clamp((norm_y - sway_start) / (1.0 - sway_start), 0.0, 1.0);
    top_boost = pow(top_boost, 1.2);

    float r = hash(floor(pos / 10.0));
    float time = TIME * wind_speed + instance_rand * 6.28; // random phase offset too
    float sway = sin(time + pos.y * 0.05) * wind_strength * mask * top_boost;
    sway += sin(time * 2.3 + r * 10.0) * leaf_extra * mask * top_boost;
    sway += sin(TIME * 1.2 + instance_rand * 6.28) * 0.5 * mask;

    // Use rand_dir instead of wind_direction uniform
    pos.x += sway * rand_dir;

    VERTEX = pos;
}