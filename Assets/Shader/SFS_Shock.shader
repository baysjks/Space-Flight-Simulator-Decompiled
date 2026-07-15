Shader "SFS/Shock" {
    Properties {
        [PerRendererData] _Opacity ("Opacity", Float) = 1
        _MainTex ("_MainTex", 2D) = "white" {}
        _Vertical ("_Vertical", 2D) = "white" {}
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
            float _Opacity; // 32 (starting at cb0[2].x)
            // Textures for DX11PixelSM40
            sampler2D _MainTex; // 0
            sampler2D _Vertical; // 1

            fout frag(v2f inp)
            {
                fout o;
                float4 tmp0;
                float4 tmp1;
                tmp0.xy = inp.texcoord.xy / inp.texcoord.zz;
                tmp0.z = tmp0.y * 0.1428571 + -_Time.w;
                tmp1 = tex2D(_Vertical, tmp0.xz);
                tmp0 = tex2D(_MainTex, tmp0.xy);
                tmp0.y = tmp1.x + 0.5;
                tmp0.x = tmp0.y * tmp0.x;
                tmp0.x = tmp0.x * _Opacity;
                tmp0.yz = inp.half2.xy / inp.texcoord.zz;
                tmp0.y = tmp0.z * tmp0.y;
                tmp0.x = tmp0.y * tmp0.x;
                tmp0.y = -tmp0.x * 0.1 + 1.05;
                tmp0.z = min(tmp0.x, 1.0);
                o.sv_target.w = tmp0.x;
                o.sv_target.xyz = tmp0.zzz * tmp0.yyy;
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
            float _Opacity; // 32 (starting at cb0[2].x)
            // Textures for DX11PixelSM40
            sampler2D _MainTex; // 0
            sampler2D _Vertical; // 1

            fout frag(v2f inp)
            {
                fout o;
                float4 tmp0;
                float4 tmp1;
                tmp0.xy = inp.texcoord.xy / inp.texcoord.zz;
                tmp0.z = tmp0.y * 0.1428571 + -_Time.w;
                tmp1 = tex2D(_Vertical, tmp0.xz);
                tmp0 = tex2D(_MainTex, tmp0.xy);
                tmp0.y = tmp1.x + 0.5;
                tmp0.x = tmp0.y * tmp0.x;
                tmp0.x = tmp0.x * _Opacity;
                tmp0.yz = inp.half2.xy / inp.texcoord.zz;
                tmp0.y = tmp0.z * tmp0.y;
                tmp0.x = tmp0.y * tmp0.x;
                tmp0.y = -tmp0.x * 0.1 + 1.05;
                tmp0.z = min(tmp0.x, 1.0);
                o.sv_target.w = tmp0.x;
                o.sv_target.xyz = tmp0.zzz * tmp0.yyy;
                o.oDepth = 1.0;
                return o;
            }
            #endif
            ENDCG
            
        }
    }
}
