Shader "XRay/BumpSpec" {
Properties {
    _Color ("Main Color", Color) = (1,1,1,1)
    _MainTex ("Base (RGB) Trans (A)", 2D) = "white" {}
    _Cutoff ("Alpha cutoff", Range(0,1)) = 0.5
    _BumpMap ("XRay Bump (R=Spec, G=Z, B=Y, A=X)", 2D) = "gray" {}
    [PowerSlider(5.0)] _Glossiness ("Glossiness", Range (0.01, 1)) = 0.078125
}

SubShader {
    Tags {"Queue"="AlphaTest" "IgnoreProjector"="True" "RenderType"="TransparentCutout"}
    LOD 300

CGPROGRAM
#pragma surface surf BlinnPhong alphatest:_Cutoff

sampler2D _MainTex;
sampler2D _BumpMap;
fixed4 _Color;
half _Glossiness;

struct Input {
    float2 uv_MainTex;
    float2 uv_BumpMap;
};

void surf (Input IN, inout SurfaceOutput o) {
    fixed4 c = tex2D(_MainTex, IN.uv_MainTex) * _Color;
    o.Albedo = c.rgb;
    o.Alpha = c.a;

    fixed4 packedBump = tex2D(_BumpMap, IN.uv_BumpMap);

    float3 localNormal;
    localNormal.x = packedBump.a; 
    localNormal.y = 1 - packedBump.b;
    localNormal.z = packedBump.g;
    
    localNormal = localNormal * 2.0 - 1.0;
    
    o.Normal = normalize(localNormal);

    o.Gloss = packedBump.r; 
    o.Specular = _Glossiness; 
}
ENDCG
}

FallBack "Legacy Shaders/Transparent/Cutout/Specular"
}