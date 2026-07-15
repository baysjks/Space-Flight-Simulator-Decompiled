Shader "UI/TranslucentImage" {
    Properties {
        [PerRendererData] _MainTex ("Sprite Texture", 2D) = "white" {}
        [HideInInspector] _BlurTex ("Blur Texture", 2D) = "gray" {}
        _Vibrancy ("Vibrancy", Float) = 1
        _Brightness ("Brightness", Float) = 0
        _Flatten ("Flatten", Float) = 0
        
        _StencilComp ("Stencil Comparison", Float) = 8
        _Stencil ("Stencil ID", Float) = 0
        _StencilOp ("Stencil Operation", Float) = 0
        _StencilWriteMask ("Stencil Write Mask", Float) = 255
        _StencilReadMask ("Stencil Read Mask", Float) = 255

        _ColorMask ("Color Mask", Float) = 15
        [Toggle(UNITY_UI_ALPHACLIP)] _UseUIAlphaClip ("Use Alpha Clip", Float) = 0
    }

    SubShader {
        Tags { 
            "Queue"="Transparent" 
            "IgnoreProjector"="True" 
            "RenderType"="Transparent" 
            "PreviewType"="Plane"
            "CanUseSpriteAtlas"="True"
        }
        
        Stencil {
            Ref [_Stencil]
            Comp [_StencilComp]
            Pass [_StencilOp]
            ReadMask [_StencilReadMask]
            WriteMask [_StencilWriteMask]
        }

        Cull Off
        Lighting Off
        ZWrite Off
        ZTest [unity_GUIZTestMode]

        // --- KEY FIX FOR BLACK EDGES ---
        // Changed to allow for proper multiplicative alpha blending 
        // to handle translucent corners correctly.
        Blend SrcAlpha OneMinusSrcAlpha
        // ------------------------------

        ColorMask [_ColorMask]

        Pass {
            Name "Default"
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0

            #include "UnityCG.cginc"
            #include "UnityUI.cginc"

            #pragma multi_compile_local _ UNITY_UI_ALPHACLIP

            struct appdata_t {
                float4 vertex   : POSITION;
                float4 color    : COLOR;
                float2 texcoord : TEXCOORD0;
            };

            struct v2f {
                float4 vertex   : SV_POSITION;
                fixed4 color    : COLOR;
                float2 texcoord : TEXCOORD0;
                float4 screenPos : TEXCOORD1;
            };

            sampler2D _MainTex;
            sampler2D _BlurTex;
            fixed4 _Color;
            float4 _MainTex_ST;
            
            half _Vibrancy;
            half _Brightness;
            half _Flatten;

            v2f vert(appdata_t v) {
                v2f OUT;
                OUT.vertex = UnityObjectToClipPos(v.vertex);
                OUT.texcoord = TRANSFORM_TEX(v.texcoord, _MainTex);
                OUT.screenPos = ComputeScreenPos(OUT.vertex);
                OUT.color = v.color;
                return OUT;
            }

            fixed4 frag(v2f IN) : SV_Target {
                // Sample textures
                half4 spriteCol = tex2D(_MainTex, IN.texcoord);
                float2 screenUV = IN.screenPos.xy / IN.screenPos.w;
                half4 blurCol = tex2D(_BlurTex, screenUV);

                // --- Processing (unchanged) ---
                half3 flatBlur = lerp(blurCol.rgb, half3(0.5, 0.5, 0.5), _Flatten);
                half luma = dot(flatBlur, half3(0.299, 0.587, 0.114));
                half3 vibrantBlur = lerp(half3(luma, luma, luma), flatBlur, _Vibrancy);
                vibrantBlur += _Brightness;

                // Combine processed background blur with the front sprite element tint color
                half4 finalColor;
                finalColor.rgb = lerp(vibrantBlur, spriteCol.rgb * IN.color.rgb, spriteCol.a * IN.color.a);
                
                // Final output uses the UI element's alpha for translucent corners
                finalColor.a = spriteCol.a * IN.color.a; 

                #ifdef UNITY_UI_ALPHACLIP
                    clip(finalColor.a - 0.001);
                #endif

                return finalColor;
            }
            ENDCG
        }
    }
}