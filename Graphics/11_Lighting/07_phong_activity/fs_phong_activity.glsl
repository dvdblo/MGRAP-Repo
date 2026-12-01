#version 300 es
precision highp float;

in vec3 v_normal;
in vec3 v_surfaceToLight;
in vec3 v_surfaceToView;

// Scene uniforms (from Light3D)
uniform vec4 u_ambientLight;
uniform vec4 u_diffuseLight;
uniform vec4 u_specularLight;

// Model uniforms (material of the object)
uniform vec4 u_ambientColor;
uniform vec4 u_diffuseColor;
uniform vec4 u_specularColor;
uniform float u_shininess;

out vec4 outColor;

void main() {
    // v_normal must be normalized because the GPU interpolates the
    // per-vertex value for every fragment.
    vec3 normal = normalize(v_normal);

    // Normalize the direction vectors the same way.
    vec3 surfToLightDirection = normalize(v_surfaceToLight);
    vec3 surfToViewDirection = normalize(v_surfaceToView);

    // ------------------------------------------------------------------
    // TODO 1: Ambient term
    //         The light contribution that reaches the surface no matter
    //         its orientation. Combines the material colors with the
    //         light.
    vec4 ambientColor = u_ambientLight * u_ambientColor;  // PLACEHOLDER: replace me

    // TODO 2: Diffuse term (Lambert's law)
    //         The light absorbed and re-emitted by the surface, based on
    //         how directly the normal faces the light. A surface facing
    //         away from the light contributes nothing (negative values
    //         are not physical).

    float diffuse = max(dot(normal, surfToLightDirection), 0.0);
    vec4 diffuseColor = diffuse * u_diffuseColor * u_diffuseLight;  // PLACEHOLDER: replace me

    // TODO 3: Reflection vector
    vec3 reflectionVector = reflect(-surfToLightDirection, normal);

    // TODO 4: Specular term (Blinn-Phong)
    float specular = 0.0;

    float viewDot = max(dot(normal, surfToViewDirection), 0.0);

    // The specular highlight is only visible when the surface
    // receives light and faces the camera.
    if (diffuse > 0.0 && viewDot > 0.0) {

        vec3 halfVector = surfToLightDirection + surfToViewDirection;

        float halfVectorLength = length(halfVector);

        // Avoid normalizing a zero-length vector.
        if (halfVectorLength > 0.0001) {

            halfVector = halfVector / halfVectorLength;

            float specularDot = max(dot(normal, halfVector), 0.0);

            // Adjust the shininess range for a more visible effect.
            float shininess = max(u_shininess, 1.0) * 0.1;

            specular = pow(specularDot, shininess);
        }
    }

    vec4 specularColor = specular * u_specularColor * u_specularLight;

    // TODO 5: Final color
    // Combine ambient, diffuse and specular contributions.
    outColor = diffuseColor + specularColor + ambientColor;
}
