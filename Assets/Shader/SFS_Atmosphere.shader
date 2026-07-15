Shader "SFS/Atmosphere" {
    Properties {
        _GradientTex ("Gradient", 2D) = "white" {}
        _GradientMultiplier ("Gradient Size", Float) = 1
        _CouldTex ("Clouds", 2D) = "white" {}
        _CloudStartY ("Cloud Start", Float) = 1
        _CloudSizeY ("Cloud Size Y", Float) = 1
        _CloudSizeX ("Cloud Size X", Float) = 1
        _CloudColor ("Cloud Color", Color) = (1, 1, 1, 1)
        _PosX ("Horizontal Offset", Float) = 1
        _Alpha ("Alpha", Float) = 1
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
                float2 texcoord : TEXCOORD;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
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
                o.texcoord.xy = v.texcoord.xy;
                return o;
            }

            #else
            struct appdata
            {
                float4 vertex : POSITION;
                float2 texcoord : TEXCOORD;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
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
                o.texcoord.xy = v.texcoord.xy;
                return o;
            }
            #endif


            #if ETC1_EXTERNAL_ALPHA // :DX11PixelSM40
            struct fout
            {
                float4 sv_target : SV_Target;
            };

            // CBs for DX11PixelSM40
            float4 _CloudColor; // 32 (starting at cb0[2].x)
            float _GradientMultiplier; // 48 (starting at cb0[3].x)
            float _CloudStartY; // 52 (starting at cb0[3].y)
            float _CloudSizeY; // 56 (starting at cb0[3].z)
            float _CloudSizeX; // 60 (starting at cb0[3].w)
            float _PosX; // 64 (starting at cb0[4].x)
            float _Alpha; // 68 (starting at cb0[4].y)
            // Textures for DX11PixelSM40
            sampler2D _GradientTex; // 0
            sampler2D _CouldTex; // 1

            fout frag(v2f inp)
            {
                fout o;
                float4 tmp0;
                float4 tmp1;
                float4 tmp2;
                tmp0.xy = float2(_GradientMultiplier.x, _CloudStartY.x) + float2(1.0, 1.0);
                tmp0.yz = inp.texcoord.yy * tmp0.xy + -float2(_GradientMultiplier.x, _CloudStartY.x);
                tmp1.z = tmp0.z * _CloudSizeY;
                tmp0.x = inp.texcoord.x / inp.texcoord.y;
                tmp1.y = tmp0.x * _CloudSizeX + _PosX;
                tmp0 = tex2D(_GradientTex, tmp0.xy);
                tmp1 = tex2D(_CouldTex, tmp1.yz);
                tmp1 = tmp1 * _CloudColor;
                tmp2.x = tmp1.w * _Alpha;
                tmp1.xyz = tmp1.xyz * tmp2.xxx;
                tmp1.w = -tmp1.w * _Alpha + 1.0;
                tmp1.w = tmp0.w * tmp1.w;
                o.sv_target.xyz = tmp0.xyz * tmp1.www + tmp1.xyz;
                o.sv_target.w = tmp0.w;
                return o;
            }

            #else
            struct fout
            {
                float4 sv_target : SV_Target;
            };

            // CBs for DX11PixelSM40
            float4 _CloudColor; // 32 (starting at cb0[2].x)
            float _GradientMultiplier; // 48 (starting at cb0[3].x)
            float _CloudStartY; // 52 (starting at cb0[3].y)
            float _CloudSizeY; // 56 (starting at cb0[3].z)
            float _CloudSizeX; // 60 (starting at cb0[3].w)
            float _PosX; // 64 (starting at cb0[4].x)
            float _Alpha; // 68 (starting at cb0[4].y)
            // Textures for DX11PixelSM40
            sampler2D _GradientTex; // 0
            sampler2D _CouldTex; // 1

            fout frag(v2f inp)
            {
                fout o;
                float4 tmp0;
                float4 tmp1;
                float4 tmp2;
                tmp0.xy = float2(_GradientMultiplier.x, _CloudStartY.x) + float2(1.0, 1.0);
                tmp0.yz = inp.texcoord.yy * tmp0.xy + -float2(_GradientMultiplier.x, _CloudStartY.x);
                tmp1.z = tmp0.z * _CloudSizeY;
                tmp0.x = inp.texcoord.x / inp.texcoord.y;
                tmp1.y = tmp0.x * _CloudSizeX + _PosX;
                tmp0 = tex2D(_GradientTex, tmp0.xy);
                tmp1 = tex2D(_CouldTex, tmp1.yz);
                tmp1 = tmp1 * _CloudColor;
                tmp2.x = tmp1.w * _Alpha;
                tmp1.xyz = tmp1.xyz * tmp2.xxx;
                tmp1.w = -tmp1.w * _Alpha + 1.0;
                tmp1.w = tmp0.w * tmp1.w;
                o.sv_target.xyz = tmp0.xyz * tmp1.www + tmp1.xyz;
                o.sv_target.w = tmp0.w;
                return o;
            }
            #endif
            ENDCG
            
        }
    }
}
