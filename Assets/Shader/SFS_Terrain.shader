Shader "SFS/Terrain" {
    Properties {
        _PlanetTexture ("Planet Text", 2D) = "white" {}
        _TextureA ("Texture A", 2D) = "white" {}
        _TextureB ("Texture B", 2D) = "white" {}
        _TextureC ("Texture C", 2D) = "white" {}
        _RepeatA ("Repeat A", Vector) = (1, 1, 1, 1)
        _RepeatB ("Repeat B", Vector) = (1, 1, 1, 1)
        _RepeatC ("Repeat C", Vector) = (1, 1, 1, 1)
        _SurfaceSize ("Texture Transition", Float) = 1
        _Min ("Min fade", Float) = 0
        _Max ("Max fade", Float) = 1
        _ShadowSize ("Transition shade", Float) = 1
        _ShadowIntensity ("Shade intensity", Float) = 1
        _OceanTex ("Ocean Tex", 2D) = "white" {}
        _NoiseTex ("Noise Tex", 2D) = "white" {}
        _Sand ("Sand", Color) = (0, 0, 0, 0)
        _Floor ("Floor", Color) = (0, 0, 0, 0)
        _Radius ("Radius", Float) = 1
        _Must ("Must", Float) = 1
        _Cannot ("Cannot", Float) = 1
        _Global ("Global", Float) = 1
        _FloorWidthM ("Floor width M", Float) = 1
        _RepeatSand ("Repeat Sand", Vector) = (1, 1, 1, 1)
        _TexSizePixels ("Tex size", Vector) = (0, 0, 0, 0)
        _Fog ("Fog", Color) = (0, 0, 0, 0)
        _RepeatShoreNoise ("Repeat Shore Noise", Vector) = (1, 1, 1, 1)
    }
    SubShader {
        Tags {
            "IGNOREPROJECTOR"="true"
            "PreviewType"="Plane"
            "QUEUE"="Transparent"
            "RenderType"="Opaque"
        }
        Pass {
            Name ""
            ZClip On
            ZWrite Off
            Cull Off
            Tags {
                "IGNOREPROJECTOR"="true"
                "PreviewType"="Plane"
                "QUEUE"="Transparent"
                "RenderType"="Opaque"
            }
            CGPROGRAM
            
            #pragma vertex vert
            #pragma fragment frag
            #pragma shader_feature ETC1_EXTERNAL_ALPHA
            
            struct appdata
            {
                float4 vertex : POSITION;
                float2 texcoord : TEXCOORD;
                float2 texcoord1 : TEXCOORD1;
                float2 texcoord2 : TEXCOORD2;
                float2 texcoord3 : TEXCOORD3;
                float2 texcoord4 : TEXCOORD4;
            };

            struct v2f
            {
                float4 position : SV_POSITION;
                float2 texcoord : TEXCOORD;
                float2 texcoord1 : TEXCOORD1;
                float2 texcoord2 : TEXCOORD2;
                float texcoord3 : TEXCOORD3;
                float2 texcoord4 : TEXCOORD4;
            };

            // Global Uniforms
            float _ShadowIntensity; 
            float4 _RepeatA; 
            float4 _RepeatB; 
            float4 _RepeatC; 
            float4 _RepeatSand; 
            float4 _RepeatShoreNoise; 
            float _SurfaceSize; 
            float _Max; 
            float _Min; 
            float _ShadowSize; 
            float4 _Sand; 
            float4 _Floor; 
            float4 _Fog; 
            float _Radius; 
            float _Must; 
            float _Cannot; 
            float _Global; 
            float _FloorWidthM; 
            float4 _TexSizePixels; 

            // Texture Samplers
            sampler2D _TextureA; 
            sampler2D _TextureB; 
            sampler2D _TextureC; 
            sampler2D _PlanetTexture; 
            sampler2D _NoiseTex; 
            sampler2D _OceanTex; 

            v2f vert(appdata v)
            {
                v2f o;
                float4 tmp0;
                float4 tmp1;
                tmp0 = v.vertex.yyyy * unity_ObjectToWorld._m01_m11_m21_m31;
                tmp0 = unity_ObjectToWorld._m00_m10_m20_m30 * v.vertex.xxxx + tmp0;
                tmp0 = unity_ObjectToWorld._m02_m12_m22_m32 * v.vertex.zzzz + tmp0;
                tmp0 = tmp0 + unity_ObjectToWorld._m03_m13_m23_m33;
                tmp1 = tmp0.yyyy * unity_MatrixVP._m01_m11_m21_m31;
                tmp1 = unity_MatrixVP._m00_m10_m20_m30 * tmp0.xxxx + tmp1;
                tmp1 = unity_MatrixVP._m02_m12_m22_m32 * tmp0.zzzz + tmp1;
                o.position = unity_MatrixVP._m03_m13_m23_m33 * tmp0.wwww + tmp1;
                o.texcoord.xy = v.texcoord.xy;
                o.texcoord1.xy = v.texcoord1.xy;
                o.texcoord2.x = v.texcoord2.x * _ShadowIntensity;
                o.texcoord2.y = v.texcoord2.y;
                o.texcoord3.x = v.texcoord3.x;
                tmp0.x = 1.0 - v.texcoord4.y;
                o.texcoord4.x = tmp0.x * v.texcoord4.x;
                o.texcoord4.y = v.texcoord4.y;
                return o;
            }

            struct fout
            {
                float4 sv_target : SV_TARGET;
            };

            fout frag(v2f inp)
            {
                fout o;
                float4 tmp0;
                float4 tmp1;
                float4 tmp2;
                float4 tmp3;
                float4 tmp4;
                float4 tmp5;
                float4 tmp6;
                tmp0.x = 1.0 - inp.texcoord.y;
                tmp0.x = inp.texcoord.x / tmp0.x;
                tmp0.zw = inp.texcoord.yy * float2(_SurfaceSize.x, _ShadowSize.x);
                tmp0.z = max(tmp0.z, _Min);
                tmp0.z = min(tmp0.z, _Max);
                tmp0.y = inp.texcoord.y;
                tmp1.xy = tmp0.xy * _RepeatA.xy;
                tmp1 = tex2D(_TextureA, tmp1.xy);
                tmp1.y = 1.0 - inp.texcoord2.y;
                tmp1.zw = tmp0.xy * _RepeatB.xy;
                tmp2 = tex2D(_TextureB, tmp1.zw);
                tmp1.z = tmp2.x * inp.texcoord2.y;
                tmp1.x = tmp1.x * tmp1.y + tmp1.z;
                tmp1.y = 1.0 - tmp0.z;
                tmp0.xy = tmp0.xy * _RepeatC.xy;
                tmp2 = tex2D(_TextureC, tmp0.xy);
                tmp0.x = tmp0.z * tmp2.x;
                tmp0.x = tmp0.x * 0.95;
                tmp0.x = tmp1.x * tmp1.y + tmp0.x;
                tmp0.y = min(tmp0.w, 1.0);
                tmp0.y = 1.0 - tmp0.y;
                tmp0.y = inp.texcoord2.x * tmp0.y + 1.0;
                tmp0.x = dot(tmp0.yy, tmp0.xx);
                tmp1 = tex2D(_PlanetTexture, inp.texcoord1.xy);
                tmp0.y = _Radius > 1.0;
                if (tmp0.y) {
                    tmp0.y = 1.0 - inp.texcoord4.y;
                    tmp2.x = inp.texcoord4.x / tmp0.y;
                    tmp0.y = inp.texcoord.y * _Radius;
                    tmp0.y = inp.texcoord3.x * 2.0 + -tmp0.y;
                    tmp0.z = inp.texcoord.y * _Radius + inp.texcoord3.x;
                    
                    // Fixed: Clean neighbor texel fetches using tex2Dlod with mip 0
                    float2 baseUV = inp.texcoord1.xy;
                    float2 texel = 1.0 / _TexSizePixels.xy;
                    
                    tmp4 = tex2Dlod(_OceanTex, float4(baseUV, 0, 0));
                    tmp6 = tex2Dlod(_OceanTex, float4(baseUV + float2(texel.x, 0), 0, 0));
                    tmp3 = tex2Dlod(_OceanTex, float4(baseUV + float2(0, texel.y), 0, 0));
                    tmp5 = tex2Dlod(_OceanTex, float4(baseUV + texel, 0, 0));
                    
                    tmp2.zw = baseUV * _TexSizePixels.xy;
                    tmp2.zw = trunc(tmp2.zw);
                    tmp2.zw = baseUV * _TexSizePixels.xy + -tmp2.zw;
                    tmp0.w = tmp6.x - tmp4.x;
                    tmp0.w = tmp0.w * tmp2.z + tmp4.x;
                    tmp1.w = tmp5.x - tmp3.x;
                    tmp1.w = tmp1.w * tmp2.z + tmp3.x;
                    tmp1.w = tmp1.w - tmp0.w;
                    tmp0.w = tmp1.w * tmp2.w + tmp0.w;
                    tmp0.w = 0.5 - tmp0.w;
                    tmp1.w = inp.texcoord.y * _Radius + -inp.texcoord3.x;
                    tmp1.w = tmp1.w * 0.001;
                    tmp1.w = max(tmp1.w, 0.0);
                    tmp2.y = inp.texcoord4.y;
                    tmp2.zw = tmp2.xy * _RepeatShoreNoise.xy;
                    tmp3 = tex2D(_NoiseTex, tmp2.zw);
                    tmp2.z = tmp3.x - 0.5;
                    tmp2.z = max(-tmp1.w, tmp2.z);
                    tmp1.w = min(tmp1.w, tmp2.z);
                    tmp2.xy = tmp2.xy * _RepeatSand.xy;
                    tmp2 = tex2D(_NoiseTex, tmp2.xy);
                    tmp2.x = tmp2.x - 0.5;
                    tmp0.y = tmp1.w * 150.0 + tmp0.y;
                    tmp0.z = tmp1.w * 150.0 + tmp0.z;
                    tmp0.w = tmp1.w * 0.00125 + tmp0.w;
                    tmp0.yzw = tmp0.yzw * float3(_Must.x, _Cannot.x, _Global.x);
                    tmp0.z = min(tmp0.w, tmp0.z);
                    tmp0.y = max(tmp0.z, tmp0.y);
                    tmp0.y = tmp2.x * 0.25 + -tmp0.y;
                    tmp0.y = tmp0.y + 0.2;
                    tmp0.z = saturate(tmp0.y * 1.1 + 1.1);
                    tmp0.y = saturate(tmp0.y * _FloorWidthM);
                    tmp0.w = 1.0 - tmp0.z;
                    tmp2.xyz = tmp0.zzz * _Sand.xyz;
                    tmp2.xyz = tmp1.xyz * tmp0.www + tmp2.xyz;
                    tmp0.z = 1.0 - tmp0.y;
                    tmp3.xyz = tmp0.yyy * _Floor.xyz;
                    tmp1.xyz = tmp2.xyz * tmp0.zzz + tmp3.xyz;
                }
                tmp0.xyz = tmp0.xxx * tmp1.xyz;
                tmp0.w = -inp.texcoord.y * 0.5 + 1.0;
                tmp0.w = tmp0.w * tmp0.w;
                tmp0.w = tmp0.w * tmp0.w;
                tmp1.x = tmp0.w * _Fog.w;
                tmp0.w = -tmp0.w * _Fog.w + 1.0;
                tmp1.xyz = tmp1.xxx * _Fog.xyz;
                o.sv_target.xyz = tmp0.xyz * tmp0.www + tmp1.xyz;
                o.sv_target.w = 1.0;
                return o;
            }
            ENDCG
        }
    }
}