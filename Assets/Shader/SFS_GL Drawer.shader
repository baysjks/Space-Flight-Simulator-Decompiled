Shader "SFS/GL Drawer"
{
    Properties
    {
        // Vector array buffers are usually bound globally via script routines 
        // during runtime rendering execution for direct GL drawing passes.
    }

    SubShader
    {
        Tags { "RenderType"="Opaque" "Queue"="Geometry" }
        LOD 100

        Pass
        {
            Blend Off
            Cull Off
            ZWrite On

            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "UnityCG.cginc"

            struct appdata
            {
                float3 vertex : POSITION;  // v0
                float3 color  : COLOR;     // v1
            };

            struct v2f
            {
                float4 pos   : SV_POSITION; // o0
                float3 color : TEXCOORD0;   // o1
            };

            // Reconstructed Constant Buffers matching registry sizes
            cbuffer cb0
            {
                float4x4 _CustomObjectToWorld; // cb0[0] to cb0[3]
            }

            cbuffer cb1
            {
                // Pad to skip indices 0-16
                float4 _Padding[17];
                float4x4 _CustomWorldToClip;   // cb1[17] to cb1[20]
            }

            v2f vert (appdata v)
            {
                v2f o;

                // Assembly Lines 0-3: Object to World Space Transformation
                // Direct multiplication mapping handling explicit translation components
                float4 worldPos;
                worldPos  = _CustomObjectToWorld[0] * v.vertex.x;
                worldPos += _CustomObjectToWorld[1] * v.vertex.y;
                worldPos += _CustomObjectToWorld[2] * v.vertex.z;
                worldPos += _CustomObjectToWorld[3]; // Translation component

                // Assembly Lines 4-7: World to Homogeneous Clip Space Transformation
                float4 clipPos;
                clipPos  = _CustomWorldToClip[0] * worldPos.x;
                clipPos += _CustomWorldToClip[1] * worldPos.y;
                clipPos += _CustomWorldToClip[2] * worldPos.z;
                clipPos += _CustomWorldToClip[3] * worldPos.w;

                o.pos = clipPos;

                // Assembly Line 8: Direct data pass-through
                o.color = v.color;

                return o;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                // Returning structural raw input color data 
                return fixed4(i.color, 1.0);
            }
            ENDCG
        }
    }
}