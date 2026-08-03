# Flowise: Open-Source Visual LLM & AI Agent Builder

Deploy Flowise, the open-source drag-and-drop builder for LLM apps, chatbots, and multi-agent workflows, on Railway with one click. Connect models, memory, tools, and vector stores on a visual canvas.

## Deploy on Railway

[![Deploy on Railway](https://railway.app/button.svg)](https://railway.app/new/template)

## Features

- **Drag-and-drop visual canvas**: Connect model, memory, tool, and vector store nodes without writing LangChain code.
- **Chatflows and agentflows**: Build simple Q&A chains or full autonomous multi-agent workflows.
- **Instant API endpoints**: Every flow you build is automatically callable as a REST API.
- **Built-in chat testing**: Test any flow directly in Flowise's own chat panel before exposing it externally.
- **Wide integration support**: OpenAI, Anthropic, and dozens of other model, tool, and vector store integrations.

## How to Use

1. Click the Deploy on Railway button above.
2. Railway provisions Flowise alongside a Postgres database, wired together automatically.
3. Open your Railway domain, you'll land on an admin setup screen, not a login form.
4. Create your admin account, this becomes the instance owner.

## Notes

- **Flowise 3.0.1+ removed `FLOWISE_USERNAME`/`FLOWISE_PASSWORD`.** Setup now happens through a browser-based admin signup screen on first boot, confirmed directly against Flowise's own current `.env.example`. Older tutorials referencing those variables are out of date.
- **A persistent volume at `/home/node/.flowise` is required.** It stores the encryption key protecting saved credentials and any uploaded file blobs, without it, credential decryption breaks on every redeploy.
- **This image runs as a non-root user.** This template's Dockerfile includes a wrapper entrypoint that fixes volume ownership on first boot, the same fix this project's pgAdmin template needed for the same reason.
- **This template does not include LLM provider access.** Connect your own OpenAI, Anthropic, or other provider API keys inside each flow you build.

## Self-Hosting on Other Platforms

```bash
docker run -p 3000:3000 \
  -e DATABASE_TYPE=postgres \
  -e DATABASE_HOST=<host> -e DATABASE_PORT=5432 \
  -e DATABASE_USER=<user> -e DATABASE_PASSWORD=<password> -e DATABASE_NAME=<db> \
  -v ~/.flowise:/home/node/.flowise \
  flowiseai/flowise:3.1.4
```

## License

Flowise is open-source and free to self-host with no seat limits. Flowise Cloud is a separate managed option with metered pricing.

## Support

- **GitHub**: https://github.com/FlowiseAI/Flowise
- **Docs**: https://docs.flowiseai.com
- **Issues**: https://github.com/FlowiseAI/Flowise/issues
