{...}: {
  programs.nixvim = {
    plugins.avante = {
      enable = false;
      settings = {
        provider = "openai";
        providers.openai = {
          endpoint = "https://api.openai.com/v1";
          model = "gpt-4o";
          timeout = 30000;
          extra_request_body.temperature = 0;
        };
      };
    };
  };
}
