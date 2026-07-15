Shader "SFS/Flame Distorted" {
    Properties {
        [PerRendererData] _MainTex ("Sprite Texture", 2D) = "white" {}
        _PerlinMap ("Shade Texture", 2D) = "white" {}
        _Multiplier ("Multiplier", Float) = 1
        _Depth ("Depth", Float) = 0
    }
    SubShader {
        Tags {
            "CanUseSpriteAtlas"="true"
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
                "CanUseSpriteAtlas"="true"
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
                float2 texcoord : TEXCOORD;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float4 color : COLOR;
                float2 texcoord : TEXCOORD;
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
                o.color = v.color;
                o.texcoord.xy = v.texcoord.xy;
                return o;
            }

            #else
            struct appdata
            {
                float4 vertex : POSITION;
                float4 color : COLOR;
                float2 texcoord : TEXCOORD;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float4 color : COLOR;
                float2 texcoord : TEXCOORD;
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
                o.color = v.color;
                o.texcoord.xy = v.texcoord.xy;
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
            float _Multiplier; // 32 (starting at cb0[2].x)
            float _Depth; // 36 (starting at cb0[2].y)
            // Textures for DX11PixelSM40
            sampler2D _PerlinMap; // 0
            sampler2D _MainTex; // 1

            fout frag(v2f inp)
            {
                fout o;
                float4 tmp0;
                float4 tmp1;
                tmp0.x = inp.texcoord.y * _Multiplier;
                tmp0.y = tmp0.x * 0.4;
                tmp0.x = _Time.w;
                tmp0 = tex2D(_PerlinMap, tmp0.xy);
                tmp0.x = tmp0.x * 2.0 + -1.0;
                tmp0.x = tmp0.x * 3.0;
                tmp0.y = 1.0 - inp.texcoord.y;
                tmp0.zw = inp.texcoord.xy * float2(4.0, 0.8) + float2(-2.0, 0.2);
                tmp0.x = tmp0.x * tmp0.y + tmp0.z;
                tmp0.x = tmp0.x * tmp0.w + 1.0;
                tmp0.x = tmp0.x * 0.5;
                tmp0.y = inp.texcoord.y;
                tmp0 = tex2D(_MainTex, tmp0.xy);
                tmp0 = tmp0 * inp.color;
                tmp1.x = inp.texcoord.y + 0.2;
                tmp0.w = tmp0.w * tmp1.x;
                o.sv_target.xyz = tmp0.www * tmp0.xyz;
                o.sv_target.w = tmp0.w;
                o.oDepth = _Depth;
                return o;
            }

            #else
            struct fout
            {
                float4 sv_target : SV_Target;
                float oDepth : SV_Depth;
            };

            // CBs for DX11PixelSM40
            float _Multiplier; // 32 (starting at cb0[2].x)
            float _Depth; // 36 (starting at cb0[2].y)
            // Textures for DX11PixelSM40
            sampler2D _PerlinMap; // 0
            sampler2D _MainTex; // 1

            fout frag(v2f inp)
            {
                fout o;
                float4 tmp0;
                float4 tmp1;
                tmp0.x = inp.texcoord.y * _Multiplier;
                tmp0.y = tmp0.x * 0.4;
                tmp0.x = _Time.w;
                tmp0 = tex2D(_PerlinMap, tmp0.xy);
                tmp0.x = tmp0.x * 2.0 + -1.0;
                tmp0.x = tmp0.x * 3.0;
                tmp0.y = 1.0 - inp.texcoord.y;
                tmp0.zw = inp.texcoord.xy * float2(4.0, 0.8) + float2(-2.0, 0.2);
                tmp0.x = tmp0.x * tmp0.y + tmp0.z;
                tmp0.x = tmp0.x * tmp0.w + 1.0;
                tmp0.x = tmp0.x * 0.5;
                tmp0.y = inp.texcoord.y;
                tmp0 = tex2D(_MainTex, tmp0.xy);
                tmp0 = tmp0 * inp.color;
                tmp1.x = inp.texcoord.y + 0.2;
                tmp0.w = tmp0.w * tmp1.x;
                o.sv_target.xyz = tmp0.www * tmp0.xyz;
                o.sv_target.w = tmp0.w;
                o.oDepth = _Depth;
                return o;
            }
            #endif
            ENDCG
            
        }
    }
}
