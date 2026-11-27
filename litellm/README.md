# OpenAI Codex model through LiteLLM

1. Supply an **OpenAI Platform API key** with access to `gpt-5.1-codex` (a Codex/ChatGPT subscription login is not an API key):

   ```sh
   export OPENAI_API_KEY=...
   docker compose -f litellm/docker-compose.yml up -d
   ```

2. Generate a virtual key restricted to this model (the proxy's master key is for administration, not clients):

   ```sh
   curl -sS http://localhost:4000/key/generate \
     -H 'Authorization: Bearer sk-litellm-local' \
     -H 'Content-Type: application/json' \
     -d '{"models":["gpt-5.1-codex"]}'
   ```

3. Use the returned `key` with the OpenAI-compatible API at `http://localhost:4000/v1`, requesting model `gpt-5.1-codex`. For example:

   ```sh
   curl http://localhost:4000/v1/responses \
     -H "Authorization: Bearer $VIRTUAL_KEY" \
     -H 'Content-Type: application/json' \
     -d '{"model":"gpt-5.1-codex","input":"Say hello"}'
   ```

Keep both keys out of version control. This does not change your Codex CLI configuration.
