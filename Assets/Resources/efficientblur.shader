Shader "Hidden/EfficientBlur"
{
    Properties
    {
        _MainTex ("Main Texture", 2D) = "white" {}
        _CropRegion ("Crop Region", Vector) = (0, 0, 1, 1)
    }

    SubShader
    {
        Cull Off 
        ZWrite Off 
        ZTest Always

        // ==========================================
        // PASS 0: Standard Blur / Resampling Pass
        // ==========================================
        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0

            #include "UnityCG.cginc"

            struct appdata
            {
                float4 vertex : POSITION;
                float2 uv : TEXCOORD0;
            };

            struct v2f
            {
                float4 vertex : SV_POSITION;
                float2 uv : TEXCOORD0;
            };

            sampler2D _MainTex;
            float4 _MainTex_TexelSize;
            float size;

            v2f vert (appdata v)
            {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex);
                o.uv = v.uv;
                return o;
            }

            // Standard 4-tap box filter blur calculation
            fixed4 frag (v2f i) : SV_Target
            {
                float2 res = _MainTex_TexelSize.xy * (size + 0.5);
                
                fixed4 col = 0;
                col += tex2D(_MainTex, i.uv + float2(-res.x, -res.y));
                col += tex2D(_MainTex, i.uv + float2( res.x, -res.y));
                col += tex2D(_MainTex, i.uv + float2(-res.x,  res.y));
                col += tex2D(_MainTex, i.uv + float2( res.x,  res.y));
                
                return col * 0.25;
            }
            ENDCG
        }

        // ==========================================
        // PASS 1: The Missing Initial Crop & Setup Pass
        // ==========================================
        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0

            #include "UnityCG.cginc"

            struct appdata
            {
                float4 vertex : POSITION;
                float2 uv : TEXCOORD0;
            };

            struct v2f
            {
                float4 vertex : SV_POSITION;
                float2 uv : TEXCOORD0;
            };

            sampler2D _MainTex;
            float4 _MainTex_TexelSize;
            float4 _CropRegion; // xMin, yMin, xMax, yMax passed from C#
            float size;

            v2f vert (appdata v)
            {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex);
                
                // Remap the rendering UV coordinates into the specified crop region viewport
                o.uv = lerp(_CropRegion.xy, _CropRegion.zw, v.uv);
                return o;
            }

            // Initial sampling and scaling pass
            fixed4 frag (v2f i) : SV_Target
            {
                float2 res = _MainTex_TexelSize.xy * (size + 0.5);
                
                fixed4 col = 0;
                col += tex2D(_MainTex, i.uv + float2(-res.x, -res.y));
                col += tex2D(_MainTex, i.uv + float2( res.x, -res.y));
                col += tex2D(_MainTex, i.uv + float2(-res.x,  res.y));
                col += tex2D(_MainTex, i.uv + float2( res.x,  res.y));
                
                return col * 0.25;
            }
            ENDCG
        }
    }
    Fallback Off
}