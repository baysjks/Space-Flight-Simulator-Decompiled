using System;
using SFS.WorldBase;
using UnityEngine;

namespace SFS.World
{
    public class FrontClouds : MonoBehaviour
    {
        public static FrontClouds Create(Planet planet, Transform parent, Transform cloudsPrefab, Material material)
        {
            // FIX: Set worldPositionStays to false to stop Unity from back-calculating broken local space parameters
            Transform obj = UnityEngine.Object.Instantiate(cloudsPrefab.transform, parent, worldPositionStays: false);
            
            obj.name = planet.codeName + " Front Clouds";
            
            // Explicitly guard against missing data parameters before mutating coordinates
            float posZ = (planet.data?.frontClouds != null) ? planet.data.frontClouds.positionZ : 0f;
            
            // Safely assign local coordinates explicitly
            obj.localPosition = Vector3.forward * posZ;
            obj.transform.localScale = Vector3.one;
            obj.transform.localRotation = Quaternion.identity;

            MeshRenderer component = obj.GetComponent<MeshRenderer>();
            component.material = material;
            component.sortingLayerName = "Default";
            component.sortingOrder = 200;
            
            obj.GetComponent<MeshFilter>().sharedMesh = CreateMesh(planet);
            
            return obj.gameObject.AddComponent<FrontClouds>();
        }

        private static Mesh CreateMesh(Planet planet)
        {
            // Safe fallback value checks to ensure mesh radius calculations don't drop to 0 or hit NaN
            float heightFactor = (planet.data?.frontClouds != null) ? planet.data.frontClouds.height : 0f;
            float num = (float)(planet.Radius + (double)heightFactor);
            
            if (num <= 0f) num = 1f; // Failsafe radius ceiling

            Vector3[] array = new Vector3[502];
            Vector2[] array2 = new Vector2[502];
            
            for (int i = 0; i <= 501; i++)
            {
                float f = (float)i * -MathF.PI * 2f / 501f;
                Vector2 vector = new Vector2(Mathf.Cos(f), Mathf.Sin(f));
                
                array[i] = vector * num;
                array2[i] = vector * 0.5f + Vector2.one * 0.5f;
            }
            
            int[] array3 = new int[1500];
            for (int j = 0; j < 500; j++)
            {
                int num2 = j * 3;
                array3[num2] = 0;
                array3[num2 + 1] = j + 1;
                array3[num2 + 2] = j + 2;
            }
            
            Mesh mesh = new Mesh();
            mesh.vertices = array;
            mesh.uv = array2;
            mesh.triangles = array3;
            mesh.RecalculateBounds();
            mesh.name = planet.name + " Front Clouds Mesh";
            
            return mesh;
        }

        public void SetLayer(string layer)
        {
            int layerId = LayerMask.NameToLayer(layer);
            if (layerId != -1)
            {
                base.gameObject.layer = layerId;
            }
        }
    }
}