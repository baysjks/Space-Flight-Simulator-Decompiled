Shader "SFS/Alpha Blended"
{
    Properties
    {
        [PerRendererData] _MainTex ("Sprite Texture", 2D) = "white" {}
        _Color ("Tint Color", Color) = (1,1,1,1)
    }

    SubShader
    {
        Tags 
        { 
            "Queue"="Transparent" 
            "IgnoreProjector"="True" 
            "RenderType"="Transparent" 
            "PreviewType"="Plane"
            "CanUseSpriteAtlas"="True"
        }

        Cull Off
        Lighting Off
        ZWrite Off
        ZTest Always // Draws smoothly over other scene layers without depth restrictions
        Blend One OneMinusSrcAlpha // Matches the premultiplied alpha layout from lines 2-3

        Pass
        {
            Name "Default"
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0

            #include "UnityCG.cginc"

            struct appdata_t
            {
                float4 vertex   : POSITION;
                float4 color    : COLOR;
                float2 texcoord : TEXCOORD0;
            };

            struct v2f
            {
                float4 vertex   : SV_POSITION;
                fixed4 color    : COLOR;       // v1
                float2 texcoord : TEXCOORD0;   // v2
            };

            sampler2D _MainTex;
            float4 _MainTex_ST;

            v2f vert(appdata_t v)
            {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex);
                o.texcoord = TRANSFORM_TEX(v.texcoord, _MainTex);
                o.color = v.color;
                return o;
            }

            fixed4 frag(v2f i) : SV_Target
            {
                // Sample main texture (Line 0)
                float4 texCol = tex2D(_MainTex, i.texcoord);

                // Multiply texture by vertex color tint (Line 1)
                float4 workingColor = texCol * i.color;

                // Output using premultiplied alpha rendering operations (Lines 2-3)
                fixed4 finalOutput;
                finalOutput.rgb = workingColor.rgb * workingColor.a;
                finalOutput.a = workingColor.a;

                return finalOutput;
            }
            ENDHLSL
        }
    }
    Fallback Off
}