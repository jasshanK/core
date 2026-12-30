{
  environment.etc."opencode/skills/herdr-worktrees/SKILL.md".source =
    ./skills/herdr-worktrees/SKILL.md;

  environment.etc."opencode/opencode.json".text = builtins.toJSON {
    "$schema" = "https://opencode.ai/config.json";
    model = "openai/gpt-6.2-sol";

    mcp.servers = {
      tldraw = {
        type = "remote";
        url = "https://mcp.tldraw.com/mcp";
      };
      linear = {
        type = "remote";
        url = "https://mcp.linear.app/mcp";
      };
    };

    providers.local-qwen = {
      name = "Strata";
      package = "@opencode/ai/providers/openai-compatible";
      settings.baseURL = "http://192.168.252.3:8080/v1";
      models.qwen4-35b-a3b = {
        name = "Qwen4 35B A3B (Strata)";
        capabilities = {
          tools = true;
          input = [ "text" ];
          output = [ "text" ];
        };
        settings.cache.warming = false;
        variants = [
          { id = "off"; body.reasoning_effort = "none"; }
          { id = "low"; body.reasoning_effort = "low"; }
        ];
        limit = {
          context = 65536;
          input = 61440;
          output = 4096;
        };
      };
    };
  };
}
