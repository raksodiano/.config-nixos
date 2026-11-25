{
  inputs,
  lib,
  ...
}: {
  perSystem = {pkgs, ...}: let
    # Use nixpkgs-unstable for latest agent versions.
    pkgsUnstable = import inputs.nixpkgs-unstable {
      system = pkgs.stdenv.hostPlatform.system;
      config.allowUnfree = true;
    };

    litellmBaseUrlFile = "$HOME/.secrets/opencode-litellm.baseurl";
    litellmKeyFile = "$HOME/.secrets/opencode-litellm.key";

    # Read secrets at runtime (never at Nix build time) so nothing secret lands
    # in the Nix store or this repo.
    runtimeEnv = ''
      export LITELLM_BASE_URL="$(cat ${litellmBaseUrlFile} 2>/dev/null || true)"
      export LITELLM_API_KEY="$(cat ${litellmKeyFile} 2>/dev/null || true)"

      # OpenAI-compatible defaults (Aider, Crush/OpenAI-compat, many tools)
      export OPENAI_API_BASE="''${OPENAI_API_BASE:-$LITELLM_BASE_URL}"
      export OPENAI_API_KEY="''${OPENAI_API_KEY:-$LITELLM_API_KEY}"

      # Provider keys (tools that read standard env vars can pick them up)
      export OPENROUTER_API_KEY="''${OPENROUTER_API_KEY:-$(cat "$HOME/.secrets/opencode-openrouter.key" 2>/dev/null || true)}"
      export GROQ_API_KEY="''${GROQ_API_KEY:-$(cat "$HOME/.secrets/opencode-groq.key" 2>/dev/null || true)}"
      export GEMINI_API_KEY="''${GEMINI_API_KEY:-$(cat "$HOME/.secrets/opencode-gemini.key" 2>/dev/null || true)}"
      export ANTHROPIC_API_KEY="''${ANTHROPIC_API_KEY:-$(cat "$HOME/.secrets/opencode-anthropic.key" 2>/dev/null || true)}"
      export HF_TOKEN="''${HF_TOKEN:-$(cat "$HOME/.secrets/opencode-huggingface.key" 2>/dev/null || true)}"
      export COHERE_API_KEY="''${COHERE_API_KEY:-$(cat "$HOME/.secrets/opencode-cohere.key" 2>/dev/null || true)}"
      export NVIDIA_API_KEY="''${NVIDIA_API_KEY:-$(cat "$HOME/.secrets/opencode-nvidia.key" 2>/dev/null || true)}"
    '';

    mkAgent = {
      name,
      package,
      mainProgram ? name,
      extraRun ? "",
    }:
      pkgs.symlinkJoin {
        inherit name;
        paths = [package];
        nativeBuildInputs = [pkgs.makeWrapper];
        postBuild = ''
          wrapProgram "$out/bin/${mainProgram}" \
            --run ${lib.escapeShellArg runtimeEnv} \
            ${lib.optionalString (extraRun != "") "--run ${lib.escapeShellArg extraRun}"}
        '';
        meta.mainProgram = mainProgram;
      };

    crushWrapped = mkAgent {
      name = "crush";
      package = pkgsUnstable.crush;
    };

    aiderWrapped = mkAgent {
      name = "aider";
      package = pkgsUnstable.aider-chat;
      mainProgram = "aider";
    };

    # Generate Goose custom provider at runtime so baseURL/key stay out of repo.
    gooseWrapped = mkAgent {
      name = "goose";
      package = pkgsUnstable.goose-cli;
      extraRun = ''
        mkdir -p "$HOME/.config/goose/custom_providers"
        _litellm_base="''${LITELLM_BASE_URL%/}"
        cat > "$HOME/.config/goose/custom_providers/litellm.json" <<JSON
        {
          "name": "litellm",
          "engine": "openai",
          "display_name": "LiteLLM (local secrets)",
          "description": "LiteLLM via ~/.secrets/opencode-litellm.*",
          "api_key_env": "LITELLM_API_KEY",
          "base_url": "''${_litellm_base}/chat/completions",
          "models": [
            { "name": "deepseek/deepseek-coder", "context_limit": 128000 }
          ],
          "supports_streaming": true
        }
        JSON
      '';
    };

    # Generate Pi models.json at runtime so baseURL/key stay out of repo.
    piWrapped = mkAgent {
      name = "pi";
      package = pkgsUnstable.pi-coding-agent;
      mainProgram = "pi";
      extraRun = ''
        mkdir -p "$HOME/.pi/agent"
        cat > "$HOME/.pi/agent/models.json" <<JSON
        {
          "providers": {
            "litellm": {
              "baseUrl": "''${LITELLM_BASE_URL}",
              "api": "openai-completions",
              "apiKey": "!cat \$HOME/.secrets/opencode-litellm.key",
              "models": [
                {
                  "id": "deepseek/deepseek-coder",
                  "name": "DeepSeek Coder (LiteLLM)",
                  "reasoning": false,
                  "input": ["text"],
                  "cost": {"input": 0, "output": 0, "cacheRead": 0, "cacheWrite": 0},
                  "contextWindow": 128000,
                  "maxTokens": 8192
                }
              ]
            }
          }
        }
        JSON
      '';
    };

    opencodeWrapped = mkAgent {
      name = "opencode";
      package = pkgsUnstable.opencode;
    };

    # Freebuff is not in nixpkgs; run latest via npx at runtime.
    freebuffWrapped = pkgs.symlinkJoin {
      name = "freebuff";
      paths = [];
      nativeBuildInputs = [pkgs.makeWrapper];
      postBuild = ''
        mkdir -p $out/bin
        makeWrapper ${pkgs.nodejs_22}/bin/npx $out/bin/freebuff \
          --prefix PATH : ${lib.makeBinPath [pkgs.nodejs_22 pkgs.git pkgs.openssh]} \
          --run ${lib.escapeShellArg runtimeEnv} \
          --add-flags "--yes freebuff@latest"
      '';
      meta.mainProgram = "freebuff";
    };

    # Bifrost is not in nixpkgs; run latest via npx at runtime.
    bifrostWrapped = pkgs.symlinkJoin {
      name = "bifrost";
      paths = [];
      nativeBuildInputs = [pkgs.makeWrapper];
      postBuild = ''
        mkdir -p $out/bin
        makeWrapper ${pkgs.nodejs_22}/bin/npx $out/bin/bifrost \
          --prefix PATH : ${lib.makeBinPath [pkgs.nodejs_22 pkgs.git pkgs.openssh]} \
          --run ${lib.escapeShellArg runtimeEnv} \
          --add-flags "--yes @maximhq/bifrost@latest"
      '';
      meta.mainProgram = "bifrost";
    };

    # Qwen Code is not in nixpkgs; run latest via npx at runtime.
    qwenCodeWrapped = pkgs.symlinkJoin {
      name = "qwen-code";
      paths = [];
      nativeBuildInputs = [pkgs.makeWrapper];
      postBuild = ''
        mkdir -p $out/bin
        makeWrapper ${pkgs.nodejs_22}/bin/npx $out/bin/qwen \
          --prefix PATH : ${lib.makeBinPath [pkgs.nodejs_22 pkgs.git pkgs.openssh]} \
          --run ${lib.escapeShellArg runtimeEnv} \
          --add-flags "--yes @qwen-code/qwen-code@latest"
      '';
      meta.mainProgram = "qwen";
    };
  in {
    packages.crush = crushWrapped;
    packages.aider-chat = aiderWrapped;
    packages.goose-cli = gooseWrapped;
    packages.pi-coding-agent = piWrapped;
    packages.opencode = opencodeWrapped;
    packages.freebuff = freebuffWrapped;
    packages.bifrost = bifrostWrapped;
    packages.qwen-code = qwenCodeWrapped;
  };
}
