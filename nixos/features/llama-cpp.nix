{
  flake.nixosModules.llama-cpp = {
    pkgs,
    lib,
    ...
  }: let
    dataDir = "/var/lib/llama-cpp";
    modelDir = "${dataDir}/models";
    # Active model path (symlink to a .gguf file).
    model = "${modelDir}/model.gguf";
  in {
    users.groups.llama-cpp = {};
    users.users.llama-cpp = {
      isSystemUser = true;
      group = "llama-cpp";
      home = dataDir;
    };

    # Persistent storage for models and runtime state.
    systemd.tmpfiles.rules = [
      "d ${dataDir} 0750 llama-cpp llama-cpp -"
      "d ${modelDir} 0750 llama-cpp llama-cpp -"
    ];

    # On-demand OpenAI-compatible inference server (manual start).
    systemd.services.llama-cpp = {
      description = "llama.cpp server";
      after = ["network.target"];
      serviceConfig = {
        User = "llama-cpp";
        Group = "llama-cpp";
        ExecStart = ''
          ${lib.getExe' pkgs.llama-cpp "llama-server"} \
            --model ${model} \
            --host 127.0.0.1 \
            --port 8080 \
            --ctx-size 4096 \
            --n-gpu-layers 0
        '';
        Restart = "on-failure";
        RestartSec = 5;

        # Basic hardening.
        NoNewPrivileges = true;
        PrivateTmp = true;
        ProtectSystem = "strict";
        ProtectHome = true;
        ReadWritePaths = [dataDir];

        # Extra kernel and namespace hardening.
        ProtectKernelTunables = true;
        ProtectKernelModules = true;
        ProtectControlGroups = true;
        RestrictSUIDSGID = true;
        RestrictNamespaces = true;
        LockPersonality = true;
        SystemCallArchitectures = "native";
        CapabilityBoundingSet = "";
        AmbientCapabilities = "";

        # May break JIT or some backends.
        MemoryDenyWriteExecute = true;

        # Disable if GPU access is needed.
        PrivateDevices = true;

        # Allow only local loopback traffic.
        IPAddressDeny = "any";
        IPAddressAllow = ["127.0.0.1" "::1"];

        # Prevent a large model/context from collapsing the system.
        MemoryHigh = "6G";
        MemoryMax = "8G";
        MemorySwapMax = "2G";
        OOMPolicy = "kill";
      };
    };

    # Inference runtime and model management tools.
    environment.systemPackages = with pkgs; [
      llama-cpp
      python3Packages.huggingface-hub
      jq
    ];
  };
}
