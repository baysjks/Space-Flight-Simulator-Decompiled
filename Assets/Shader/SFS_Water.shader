Shader "SFS/Water" {
    Properties {
        _OceanTex ("Ocean Tex", 2D) = "white" {}
        _NoiseTex ("Noise Tex", 2D) = "white" {}
        _Shallow ("Shallow", Color) = (0, 0, 0, 0)
        _Deep ("Deep", Color) = (0, 0, 0, 0)
        _Must ("Must", Float) = 1
        _Cannot ("Cannot", Float) = 1
        _Global ("Global", Float) = 1
        _TexSizePixels ("Tex size", Vector) = (0, 0, 0, 0)
        _Opacity ("Opacity", Float) = 1
        _SurfaceOpacity ("Surface opaicty", Float) = 1
        _Darkness ("Darkness", Float) = 1
        _Offset ("Offset", Vector) = (0.5, 1, 0, 0)
        _WavesOn ("Waves on", Float) = 1
        _WorldTime ("World time", Float) = 1
        _WaveTime ("Wave time", Float) = 1
        _Fog ("Fog", Color) = (0, 0, 0, 0)
        surfaceWavesRepeat ("Surface Waves Repeat", Float) = 1
        surfaceWavesHeight ("Surface Waves Height", Float) = 1
        cutout ("Cutout", Float) = 1
        waveRepeat1 ("Wave Repeat 1", Vector) = (1, 1, 1, 1)
        waveRepeat2 ("Wave Repeat 2", Vector) = (1, 1, 1, 1)
        waveRepeat3 ("Wave Repeat 3", Vector) = (1, 1, 1, 1)
        sideWavesRepeat ("Side Waves Repeat", Vector) = (1, 1, 1, 1)
        _RepeatShoreNoise ("Repeat Shore Noise", Vector) = (1, 1, 1, 1)
    }
    SubShader {
        Tags {
            "IGNOREPROJECTOR"="true"
            "PreviewType"="Plane"
            "QUEUE"="Transparent"
            "RenderType"="Transparent"
        }
        Pass {
            Name ""
            Blend One OneMinusSrcAlpha, One OneMinusSrcAlpha
            ZClip On
            Cull Off
            Tags {
                "IGNOREPROJECTOR"="true"
                "PreviewType"="Plane"
                "QUEUE"="Transparent"
                "RenderType"="Transparent"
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
            };

            struct v2f
            {
                float4 position : SV_POSITION;
                float2 texcoord : TEXCOORD;
                float2 texcoord1 : TEXCOORD1;
                float2 texcoord2 : TEXCOORD2;
                float2 texcoord3 : TEXCOORD3;
            };

            // Global Uniforms
            float _WavesOn; 
            float _WaveTime; 
            float surfaceWavesRepeat; 
            float surfaceWavesHeight; 
            float cutout; 
            float _WorldTime; 
            float4 waveRepeat1; 
            float4 waveRepeat2; 
            float4 waveRepeat3; 
            float4 sideWavesRepeat; 
            float4 _RepeatShoreNoise; 
            float4 _Shallow; 
            float4 _Deep; 
            float4 _Fog; 
            float _Must; 
            float _Cannot; 
            float _Global; 
            float _Opacity; 
            float _SurfaceOpacity; 
            float _Darkness; 
            float4 _TexSizePixels; 

            sampler2D _OceanTex; 
            sampler2D _NoiseTex; 

            v2f vert(appdata v)
            {
                v2f o;
                float4 tmp0;
                float4 tmp1;
                tmp0.x = v.texcoord.x * surfaceWavesRepeat;
                tmp0.x = tmp0.x * 6.283185 + _WaveTime;
                tmp0.x = cos(tmp0.x);
                tmp0.x = tmp0.x * surfaceWavesHeight;
                tmp0.y = v.texcoord2.y * -0.5;
                tmp0.y = max(tmp0.y, -1.0);
                tmp0.y = min(tmp0.y, 1.0);
                tmp0.x = tmp0.y * tmp0.x;
                tmp0.x = tmp0.x * _WavesOn;
                tmp0.x = tmp0.x / cutout;
                tmp0.yz = v.texcoord1.xy - float2(0.5, 0.5);
                tmp0.xy = tmp0.xx * tmp0.yz;
                tmp0.z = 0.0;
                tmp0.xyz = tmp0.xyz + v.vertex.xyz;
                tmp1 = tmp0.yyyy * unity_ObjectToWorld._m01_m11_m21_m31;
                tmp1 = unity_ObjectToWorld._m00_m10_m20_m30 * tmp0.xxxx + tmp1;
                tmp0 = unity_ObjectToWorld._m02_m12_m22_m32 * tmp0.zzzz + tmp1;
                tmp0 = tmp0 + unity_ObjectToWorld._m03_m13_m23_m33;
                tmp1 = tmp0.yyyy * unity_MatrixVP._m01_m11_m21_m31;
                tmp1 = unity_MatrixVP._m00_m10_m20_m30 * tmp0.xxxx + tmp1;
                tmp1 = unity_MatrixVP._m02_m12_m22_m32 * tmp0.zzzz + tmp1;
                o.position = unity_MatrixVP._m03_m13_m23_m33 * tmp0.wwww + tmp1;
                o.texcoord.xy = v.texcoord.xy;
                o.texcoord1.xy = v.texcoord1.xy;
                o.texcoord2.xy = v.texcoord2.xy;
                o.texcoord3.xy = v.texcoord3.xy;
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
                float4 tmp0;
                float4 tmp1;
                float4 tmp2;
                float4 tmp3;
                float4 tmp4;
                float4 tmp5;
                tmp0.x = 1.0 - inp.texcoord3.y;
                tmp0.x = inp.texcoord3.x / tmp0.x;
                tmp0.y = inp.texcoord3.y;
                tmp1.x = _WorldTime * 0.5;
                tmp1.y = 0.0;
                tmp0.zw = tmp0.xy * sideWavesRepeat.xy + tmp1.xy;
                tmp1 = tex2D(_NoiseTex, tmp0.zw);
                tmp0.z = inp.texcoord2.x + inp.texcoord2.y;
                tmp0.w = inp.texcoord2.x * 2.0 + -inp.texcoord2.y;
                
                // Fixed: Native tex2D UV offsets replacing the broken tex2Dfetch call
                float2 baseUV = inp.texcoord1.xy;
                float2 texel = 1.0 / max(_TexSizePixels.xy, float2(1.0, 1.0));
                
                tmp3 = tex2D(_OceanTex, baseUV);
                tmp5 = tex2D(_OceanTex, baseUV + float2(texel.x, 0));
                tmp2 = tex2D(_OceanTex, baseUV + float2(0, texel.y));
                tmp4 = tex2D(_OceanTex, baseUV + texel);
                
                tmp1.yz = baseUV * _TexSizePixels.xy;
                tmp1.yz = trunc(tmp1.yz);
                tmp1.yz = baseUV * _TexSizePixels.xy + -tmp1.yz;
                tmp1.w = tmp5.x - tmp3.x;
                tmp1.w = tmp1.w * tmp1.y + tmp3.x;
                tmp2.y = tmp4.x - tmp2.x;
                tmp1.y = tmp2.y * tmp1.y + tmp2.x;
                tmp1.y = tmp1.y - tmp1.w;
                tmp1.y = tmp1.y * tmp1.z + tmp1.w;
                tmp1.y = 0.5 - tmp1.y;
                tmp1.z = inp.texcoord2.y - inp.texcoord2.x;
                tmp1.w = tmp1.z * 0.001;
                tmp1.z = tmp1.z > 0.0;
                tmp0.xy = tmp0.xy * _RepeatShoreNoise.xy;
                tmp2 = tex2D(_NoiseTex, tmp0.xy);
                tmp0.x = tmp2.x - 0.5;
                tmp0.x = max(-tmp1.w, tmp0.x);
                tmp0.x = min(tmp1.w, tmp0.x);
                tmp0.x = tmp0.x * 150.0;
                tmp0.x = (int)tmp0.x & (int)tmp1.z; 
                tmp0.yz = tmp0.xx + tmp0.wz;
                tmp0.x = tmp0.x * 0.00000833 + tmp1.y;
                tmp0.xyz = tmp0.xyz * float3(_Must, _Cannot, _Global);
                tmp0.x = min(tmp0.x, tmp0.z);
                tmp0.x = max(tmp0.x, tmp0.y);
                tmp0.x = tmp1.x * 0.002 + -tmp0.x;
                tmp0.y = tmp0.x <= 0.0;
                if (tmp0.y) {
                    o.sv_target = float4(0.0, 0.0, 0.0, 0.0);
                    o.oDepth = 0.95;
                    return o;
                }
                tmp0.y = 1.0 - inp.texcoord.y;
                tmp1.x = inp.texcoord.x / tmp0.y;
                tmp0.x = min(tmp0.x, 1.0);
                tmp0.y = 1.0 - tmp0.x;
                tmp2 = tmp0.xxxx * _Deep;
                tmp2 = _Shallow * tmp0.yyyy + tmp2;
                tmp1.y = inp.texcoord.y;
                tmp3.x = -_WorldTime;
                tmp3.yw = float2(0.0, 0.0);
                tmp0.yz = tmp1.xy * waveRepeat1.xy + tmp3.xy;
                tmp4 = tex2D(_NoiseTex, tmp0.yz);
                tmp0.y = tmp4.x - 0.56;
                tmp3.z = _WorldTime;
                tmp0.zw = tmp1.xy * waveRepeat2.xy + tmp3.zw;
                tmp4 = tex2D(_NoiseTex, tmp0.zw);
                tmp0.y = tmp0.y + tmp4.x;
                tmp0.y = tmp0.y - 0.56;
                tmp0.zw = tmp1.xy * waveRepeat3.xy + tmp3.xy;
                tmp1 = tex2D(_NoiseTex, tmp0.zw);
                tmp0.y = tmp0.y + tmp1.x;
                tmp0.y = tmp0.y - 0.56;
                tmp0.z = tmp0.y * _SurfaceOpacity;
                tmp0.z = tmp0.z > 0.0;
                tmp1.xyz = tmp0.yyy * _SurfaceOpacity.xxx + tmp2.xyz;
                tmp0.yzw = tmp0.zzz ? tmp1.xyz : tmp2.xyz;
                tmp0.x = -tmp0.x * 10000.0 + 2.0;
                tmp0.x = max(tmp0.x, 0.0);
                tmp0.xyz = tmp0.xxx + tmp0.yzw;
                tmp1.xy = -inp.texcoord.yy * float2(2000000.0, 0.5) + float2(1.2, 1.0);
                tmp0.w = max(tmp1.x, 0.0);
                tmp0.xyz = tmp0.www + tmp0.xyz;
                tmp0.w = tmp2.w * _Opacity;
                tmp0.xyz = tmp0.xyz * _Darkness.xxx;
                tmp1.x = tmp1.y * tmp1.y;
                tmp1.x = tmp1.x * tmp1.x;
                tmp1.y = tmp1.x * _Fog.w;
                tmp1.x = -tmp1.x * _Fog.w + 1.0;
                tmp1.yzw = tmp1.yyy * _Fog.xyz;
                tmp0.xyz = tmp0.xyz * tmp1.xxx + tmp1.yzw;
                o.sv_target.xyz = tmp0.www * tmp0.xyz;
                o.sv_target.w = tmp0.w;
                o.oDepth = 0.95;
                return o;
            }
            ENDCG
        }
    }
}