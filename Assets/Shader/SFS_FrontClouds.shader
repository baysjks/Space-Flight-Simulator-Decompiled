Shader "SFS/FrontClouds" {
    Properties {
        _CloudsTex ("Rings Tex", 2D) = "white" {}
        _TextureCutout ("Texture Cutout", Range(0.1, 2)) = 1
        _FadeZoneM ("Fade Zone Multiplier", Range(0, 5)) = 1
        _Alpha ("Overall Alpha", Range(0, 1)) = 1
        _SharpenAlpha ("Sharpen Alpha", Float) = 0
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

            // Global Uniforms
            float _TextureCutout; 
            float _FadeZoneM; 
            float _Alpha; 
            float _SharpenAlpha; 
            
            // Texture Sampler
            sampler2D _CloudsTex; 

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

            struct fout
            {
                float4 sv_target : SV_Target;
            };

            fout frag(v2f inp)
            {
                fout o;
                float4 tmp0;
                float4 tmp1;
                tmp0.xy = inp.texcoord.xy * float2(2.0, 2.0) + float2(-1.0, -1.0);
                tmp0.z = dot(tmp0.xy, tmp0.xy);
                tmp0.xy = tmp0.xy * _TextureCutout.xx;
                tmp0.xy = tmp0.xy * float2(0.5, 0.5) + float2(0.5, 0.5);
                tmp1 = tex2D(_CloudsTex, tmp0.xy);
                tmp0.x = sqrt(tmp0.z);
                tmp0.x = 1.0 - tmp0.x;
                tmp0.x = saturate(tmp0.x * _FadeZoneM);
                tmp0.x = tmp0.x * _Alpha;
                tmp0.y = tmp1.w - 0.25;
                tmp0.y = saturate(tmp0.y * 1.5);
                tmp0.z = _SharpenAlpha > 0.0;
                tmp0.y = tmp0.z ? tmp0.y : tmp1.w;
                tmp0.x = tmp0.x * tmp0.y;
                o.sv_target.xyz = tmp0.xxx * tmp1.xyz;
                o.sv_target.w = tmp0.x;
                return o;
            }
            ENDCG
        }
    }
}