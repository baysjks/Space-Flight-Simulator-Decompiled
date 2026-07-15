Shader "SFS/Part 2" {
    Properties {
        _AmbientLight ("AmbientLight", Float) = 0
        _BurnMarkTex ("Burn Stripes", 2D) = "white" {}
        _GradientTex ("Gradient", 2D) = "white" {}
        [Toggle(USE_NORMALS)] _UseNormals ("USE_NORMALS", Float) = 0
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
            #pragma shader_feature USE_NORMALS
            

            #if ETC1_EXTERNAL_ALPHA && USE_NORMALS // :DX11VertexSM40
            struct appdata
            {
                float4 vertex : POSITION;
                float3 texcoord : TEXCOORD;
                float3 texcoord1 : TEXCOORD1;
                float3 normal : NORMAL;
                float3 texcoord4 : TEXCOORD4;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float2 texcoord3 : TEXCOORD3;
                float3 texcoord : TEXCOORD;
                float3 texcoord1 : TEXCOORD1;
                float3 normal : NORMAL;
                float3 texcoord4 : TEXCOORD4;
            };

            // CBs for DX11VertexSM40
            float _DepthStart; // 32 (starting at cb0[2].x)
            float _DepthM; // 36 (starting at cb0[2].y)
            // Textures for DX11VertexSM40

            v2f vert(appdata v)
            {
                v2f o;
                float4 tmp0;
                float4 tmp1;
                tmp0 = v.vertex.yyyy * unity_ObjectToWorld._m01_m11_m21_m31;
                tmp0 = unity_ObjectToWorld._m00_m10_m20_m30 * v.vertex.xxxx + tmp0;
                tmp0 = tmp0 + unity_ObjectToWorld._m03_m13_m23_m33;
                tmp1 = tmp0.yyyy * unity_MatrixVP._m01_m11_m21_m31;
                tmp1 = unity_MatrixVP._m00_m10_m20_m30 * tmp0.xxxx + tmp1;
                tmp1 = unity_MatrixVP._m02_m12_m22_m32 * tmp0.zzzz + tmp1;
                o.position = unity_MatrixVP._m03_m13_m23_m33 * tmp0.wwww + tmp1;
                o.texcoord3.x = -v.vertex.z * _DepthM + _DepthStart;
                o.texcoord3.y = 0.0;
                o.texcoord.xyz = v.texcoord.xyz;
                o.texcoord1.xyz = v.texcoord1.xyz;
                tmp0.x = dot(v.normal.xyz, unity_WorldToObject._m00_m10_m20);
                tmp0.y = dot(v.normal.xyz, unity_WorldToObject._m01_m11_m21);
                tmp0.z = dot(v.normal.xyz, unity_WorldToObject._m02_m12_m22);
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = rsqrt(tmp0.w);
                o.normal.xyz = tmp0.www * tmp0.xyz;
                o.texcoord4.xyz = v.texcoord4.xyz;
                return o;
            }

            #elif ETC1_EXTERNAL_ALPHA // :DX11VertexSM40
            struct appdata
            {
                float4 vertex : POSITION;
                float3 texcoord : TEXCOORD;
                float3 texcoord1 : TEXCOORD1;
                float3 texcoord2 : TEXCOORD2;
                float3 texcoord4 : TEXCOORD4;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float2 texcoord3 : TEXCOORD3;
                float3 texcoord : TEXCOORD;
                float3 texcoord1 : TEXCOORD1;
                float3 texcoord2 : TEXCOORD2;
                float3 texcoord4 : TEXCOORD4;
            };

            // CBs for DX11VertexSM40
            float _DepthStart; // 32 (starting at cb0[2].x)
            float _DepthM; // 36 (starting at cb0[2].y)
            // Textures for DX11VertexSM40

            v2f vert(appdata v)
            {
                v2f o;
                float4 tmp0;
                float4 tmp1;
                tmp0 = v.vertex.yyyy * unity_ObjectToWorld._m01_m11_m21_m31;
                tmp0 = unity_ObjectToWorld._m00_m10_m20_m30 * v.vertex.xxxx + tmp0;
                tmp0 = tmp0 + unity_ObjectToWorld._m03_m13_m23_m33;
                tmp1 = tmp0.yyyy * unity_MatrixVP._m01_m11_m21_m31;
                tmp1 = unity_MatrixVP._m00_m10_m20_m30 * tmp0.xxxx + tmp1;
                tmp1 = unity_MatrixVP._m02_m12_m22_m32 * tmp0.zzzz + tmp1;
                o.position = unity_MatrixVP._m03_m13_m23_m33 * tmp0.wwww + tmp1;
                o.texcoord3.x = -v.vertex.z * _DepthM + _DepthStart;
                o.texcoord3.y = 0.0;
                o.texcoord.xyz = v.texcoord.xyz;
                o.texcoord1.xyz = v.texcoord1.xyz;
                o.texcoord2.xyz = v.texcoord2.xyz;
                o.texcoord4.xyz = v.texcoord4.xyz;
                return o;
            }

            #elif USE_NORMALS // :DX11VertexSM40
            struct appdata
            {
                float4 vertex : POSITION;
                float3 texcoord : TEXCOORD;
                float3 texcoord1 : TEXCOORD1;
                float3 normal : NORMAL;
                float3 texcoord4 : TEXCOORD4;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float2 texcoord3 : TEXCOORD3;
                float3 texcoord : TEXCOORD;
                float3 texcoord1 : TEXCOORD1;
                float3 normal : NORMAL;
                float3 texcoord4 : TEXCOORD4;
            };

            // CBs for DX11VertexSM40
            float _DepthStart; // 32 (starting at cb0[2].x)
            float _DepthM; // 36 (starting at cb0[2].y)
            // Textures for DX11VertexSM40

            v2f vert(appdata v)
            {
                v2f o;
                float4 tmp0;
                float4 tmp1;
                tmp0 = v.vertex.yyyy * unity_ObjectToWorld._m01_m11_m21_m31;
                tmp0 = unity_ObjectToWorld._m00_m10_m20_m30 * v.vertex.xxxx + tmp0;
                tmp0 = tmp0 + unity_ObjectToWorld._m03_m13_m23_m33;
                tmp1 = tmp0.yyyy * unity_MatrixVP._m01_m11_m21_m31;
                tmp1 = unity_MatrixVP._m00_m10_m20_m30 * tmp0.xxxx + tmp1;
                tmp1 = unity_MatrixVP._m02_m12_m22_m32 * tmp0.zzzz + tmp1;
                o.position = unity_MatrixVP._m03_m13_m23_m33 * tmp0.wwww + tmp1;
                o.texcoord3.x = -v.vertex.z * _DepthM + _DepthStart;
                o.texcoord3.y = 0.0;
                o.texcoord.xyz = v.texcoord.xyz;
                o.texcoord1.xyz = v.texcoord1.xyz;
                tmp0.x = dot(v.normal.xyz, unity_WorldToObject._m00_m10_m20);
                tmp0.y = dot(v.normal.xyz, unity_WorldToObject._m01_m11_m21);
                tmp0.z = dot(v.normal.xyz, unity_WorldToObject._m02_m12_m22);
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = rsqrt(tmp0.w);
                o.normal.xyz = tmp0.www * tmp0.xyz;
                o.texcoord4.xyz = v.texcoord4.xyz;
                return o;
            }

            #else
            struct appdata
            {
                float4 vertex : POSITION;
                float3 texcoord : TEXCOORD;
                float3 texcoord1 : TEXCOORD1;
                float3 texcoord2 : TEXCOORD2;
                float3 texcoord4 : TEXCOORD4;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float2 texcoord3 : TEXCOORD3;
                float3 texcoord : TEXCOORD;
                float3 texcoord1 : TEXCOORD1;
                float3 texcoord2 : TEXCOORD2;
                float3 texcoord4 : TEXCOORD4;
            };

            // CBs for DX11VertexSM40
            float _DepthStart; // 32 (starting at cb0[2].x)
            float _DepthM; // 36 (starting at cb0[2].y)
            // Textures for DX11VertexSM40

            v2f vert(appdata v)
            {
                v2f o;
                float4 tmp0;
                float4 tmp1;
                tmp0 = v.vertex.yyyy * unity_ObjectToWorld._m01_m11_m21_m31;
                tmp0 = unity_ObjectToWorld._m00_m10_m20_m30 * v.vertex.xxxx + tmp0;
                tmp0 = tmp0 + unity_ObjectToWorld._m03_m13_m23_m33;
                tmp1 = tmp0.yyyy * unity_MatrixVP._m01_m11_m21_m31;
                tmp1 = unity_MatrixVP._m00_m10_m20_m30 * tmp0.xxxx + tmp1;
                tmp1 = unity_MatrixVP._m02_m12_m22_m32 * tmp0.zzzz + tmp1;
                o.position = unity_MatrixVP._m03_m13_m23_m33 * tmp0.wwww + tmp1;
                o.texcoord3.x = -v.vertex.z * _DepthM + _DepthStart;
                o.texcoord3.y = 0.0;
                o.texcoord.xyz = v.texcoord.xyz;
                o.texcoord1.xyz = v.texcoord1.xyz;
                o.texcoord2.xyz = v.texcoord2.xyz;
                o.texcoord4.xyz = v.texcoord4.xyz;
                return o;
            }
            #endif


            #if ETC1_EXTERNAL_ALPHA && USE_NORMALS // :DX11PixelSM40
            struct fout
            {
                float4 sv_target : SV_Target;
                float oDepth : SV_Depth;
            };

            // CBs for DX11PixelSM40
            float _AmbientLight; // 40 (starting at cb0[2].z)
            float3 _LightNormal; // 48 (starting at cb0[3].x)
            float _Opacity; // 64 (starting at cb0[4].x)
            // Textures for DX11PixelSM40
            sampler2D _ColorTex; // 0
            sampler2D _NormalTex; // 1
            sampler2D _Offset; // 2
            sampler2D _BurnMarkTex; // 3
            sampler2D _GradientTex; // 4

            fout frag(v2f inp)
            {
                fout o;
                float4 tmp0;
                float4 tmp1;
                float4 tmp2;
                tmp0.y = 0.0;
                tmp0.xz = inp.texcoord4.zx;
                tmp1 = tex2D(_Offset, tmp0.xy);
                tmp0.x = tmp1.x * 2.0 + -1.0;
                tmp0.y = tmp1.y * 12.0;
                tmp0.x = -tmp0.x * 10.0 + inp.texcoord4.y;
                tmp0.x = tmp0.x / tmp0.y;
                tmp0.w = tmp0.x + 1.0;
                tmp0 = tex2D(_BurnMarkTex, tmp0.zw);
                tmp0.x = tmp0.x * _Opacity;
                tmp0.y = 0.0;
                tmp0 = tex2D(_GradientTex, tmp0.xy);
                tmp1.x = 1.0 - tmp0.w;
                tmp0.xyz = tmp0.www * tmp0.xyz;
                tmp2 = tex2D(_NormalTex, inp.texcoord1.xy);
                tmp1.yz = tmp2.xy * float2(2.0, 2.0) + float2(-1.0, -1.0);
                tmp0.w = -tmp1.y * 0.5 + 1.0;
                tmp1.y = tmp1.z * 0.3 + 1.0;
                tmp0.w = tmp0.w * tmp1.y;
                tmp1.y = dot(-inp.normal.xyz, _LightNormal);
                tmp1.z = 1.0 - _AmbientLight;
                tmp1.y = tmp1.y * tmp1.z + _AmbientLight;
                tmp0.w = tmp0.w * tmp1.y;
                tmp2 = tex2D(_ColorTex, inp.texcoord.xy);
                tmp1.yzw = tmp0.www * tmp2.xyz;
                tmp0.xyz = tmp1.yzw * tmp1.xxx + tmp0.xyz;
                o.sv_target.xyz = tmp2.www * tmp0.xyz;
                o.sv_target.w = tmp2.w;
                o.oDepth = inp.texcoord3.x;
                return o;
            }

            #elif ETC1_EXTERNAL_ALPHA // :DX11PixelSM40
            struct fout
            {
                float4 sv_target : SV_Target;
                float oDepth : SV_Depth;
            };

            // CBs for DX11PixelSM40
            float _AmbientLight; // 40 (starting at cb0[2].z)
            float3 _LightNormal; // 48 (starting at cb0[3].x)
            float _Opacity; // 64 (starting at cb0[4].x)
            // Textures for DX11PixelSM40
            sampler2D _ColorTex; // 0
            sampler2D _NormalTex; // 1
            sampler2D _Offset; // 2
            sampler2D _BurnMarkTex; // 3
            sampler2D _GradientTex; // 4

            fout frag(v2f inp)
            {
                fout o;
                float4 tmp0;
                float4 tmp1;
                float4 tmp2;
                tmp0.y = 0.0;
                tmp0.xz = inp.texcoord4.zx;
                tmp1 = tex2D(_Offset, tmp0.xy);
                tmp0.x = tmp1.x * 2.0 + -1.0;
                tmp0.y = tmp1.y * 12.0;
                tmp0.x = -tmp0.x * 10.0 + inp.texcoord4.y;
                tmp0.x = tmp0.x / tmp0.y;
                tmp0.w = tmp0.x + 1.0;
                tmp0 = tex2D(_BurnMarkTex, tmp0.zw);
                tmp0.x = tmp0.x * _Opacity;
                tmp0.y = 0.0;
                tmp0 = tex2D(_GradientTex, tmp0.xy);
                tmp1.x = 1.0 - tmp0.w;
                tmp0.xyz = tmp0.www * tmp0.xyz;
                tmp2 = tex2D(_NormalTex, inp.texcoord2.xy);
                tmp1.yzw = tmp2.xyz * float3(2.0, 2.0, 2.0) + float3(-1.0, -1.0, -1.0);
                tmp0.w = dot(tmp1.yzw, _LightNormal);
                tmp1.y = 1.0 - _AmbientLight;
                tmp0.w = tmp0.w * tmp1.y + _AmbientLight;
                tmp2 = tex2D(_NormalTex, inp.texcoord1.xy);
                tmp1.yz = tmp2.xy * float2(2.0, 2.0) + float2(-1.0, -1.0);
                tmp1.y = -tmp1.y * 0.5 + 1.0;
                tmp1.z = tmp1.z * 0.3 + 1.0;
                tmp1.y = tmp1.z * tmp1.y;
                tmp0.w = tmp0.w * tmp1.y;
                tmp2 = tex2D(_ColorTex, inp.texcoord.xy);
                tmp1.yzw = tmp0.www * tmp2.xyz;
                tmp0.xyz = tmp1.yzw * tmp1.xxx + tmp0.xyz;
                o.sv_target.xyz = tmp2.www * tmp0.xyz;
                o.sv_target.w = tmp2.w;
                o.oDepth = inp.texcoord3.x;
                return o;
            }

            #elif USE_NORMALS // :DX11PixelSM40
            struct fout
            {
                float4 sv_target : SV_Target;
                float oDepth : SV_Depth;
            };

            // CBs for DX11PixelSM40
            float _AmbientLight; // 40 (starting at cb0[2].z)
            float3 _LightNormal; // 48 (starting at cb0[3].x)
            float _Opacity; // 64 (starting at cb0[4].x)
            // Textures for DX11PixelSM40
            sampler2D _ColorTex; // 0
            sampler2D _NormalTex; // 1
            sampler2D _Offset; // 2
            sampler2D _BurnMarkTex; // 3
            sampler2D _GradientTex; // 4

            fout frag(v2f inp)
            {
                fout o;
                float4 tmp0;
                float4 tmp1;
                float4 tmp2;
                tmp0.y = 0.0;
                tmp0.xz = inp.texcoord4.zx;
                tmp1 = tex2D(_Offset, tmp0.xy);
                tmp0.x = tmp1.x * 2.0 + -1.0;
                tmp0.y = tmp1.y * 12.0;
                tmp0.x = -tmp0.x * 10.0 + inp.texcoord4.y;
                tmp0.x = tmp0.x / tmp0.y;
                tmp0.w = tmp0.x + 1.0;
                tmp0 = tex2D(_BurnMarkTex, tmp0.zw);
                tmp0.x = tmp0.x * _Opacity;
                tmp0.y = 0.0;
                tmp0 = tex2D(_GradientTex, tmp0.xy);
                tmp1.x = 1.0 - tmp0.w;
                tmp0.xyz = tmp0.www * tmp0.xyz;
                tmp2 = tex2D(_NormalTex, inp.texcoord1.xy);
                tmp1.yz = tmp2.xy * float2(2.0, 2.0) + float2(-1.0, -1.0);
                tmp0.w = -tmp1.y * 0.5 + 1.0;
                tmp1.y = tmp1.z * 0.3 + 1.0;
                tmp0.w = tmp0.w * tmp1.y;
                tmp1.y = dot(-inp.normal.xyz, _LightNormal);
                tmp1.z = 1.0 - _AmbientLight;
                tmp1.y = tmp1.y * tmp1.z + _AmbientLight;
                tmp0.w = tmp0.w * tmp1.y;
                tmp2 = tex2D(_ColorTex, inp.texcoord.xy);
                tmp1.yzw = tmp0.www * tmp2.xyz;
                tmp0.xyz = tmp1.yzw * tmp1.xxx + tmp0.xyz;
                o.sv_target.xyz = tmp2.www * tmp0.xyz;
                o.sv_target.w = tmp2.w;
                o.oDepth = inp.texcoord3.x;
                return o;
            }

            #else
            struct fout
            {
                float4 sv_target : SV_Target;
                float oDepth : SV_Depth;
            };

            // CBs for DX11PixelSM40
            float _AmbientLight; // 40 (starting at cb0[2].z)
            float3 _LightNormal; // 48 (starting at cb0[3].x)
            float _Opacity; // 64 (starting at cb0[4].x)
            // Textures for DX11PixelSM40
            sampler2D _ColorTex; // 0
            sampler2D _NormalTex; // 1
            sampler2D _Offset; // 2
            sampler2D _BurnMarkTex; // 3
            sampler2D _GradientTex; // 4

            fout frag(v2f inp)
            {
                fout o;
                float4 tmp0;
                float4 tmp1;
                float4 tmp2;
                tmp0.y = 0.0;
                tmp0.xz = inp.texcoord4.zx;
                tmp1 = tex2D(_Offset, tmp0.xy);
                tmp0.x = tmp1.x * 2.0 + -1.0;
                tmp0.y = tmp1.y * 12.0;
                tmp0.x = -tmp0.x * 10.0 + inp.texcoord4.y;
                tmp0.x = tmp0.x / tmp0.y;
                tmp0.w = tmp0.x + 1.0;
                tmp0 = tex2D(_BurnMarkTex, tmp0.zw);
                tmp0.x = tmp0.x * _Opacity;
                tmp0.y = 0.0;
                tmp0 = tex2D(_GradientTex, tmp0.xy);
                tmp1.x = 1.0 - tmp0.w;
                tmp0.xyz = tmp0.www * tmp0.xyz;
                tmp2 = tex2D(_NormalTex, inp.texcoord2.xy);
                tmp1.yzw = tmp2.xyz * float3(2.0, 2.0, 2.0) + float3(-1.0, -1.0, -1.0);
                tmp0.w = dot(tmp1.yzw, _LightNormal);
                tmp1.y = 1.0 - _AmbientLight;
                tmp0.w = tmp0.w * tmp1.y + _AmbientLight;
                tmp2 = tex2D(_NormalTex, inp.texcoord1.xy);
                tmp1.yz = tmp2.xy * float2(2.0, 2.0) + float2(-1.0, -1.0);
                tmp1.y = -tmp1.y * 0.5 + 1.0;
                tmp1.z = tmp1.z * 0.3 + 1.0;
                tmp1.y = tmp1.z * tmp1.y;
                tmp0.w = tmp0.w * tmp1.y;
                tmp2 = tex2D(_ColorTex, inp.texcoord.xy);
                tmp1.yzw = tmp0.www * tmp2.xyz;
                tmp0.xyz = tmp1.yzw * tmp1.xxx + tmp0.xyz;
                o.sv_target.xyz = tmp2.www * tmp0.xyz;
                o.sv_target.w = tmp2.w;
                o.oDepth = inp.texcoord3.x;
                return o;
            }
            #endif
            ENDCG
            
        }
    }
}
