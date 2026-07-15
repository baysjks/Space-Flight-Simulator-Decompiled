using UnityEngine;

[ExecuteInEditMode]
public class PlanetCenterAnchor : MonoBehaviour
{
    [Tooltip("Assign your planet's main core transform here")]
    public Transform planetCenterObject;

    void Update()
    {
        if (planetCenterObject != null)
        {
            // Send the true, absolute position of the planet center directly to all shaders
            Shader.SetGlobalVector("_AbsolutePlanetCenter", planetCenterObject.position);
        }
        else
        {
            // Fallback to origin if nothing is assigned
            Shader.SetGlobalVector("_AbsolutePlanetCenter", Vector4.zero);
        }
    }
}