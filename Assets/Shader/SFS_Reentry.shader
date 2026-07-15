Shader "SFS/Reentry" {
    Properties {
        [PerRendererData] _Temperature ("Temperature", Float) = 1
        _MainTex ("Texture", 2D) = "white" {}
        _Streaks ("Streaks", 2D) = "white" {}
        _Emission ("Emission", 2D) = "white" {}
        _Offset ("Offset", Float) = 1
        _AlphaMultiplier ("Alpha Multiplier", Float) = 1
        _Hue ("_Hue", Float) = 0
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
            Blend One One, One One
            ZClip On
            ZWrite Off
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
            

            #if ETC1_EXTERNAL_ALPHA // :DX11VertexSM40
            struct appdata
            {
                float4 vertex : POSITION;
                float4 color : COLOR;
                float3 texcoord : TEXCOORD;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float3 texcoord : TEXCOORD;
                float2 half2 : half2;
            };

            // CBs for DX11VertexSM40
            // Textures for DX11VertexSM40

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
                o.texcoord.xyz = v.texcoord.xyz;
                o.half2.xy = v.color.zw * v.texcoord.zz;
                return o;
            }

            #else
            struct appdata
            {
                float4 vertex : POSITION;
                float4 color : COLOR;
                float3 texcoord : TEXCOORD;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float3 texcoord : TEXCOORD;
                float2 half2 : half2;
            };

            // CBs for DX11VertexSM40
            // Textures for DX11VertexSM40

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
                o.texcoord.xyz = v.texcoord.xyz;
                o.half2.xy = v.color.zw * v.texcoord.zz;
                return o;
            }
            #endif


            #if ETC1_EXTERNAL_ALPHA // :DX11PixelSM40
            struct fout
            {
                float4 sv_target : SV_Target;
                float oDepth : SV_Depth;
            };

            // CBs for DX11PixelSM40
            float _Temperature; // 32 (starting at cb0[2].x)
            float _Offset; // 36 (starting at cb0[2].y)
            float _AlphaMultiplier; // 40 (starting at cb0[2].z)
            float _Hue; // 44 (starting at cb0[2].w)
            // Textures for DX11PixelSM40
            sampler2D _MainTex; // 0
            sampler2D _Streaks; // 1
            sampler2D _Emission; // 2

            fout frag(v2f inp)
            {
                fout o;
                float4 tmp0;
                float4 tmp1;
                float4 tmp2;
                float4 tmp3;
                tmp0.xy = inp.half2.xy / inp.texcoord.zz;
                tmp0.x = tmp0.y * tmp0.x;
                tmp0.x = tmp0.x * tmp0.x;
                tmp0.y = _Offset + _Temperature;
                tmp0.x = tmp0.y * tmp0.x;
                tmp0.yz = inp.texcoord.xy / inp.texcoord.zz;
                tmp1.xy = tmp0.yz * float2(1.2, 0.15);
                tmp2 = tex2D(_MainTex, tmp0.yz);
                tmp1.z = _Time.x * 50.0 + tmp1.y;
                tmp1 = tex2D(_Streaks, tmp1.xz);
                tmp0.yz = tmp1.xy * float2(1.25, 1.25) + float2(0.75, 0.75);
                tmp1.yz = tmp0.yz * tmp2.xy;
                tmp1.x = tmp0.x * tmp1.y;
                tmp0 = tex2D(_Emission, tmp1.xz);
                tmp1.xy = tmp1.xz * _Temperature.xx;
                tmp1 = tex2D(_Emission, tmp1.xy);
                tmp0.w = tmp1.w * _AlphaMultiplier;
                tmp1.xyz = tmp0.zxy * float3(0.57735, 0.57735, 0.57735);
                tmp1.xyz = tmp0.zxy * float3(0.57735, 0.57735, 0.57735) + -tmp1.zxy;
                tmp1.w = _Hue * 0.01745329;
                tmp2.x = sin(tmp1.w);
                tmp3.x = cos(tmp1.w);
                tmp1.xyz = tmp1.xyz * tmp2.xxx;
                tmp1.w = dot(float4(0.57735, 0.57735, 0.57735, 0.0), tmp0.xyz);
                tmp1.w = tmp1.w * 0.57735;
                tmp2.x = 1.0 - tmp3.x;
                tmp1.xyz = tmp1.www * tmp2.xxx + tmp1.xyz;
                tmp0.xyz = tmp0.xyz * tmp3.xxx + tmp1.xyz;
                o.sv_target.xyz = tmp0.www * tmp0.xyz;
                o.sv_target.w = tmp0.w;
                o.oDepth = 1.0;
                return o;
            }

            #else
            struct fout
            {
                float4 sv_target : SV_Target;
                float oDepth : SV_Depth;
            };

            // CBs for DX11PixelSM40
            float _Temperature; // 32 (starting at cb0[2].x)
            float _Offset; // 36 (starting at cb0[2].y)
            float _AlphaMultiplier; // 40 (starting at cb0[2].z)
            float _Hue; // 44 (starting at cb0[2].w)
            // Textures for DX11PixelSM40
            sampler2D _MainTex; // 0
            sampler2D _Streaks; // 1
            sampler2D _Emission; // 2

            fout frag(v2f inp)
            {
                fout o;
                float4 tmp0;
                float4 tmp1;
                float4 tmp2;
                float4 tmp3;
                tmp0.xy = inp.half2.xy / inp.texcoord.zz;
                tmp0.x = tmp0.y * tmp0.x;
                tmp0.x = tmp0.x * tmp0.x;
                tmp0.y = _Offset + _Temperature;
                tmp0.x = tmp0.y * tmp0.x;
                tmp0.yz = inp.texcoord.xy / inp.texcoord.zz;
                tmp1.xy = tmp0.yz * float2(1.2, 0.15);
                tmp2 = tex2D(_MainTex, tmp0.yz);
                tmp1.z = _Time.x * 50.0 + tmp1.y;
                tmp1 = tex2D(_Streaks, tmp1.xz);
                tmp0.yz = tmp1.xy * float2(1.25, 1.25) + float2(0.75, 0.75);
                tmp1.yz = tmp0.yz * tmp2.xy;
                tmp1.x = tmp0.x * tmp1.y;
                tmp0 = tex2D(_Emission, tmp1.xz);
                tmp1.xy = tmp1.xz * _Temperature.xx;
                tmp1 = tex2D(_Emission, tmp1.xy);
                tmp0.w = tmp1.w * _AlphaMultiplier;
                tmp1.xyz = tmp0.zxy * float3(0.57735, 0.57735, 0.57735);
                tmp1.xyz = tmp0.zxy * float3(0.57735, 0.57735, 0.57735) + -tmp1.zxy;
                tmp1.w = _Hue * 0.01745329;
                tmp2.x = sin(tmp1.w);
                tmp3.x = cos(tmp1.w);
                tmp1.xyz = tmp1.xyz * tmp2.xxx;
                tmp1.w = dot(float4(0.57735, 0.57735, 0.57735, 0.0), tmp0.xyz);
                tmp1.w = tmp1.w * 0.57735;
                tmp2.x = 1.0 - tmp3.x;
                tmp1.xyz = tmp1.www * tmp2.xxx + tmp1.xyz;
                tmp0.xyz = tmp0.xyz * tmp3.xxx + tmp1.xyz;
                o.sv_target.xyz = tmp0.www * tmp0.xyz;
                o.sv_target.w = tmp0.w;
                o.oDepth = 1.0;
                return o;
            }
            #endif
            ENDCG
            
        }
    }
}
