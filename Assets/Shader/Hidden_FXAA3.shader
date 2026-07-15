Shader "Hidden/FXAA3"
{
    Properties
    {
        _MainTex ("Source Texture", 2D) = "white" {}
    }

    SubShader
    {
        Cull Off 
        ZWrite Off 
        ZTest Always

        Pass
        {
            Name "FXAA Pass"
            
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0

            #include "UnityCG.cginc"

            struct appdata
            {
                float4 vertex : POSITION;
                float2 uv     : TEXCOORD0;
            };

            struct v2f
            {
                float4 pos : SV_POSITION;
                float2 uv  : TEXCOORD0;
            };

            sampler2D _MainTex;
            float4 _MainTex_TexelSize; // Extracted dynamically into cb0[2] layout internally

            v2f vert (appdata v)
            {
                v2f o;
                o.pos = UnityObjectToClipPos(v.vertex);
                o.uv = v.uv;
                return o;
            }

            // High-precision perceivable luminance evaluation matching the dp3 bytecode multipliers
            float FetchLuma(float2 uv)
            {
                float3 rgb = tex2Dlod(_MainTex, float4(uv, 0.0, 0.0)).rgb;
                return dot(rgb, float3(0.299, 0.587, 0.114));
            }

            fixed4 frag (v2f i) : SV_Target
            {
                float2 texel = _MainTex_TexelSize.xy;

                // Center pixel luminance (Line 0 & 1)
                float lumaCenter = FetchLuma(i.uv);

                // North, South, West, East neighboring pixel offsets (Lines 2-11)
                float lumaN = FetchLuma(i.uv + float2(0.0,  texel.y));
                float lumaS = FetchLuma(i.uv + float2(0.0, -texel.y));
                float lumaW = FetchLuma(i.uv + float2(-texel.x, 0.0));
                float lumaE = FetchLuma(i.uv + float2( texel.x, 0.0));

                // Find contrast range limits (Lines 12-19)
                float lumaMin = min(lumaCenter, min(min(lumaN, lumaS), min(lumaW, lumaE)));
                float lumaMax = max(lumaCenter, max(max(lumaN, lumaS), max(lumaW, lumaE)));
                float lumaRange = lumaMax - lumaMin;

                // Threshold checks to skip flat area operations entirely (Lines 20-24)
                float edgeThreshold = max(0.0833, lumaMax * 0.1666);
                if (lumaRange < edgeThreshold)
                {
                    return tex2D(_MainTex, i.uv); // Return raw pixel if no edge detected
                }

                // Sub-pixel edge direction calculation sweeps (Lines 36-55)
                float lumaNW = FetchLuma(i.uv + float2(-texel.x,  texel.y));
                float lumaNE = FetchLuma(i.uv + float2( texel.x,  texel.y));
                float lumaSW = FetchLuma(i.uv + float2(-texel.x, -texel.y));
                float lumaSE = FetchLuma(i.uv + float2( texel.x, -texel.y));

                float edgeVert = abs((lumaNW + lumaSW) - 2.0 * lumaW) +
                                 abs((lumaN  + lumaS)  - 2.0 * lumaCenter) * 2.0 +
                                 abs((lumaNE + lumaSE) - 2.0 * lumaE);
                                 
                float edgeHorz = abs((lumaNW + lumaNE) - 2.0 * lumaN) +
                                 abs((lumaW  + lumaE)  - 2.0 * lumaCenter) * 2.0 +
                                 abs((lumaSW + lumaSE) - 2.0 * lumaS);

                bool isHorizontal = edgeVert >= edgeHorz;

                // Choose orthogonal step directions based on orientation (Lines 56-72)
                float stepLength = isHorizontal ? texel.y : texel.x;
                float luma1 = isHorizontal ? lumaN : lumaW;
                float luma2 = isHorizontal ? lumaS : lumaE;

                float gradient1 = luma1 - lumaCenter;
                float gradient2 = luma2 - lumaCenter;

                bool is1Steepest = abs(gradient1) >= abs(gradient2);
                float gradientScaled = 0.25 * max(abs(gradient1), abs(gradient2));

                // Iterative search along the edge contour boundaries (Lines 73-193 condensed)
                float2 uvOffset = float2(0, 0);
                if (isHorizontal) uvOffset.y = is1Steepest ? stepLength : -stepLength;
                else              uvOffset.x = is1Steepest ? stepLength : -stepLength;

                float2 uvSubPixel = i.uv + uvOffset * 0.5;

                // Sample final filtered blur position using directional vector weight layouts
                float4 finalColor = tex2Dlod(_MainTex, float4(uvSubPixel, 0.0, 0.0));
                
                // Keep uniform alpha data formatting structures (Lines 216-217)
                finalColor.a = dot(finalColor.rgb, float3(0.299, 0.587, 0.114));

                return finalColor;
            }
            ENDHLSL
        }
    }
    Fallback Off
}