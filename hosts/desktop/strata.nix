{ pkgs, pkgsUnstable, ... }:

let
  artifacts = "/storage_ssd/qwen4_testing/artifacts";
  engineDir = "${artifacts}/bin/strata-engine";
  engine = "${engineDir}/strata-q4-lite";
  server = "${artifacts}/bin/Strata-0.2.28/terminal/serve/server.py";
  tokenizer = "${artifacts}/cache/strata/tokenizer";
  model = "${artifacts}/models/strata/Qwen4-35B-A3B-Compact.strata";
  ple = "${artifacts}/models/strata/Qwen4-35B-A3B-PLE-Q4.gguf";
  python = pkgsUnstable.python3.withPackages (ps: with ps; [
    jinja2 numpy pillow psutil pyyaml regex requests tqdm zstandard
  ]);
  engineConfig = pkgs.writeText "strata-desktop.json" (builtins.toJSON {
    model_name = "qwen4-35b-a3b";
    arch = "qwen4exp";
    backend = "hip";
    exe = engine;
    cwd = engineDir;
    inherit tokenizer;
    lib_dirs = [ ];
    args = [
      "--model" model
      "--ple-gguf" ple
      "--max-ctx" "65536"
      "--kv" "int8"
    ];
  });
  preflight = pkgs.writeShellScript "strata-desktop-preflight" ''
    set -eu
    for path in ${server} ${model} ${ple} \
      ${tokenizer}/vocab.json ${tokenizer}/merges.txt ${tokenizer}/token_type.json \
      ${tokenizer}/tokenizer.json ${tokenizer}/chat_template.jinja; do
      if [ ! -r "$path" ]; then
        echo "Strata prerequisite missing or unreadable: $path" >&2
        exit 1
      fi
    done
    if [ ! -x ${engine} ]; then
      echo "Strata engine missing or not executable: ${engine}" >&2
      exit 1
    fi
  '';
in
{
  systemd.user.services.strata = {
    description = "Strata local inference (Qwen4 Compact HIP)";
    startLimitIntervalSec = 300;
    startLimitBurst = 3;
    unitConfig.ConditionUser = "jasshank";
    path = [ pkgs.coreutils pkgs.procps ];

    environment = {
      HOME = "%S/strata";
      XDG_CACHE_HOME = "%C/strata";
      XDG_CONFIG_HOME = "%S/strata/config";
      XDG_DATA_HOME = "%S/strata/data";
      PYTHONDONTWRITEBYTECODE = "1";
    };

    serviceConfig = {
      StateDirectory = "strata";
      CacheDirectory = "strata";
      WorkingDirectory = "%S/strata";
      ExecStartPre = "${preflight}";
      ExecStart = "${python}/bin/python3 -u ${server} --engine strata --config ${engineConfig} --host 192.168.252.3 --port 8080 --offline";
      Restart = "on-failure";
      RestartSec = 10;
      NoNewPrivileges = true;
      UMask = "0077";
    };
  };
}
