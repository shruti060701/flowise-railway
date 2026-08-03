## Template Titles

**Railway Title:** `Flowise` (plain name only, this field controls the URL slug)
**Railway Description:** `Flowise [Aug '26] (Visual Builder for LLM Apps & AI Agents) Self Host`
**Spreadsheet Title:** `Flowise (Open-Source Visual LLM Workflow & AI Agent Builder)`
**GitHub Description:** `Flowise: open-source drag-and-drop builder for LLM apps, chatbots, and AI agents. Deploy on Railway with one click.`

---

![Flowise visual canvas showing a connected LLM chain with chat and memory nodes](https://res.cloudinary.com/dt8h4kuxe/image/upload/v1746791300/flowise-banner.png "Hosting Flowise on Railway")

# Deploy and Host Self-Hosted Flowise (Visual LLM & AI Agent Builder) on Railway

Flowise is the open-source drag-and-drop builder for LLM apps, chatbots, and multi-agent workflows. Connect models, memory, tools, and vector stores on a visual canvas instead of writing LangChain boilerplate by hand.

## About Hosting Flowise Open-Source Software on Railway (Self-Hosted Flowise Template)

Every flow you build in Flowise stores API keys for your LLM providers, connection strings to your data sources, and the actual logic behind your AI features. Self-hosting keeps all of that on infrastructure you control. Railway provisions Flowise alongside a Postgres database for flow storage, wired together automatically.

## Why Deploy Flowise, the Open-Source Langflow & Retool-for-AI Alternative, on Railway (Railway Free Trial)

Flowise Cloud's paid plans start at $35/month (Starter) and jump to $65/month (Pro) once you exceed metered prediction limits, a moderately busy chatbot can burn through 10,000 predictions a month fast. Self-hosted Flowise on Railway has no prediction metering, your only real ongoing cost is LLM API usage itself. Railway's $5 free trial covers your first month.

### Railway vs Other Hosting Providers and VPS for Flowise Self Hosting

| Provider          | What You Get with Railway           | What You Get with the Other Provider     |
| ----------------- | ------------------------------------ | ----------------------------------------- |
| **DigitalOcean**  | One-click deploy, auto-managed TLS domain | Raw droplet you patch, secure, and front with your own reverse proxy |
| **AWS**           | Simple usage-based billing, no EC2 sizing | Manual instance sizing, security groups, load balancer config |
| **Hetzner**       | Instant rollback, zero server maintenance | Cheap hardware but you own the OS, backups, and TLS certs |

## Common Use Cases

- **Customer-facing AI chatbots**: Build and embed a support or sales chatbot without writing LangChain code by hand.
- **Internal RAG assistants**: Connect a vector store to your internal docs and ship a Q&A assistant your team actually uses.
- **Multi-agent workflows**: Chain multiple LLM calls, tools, and memory together on one visual canvas.
- **AI feature prototyping**: Test a model, prompt, and tool combination visually before committing to custom code.
- **API-first AI backends**: Expose any flow as a REST endpoint other services in your stack can call directly.

![Flowise chatflow editor showing drag-and-drop nodes for model, memory, and tool integrations](https://res.cloudinary.com/dt8h4kuxe/image/upload/v1746791301/flowise-features.png "Flowise visual flow editor")

## Dependencies for Flowise Docker Hosted on Railway

Flowise needs a database to store flows, credentials, and chat history, Postgres, MySQL, or SQLite are all supported. This template uses Railway's native Postgres plugin rather than SQLite, since Flowise's own SQLite mode isn't built for the kind of concurrent access a real deployment sees.

### Deployment Dependencies for Managed Flowise Service (Visual LLM Builder Platform)

This template provisions the Flowise app alongside a Postgres database using Railway's native database plugin. Reference: [Flowise GitHub Repository](https://github.com/FlowiseAI/Flowise), [Flowise Docs](https://docs.flowiseai.com), [Flowise Environment Variables Reference](https://docs.flowiseai.com/configuration/environment-variables).

### Implementation Details for Flowise (Using Flowise's Official Docker Image)

The template runs `flowiseai/flowise:3.1.4`, pinned to a specific numbered version confirmed against Docker Hub's tags API as the current stable release at authoring time. Flowise's official image runs as a non-root user, so this template's Dockerfile adds a small wrapper entrypoint fixing ownership on the persistent volume before startup, the same fix needed on this project's pgAdmin template. A persistent Railway volume mounted at `/home/node/.flowise` stores Flowise's encryption key and uploaded file blobs, without it credential decryption breaks on every redeploy. Worth knowing upfront: Flowise 3.0.1+ replaced the old `FLOWISE_USERNAME`/`FLOWISE_PASSWORD` basic-auth variables with a full admin-signup flow in the browser on first boot, confirmed directly against Flowise's own current `.env.example`, which no longer references those variables.

## Environment Variables Reference for Flowise on Railway

| Variable | Description | Value |
|----------|-------------|-------|
| `DATABASE_TYPE` | Tells Flowise to use Postgres instead of its default embedded SQLite. | `postgres` |
| `DATABASE_HOST` | Postgres private-network hostname. | `${{Postgres.PGHOST}}` |
| `DATABASE_PORT` | Postgres port. | `${{Postgres.PGPORT}}` |
| `DATABASE_USER` | Postgres username. | `${{Postgres.POSTGRES_USER}}` |
| `DATABASE_PASSWORD` | Postgres password. | `${{Postgres.POSTGRES_PASSWORD}}` |
| `DATABASE_NAME` | Postgres database name. | `${{Postgres.POSTGRES_DB}}` |
| `DATABASE_SSL` | Disabled since this connection stays on Railway's private network. | `false` |
| `DISABLE_FLOWISE_TELEMETRY` | Opts out of anonymous usage data sent to Flowise. | `true` |

## How Does Flowise Compare Against Other AI App Builders

### Flowise vs Langflow
* **Pricing model:** Both are free and open-source to self-host; Langflow's managed cloud option shut down in April 2026, self-hosting is now the primary way to run it too.
* **Focus:** Flowise leans toward production chatbot and agent deployment with built-in API endpoints; Langflow leans toward LangChain-native prototyping.

### Flowise vs Dify
* **Pricing:** Flowise self-hosted has no metering; Dify's cloud Professional tier runs $59/month, though Dify's self-hosted version is also free with no meaningful limits.
* **UX focus:** Dify optimizes for polished end-user-facing apps; Flowise optimizes for flexible agent and chain experimentation on a visual canvas.

### Flowise vs n8n
* **Scope:** n8n is a broader workflow automation tool where AI is one step among many; Flowise is purpose-built specifically for LLM chains and agents.
* **Pricing:** n8n's cloud tier starts at $24/month; both are free to self-host with no per-workflow fee.

## How to Use Flowise (Open-Source Visual LLM Builder)?

Deploy the template, open your Railway domain, complete the first-boot admin setup screen, then build your first chatflow by connecting a model node to a chat trigger.

## How to Self Host Flowise on Other VPS Services (Flowise Self Hosting Guide)

### Clone the Repository
Clone `github.com/FlowiseAI/Flowise`, or pull `flowiseai/flowise` directly, no build step needed.

### Install Dependencies
Docker, plus a Postgres, MySQL, or SQLite database, Flowise's own docker-compose provisions the database connection variables.

### Configure Environment Variables
Set `DATABASE_TYPE` and the matching connection variables before starting the container, plus a persistent volume at `/home/node/.flowise`.

### Start the Flowise Application
Run `docker compose up -d`, then complete the admin setup screen on first visit, Flowise handles schema migrations automatically.

## Official Pricing of Flowise (Flowise Pricing)

Flowise is open-source and free to self-host with no seat limits. Flowise Cloud is a separate managed option with metered predictions, $35/month Starter and $65/month Pro.

## Flowise Cloud vs Self Hosted Comparison (Pricing, Features, Costs, and More)

Flowise Cloud handles infrastructure for you but meters predictions per month, a busy chatbot can hit tier limits fast. Self-hosting on Railway gives you the same builder with no prediction ceiling, your cost scales with infrastructure and LLM API usage, not with how many conversations your app has.

### Monthly Cost of Self Hosting Flowise on Railway

Typical cost: $10-20/month for the app and Postgres together, separate from whatever LLM API usage your flows generate.

### System Requirements for Hosting Flowise on a VPS

Minimum: 1-2 vCPU, 2GB RAM, per Flowise's own documented requirements for a small deployment.

## Frequently Asked Questions (FAQs)

### What is Flowise self hosted?
An open-source, drag-and-drop builder for LLM apps, chatbots, and AI agents, deployed on infrastructure you control instead of Flowise Cloud's metered plans.

### Is Flowise free to use?
Yes, self-hosted is open-source and free with no seat limits or metering. Flowise Cloud is a separate managed option with paid tiers starting at $35/month.

### Do I need to set FLOWISE_USERNAME and FLOWISE_PASSWORD?
No, those variables were removed in Flowise 3.0.1 and later. Setup now happens through a browser-based admin signup screen the first time you visit your deployed instance.

### Will my flows and credentials survive a redeploy?
Yes, flows live in Postgres, and the encryption key used to decrypt stored credentials lives on the persistent volume at `/home/node/.flowise`, both independent of app redeploys.

### Where can I download Flowise?
Source is at `github.com/FlowiseAI/Flowise`, images publish under `flowiseai/flowise`. This template pulls a specific verified version automatically.

### Do I need to bring my own LLM API keys?
Yes, Flowise itself doesn't include model access, you connect your own OpenAI, Anthropic, or other provider API keys inside each flow you build, the same as you would with any self-hosted LLM tooling.
