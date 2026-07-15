Shader "SFS/Part" {
    Properties {
        _Intensity ("Shade Intensity", Float) = 0
        _BaseDepth ("Base Depth Offset", Float) = 0
        _DepthMultiplier ("Depth Multiplier", Float) = 1
        _Opacity ("Burn Opacity", Float) = 0
        
        [NoScaleOffset] _ColorTexture ("Base Color Texture", 2D) = "white" {}
        [NoScaleOffset] _ShapeTexture ("Shape Mask Texture", 2D) = "white" {}
        [NoScaleOffset] _ShadowTexture ("Shadow Map Texture", 2D) = "white" {}
        [NoScaleOffset] _Offset ("Burn Distortion Map", 2D) = "black" {}
        [NoScaleOffset] _BurnMarkTex ("Burn Stripes", 2D) = "white" {}
        [NoScaleOffset] _GradientTex ("Gradient Color Map", 2D) = "white" {}
    }
    SubShader {
        Tags {
            "IGNOREPROJECTOR"="true"
            "PreviewType"="Plane"
            "QUEUE"="Transparent"
            "RenderType"="Transparent"
        }
        Pass {
            Blend One OneMinusSrcAlpha, One OneMinusSrcAlpha
            ZClip On
            Cull Off
            
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma shader_feature ETC1_EXTERNAL_ALPHA

            struct appdata
            {
                float4 vertex : POSITION;
                float4 color : COLOR;
                float3 texcoord : TEXCOORD0;
                float3 texcoord1 : TEXCOORD1;
                float3 texcoord2 : TEXCOORD2;
                float3 texcoord3 : TEXCOORD3;
                float3 texcoord4 : TEXCOORD4;
                float3 texcoord5 : TEXCOORD5;
            };

            struct v2f
            {
                float4 position : SV_POSITION;
                float4 color : COLOR;
                float3 texcoord : TEXCOORD0;
                float3 texcoord1 : TEXCOORD1;
                float3 texcoord2 : TEXCOORD2;
                float3 texcoord3 : TEXCOORD3;
                float3 texcoord4 : TEXCOORD4;
                float3 texcoord5 : TEXCOORD5;
            };

            // Global Uniforms
            float _Intensity;
            float _BaseDepth;
            float _DepthMultiplier;
            float _Opacity;

            // Texture Samplers
            sampler2D _ColorTexture;
            sampler2D _ShapeTexture;
            sampler2D _ShadowTexture;
            sampler2D _Offset;
            sampler2D _BurnMarkTex;
            sampler2D _GradientTex;

            v2f vert(appdata v)
            {
                v2f o;
                float4 worldPos;
                
                // Object to World Transformation Matrix
                worldPos = v.vertex.yyyy * unity_ObjectToWorld._m01_m11_m21_m31;
                worldPos = unity_ObjectToWorld._m00_m10_m20_m30 * v.vertex.xxxx + worldPos;
                worldPos = unity_ObjectToWorld._m02_m12_m22_m32 * v.vertex.zzzz + worldPos;
                worldPos = worldPos + unity_ObjectToWorld._m03_m13_m23_m33;
                
                // World to Projection Space Transformation Matrix
                float4 clipPos = worldPos.yyyy * unity_MatrixVP._m01_m11_m21_m31;
                clipPos = unity_MatrixVP._m00_m10_m20_m30 * worldPos.xxxx + clipPos;
                clipPos = unity_MatrixVP._m02_m12_m22_m32 * worldPos.zzzz + clipPos;
                o.position = unity_MatrixVP._m03_m13_m23_m33 * worldPos.wwww + clipPos;
                
                // Pass Data to Fragment Shader
                o.color = v.color;
                o.texcoord = v.texcoord;
                o.texcoord1 = v.texcoord1;
                o.texcoord2 = v.texcoord2;
                o.texcoord3 = v.texcoord3;
                o.texcoord4 = v.texcoord4;
                o.texcoord5 = v.texcoord5;
                return o;
            }

            struct fout
            {
                float4 sv_target : SV_Target;
                float oDepth : SV_Depth;
            };

            fout frag(v2f inp)
            {
                fout o;
                float4 colorM;
                float4 shapeM;
                float4 shadowM;
                float4 offsetM;
                float4 burnM;
                float4 gradientM;
                
                // 1. Calculate Custom Depth modification using perspective corrected UVs
                float2 uv3 = inp.texcoord3.xy / inp.texcoord3.zz;
                uv3.x = uv3.x * 2.0 - 1.0;
                float linearDepthX = 1.0 - abs(uv3.x);
                float depthFactor = uv3.y * linearDepthX;
                o.oDepth = depthFactor * _DepthMultiplier + _BaseDepth;
                
                // 2. Base Texel and Vertex Tint Processing
                float2 baseUV = inp.texcoord.xy / inp.texcoord.zz;
                colorM = tex2D(_ColorTexture, baseUV) * inp.color;
                
                // 3. Shading and Custom Shadow Pass Calculations
                float2 shapeUV = inp.texcoord1.xy / inp.texcoord1.zz;
                shapeM = tex2D(_ShapeTexture, shapeUV);
                float finalShapeIntensity = shapeM.x * 1.9;
                
                float2 shadowUV = inp.texcoord2.xy / inp.texcoord2.zz;
                shadowM = tex2D(_ShadowTexture, shadowUV);
                float invShadow = 1.0 - shadowM.x;
                float shadowFactor = -invShadow * _Intensity + 1.0;
                
                // Combined lighting accumulation map
                float finalLighting = shadowFactor * finalShapeIntensity;
                
                // 4. Perspective edge tint overlay calculations
                float edgeUV_Z = inp.texcoord5.x / inp.texcoord5.z;
                float finalTintFactor = edgeUV_Z * abs(uv3.x) + 1.0;
                
                float3 finalColor = (finalTintFactor * finalLighting) * colorM.xyz;
                float alphaChannel = colorM.w;
                
                // 5. Burn Mark Overlay Logic Block
                if (_Opacity > 0.0) 
                {
                    float2 distortionUV = float2(inp.texcoord4.z, 0.0);
                    offsetM = tex2D(_Offset, distortionUV);
                    
                    float burnDistortX = offsetM.x * 2.0 - 1.0;
                    float burnMapEvaluation = -burnDistortX * 10.0 + inp.texcoord4.y;
                    float offsetMultiplierY = offsetM.y * 12.0;
                    
                    burnMapEvaluation = burnMapEvaluation / offsetMultiplierY;
                    
                    float2 calculatedBurnUV = float2(burnMapEvaluation, burnMapEvaluation + 1.0);
                    burnM = tex2D(_BurnMarkTex, calculatedBurnUV);
                    
                    float2 gradientUV = float2(burnM.x * _Opacity, 0.0);
                    gradientM = tex2D(_GradientTex, gradientUV);
                    
                    float blendedOpacity = 1.0 - gradientM.w;
                    float3 preMultipliedGradient = gradientM.www * gradientM.xyz;
                    
                    finalColor = finalColor * blendedOpacity + preMultipliedGradient;
                }
                
                // Output color assignment maps directly to transparency settings
                o.sv_target.xyz = alphaChannel * finalColor;
                o.sv_target.w = alphaChannel;
                
                return o;
            }
            ENDCG
        }
    }
}