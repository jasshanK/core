{ pkgsUnstable, ... }:
{
    services.llama-cpp = {
        enable = true;
        package = pkgsUnstable.llama-cpp-rocm;
        model = "/storage_ssd/models/Qwen3.8-27B-GSQ-RCO-IQ2_S.gguf";
        host = "127.0.0.1";
        port = 11848;
        extraFlags = [
            "-ngl"
            "64"
        ];
        openFirewall = true;
    };
}
