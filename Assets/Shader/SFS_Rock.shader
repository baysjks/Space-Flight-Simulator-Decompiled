Shader "SFS/Rock"
{
    Properties
    {
        _MainTex ("Base Albedo (t0)", 2D) = "white" {}
        _NormalMap ("Dual Normal Map (t1)", 2D) = "bump" {}
        _DetailNoise ("Roughness Noise (t2)", 2D) = "white" {}
        _PerturbTex ("Perturbation Map (t3)", 2D) = "white" {}
        _LookupTex ("Lighting Lookup Table (t4)", 2D) = "white" {}
    }

    SubShader
    {
        Tags { "Queue"="Transparent" "IgnoreProjector"="True" "RenderType"="Transparent" }
        
        // Matches Assembly line 28-29: premultiplied layout composition
        Blend One OneMinusSrcAlpha
        Cull Off
        ZWrite On

        Pass
        {
            Name "Default"

            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 4.0
            #include "UnityCG.cginc"

            struct appdata
            {
                float4 vertex   : POSITION;
                float4 texcoord : TEXCOORD0;
                float4 texcoord1: TEXCOORD1;
            };

            struct v2f
            {
                float4 pos         : SV_POSITION;
                float1 explicitDepth: TEXCOORD0;
                float2 uvMain      : TEXCOORD1;
                float2 uvNormalA   : TEXCOORD3;
                float2 uvNormalB   : TEXCOORD4;
                float3 rockParams  : TEXCOORD5;
            };

            sampler2D _MainTex;
            sampler2D _NormalMap;
            sampler2D _DetailNoise;
            sampler2D _PerturbTex;
            sampler2D _LookupTex;

            // Constant buffer offsets
            float4 cb0_2; // z: Minimum Ambient Light Factor
            float4 cb0_3; // xyz: Light Direction Vector
            float4 cb0_4; // x: LUT Scale Factor

            v2f vert (appdata v)
            {
                v2f o;
                o.pos = UnityObjectToClipPos(v.vertex);
                o.uvMain = v.texcoord.xy;
                
                // Native mesh vertex coordinate streaming layouts
                o.uvNormalA = v.texcoord.zw;
                o.uvNormalB = v.texcoord1.xy;
                o.rockParams = float3(v.texcoord1.zw, v.vertex.z);
                
                // Track explicitly requested hardware interpolation depth values
                o.explicitDepth = o.pos.z / o.pos.w;
                return o;
            }

            void frag (
                v2f i,
                out float4 outColor : SV_Target,
                out float  outDepth : SV_Depth
            )
            {
                // Lines 0-7: Coordinate perturbation math engine
                float2 noiseUV = float2(i.rockParams.z, i.rockParams.x);
                float4 packedNoise = tex2D(_DetailNoise, noiseUV);
                
                float unpackRoughness = packedNoise.x * 2.0 - 1.0;
                float scaleWidth = packedNoise.y * 12.0;
                float distortedU = (-unpackRoughness * 10.0 + i.rockParams.y) / scaleWidth;

                // Lines 8-13: Mask generation using lookup maps
                float2 perturbUV = float2(distortedU + 1.0, distortedU);
                float4 perturbMap = tex2D(_PerturbTex, perturbUV);
                
                float lookupCoordU = perturbMap.x * cb0_4.x;
                float4 lookupLight = tex2D(_LookupTex, float2(lookupCoordU, 0.0));
                
                float inverseMask = 1.0 - (distortedU + 1.0);
                float3 baseLightingLayer = (distortedU + 1.0) * lookupLight.xyz;

                // Lines 14-18: First Macro Normal Map Pass & Dot Product
                float4 macroNormalRaw = tex2D(_NormalMap, i.uvNormalB);
                float3 macroNormal = macroNormalRaw.xyz * 2.0 - 1.0;
                float NdotL = dot(macroNormal, cb0_3.xyz);
                
                float lightAttenInverse = 1.0 - cb0_2.z;
                float macroLighting = NdotL * lightAttenInverse + cb0_2.z;

                // Lines 19-24: Second Micro Normal Map Pass & Surface Attenuation
                float4 microNormalRaw = tex2D(_NormalMap, i.uvNormalA);
                float2 microNormal = microNormalRaw.xy * 2.0 - 1.0;
                
                float shadowX = -microNormal.x * 0.5 + 1.0;
                float shadowY = microNormal.y * 0.3 + 1.0;
                float microAttenuation = shadowY * shadowX;

                // Combine macro shading and micro details
                macroLighting *= microAttenuation;

                // Lines 25-27: Layer Mixing
                float4 albedo = tex2D(_MainTex, i.uvMain);
                float3 finalLitAlbedo = macroLighting * albedo.xyz;
                float3 compositeRGB = finalLitAlbedo * inverseMask + baseLightingLayer;

                // Lines 28-31: Hardware Premultiplied Output Composition
                outColor.xyz = albedo.w * compositeRGB;
                outColor.w = albedo.w;
                outDepth = i.explicitDepth;
            }
            ENDCG
        }
    }
    Fallback Off
}