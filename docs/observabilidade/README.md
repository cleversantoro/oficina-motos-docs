# Observabilidade — OficinaMotos.API

Esta pasta centraliza a documentação, o plano de implementação e o acompanhamento (checklist) da evolução de observabilidade da `OficinaMotos.API`, integrada à stack Docker **`monitoring`** (`C:\Projetos\Monitoring`).

## Arquitetura de Observabilidade

| Pilar | Na API (`OficinaMotos.API`) | Na Stack Docker (`C:\Projetos\Monitoring`) |
| :--- | :--- | :--- |
| **Logs Estruturados** | Serilog (`Console` + envio via OTLP/Loki) | `otel-collector` (`:4317` / `:4318`) → **Loki** (`:3100`) → **Grafana** (`:3000`) |
| **Tracing Distribuído** | OpenTelemetry (`AspNetCore`, `HttpClient`, `EF Core`, `OTLP`) | `otel-collector` (`:4317`) → **Tempo** (`:3200`) → **Grafana** (`:3000`) |
| **Métricas** | OpenTelemetry (`AspNetCore`, `HttpClient`, `Runtime`, `Business`, `OTLP` + `/metrics`) | `otel-collector` (`:8889`) → **Prometheus** (`:9090`) → **Grafana** (`:3000`) |

## Documentos e Automações

- **Stack Docker (`monitoring`) e Configurações**: [stack-docker-monitoring.md](./stack-docker-monitoring.md)
- **Plano e Checklist de Progresso**: [plano-observabilidade.md](./plano-observabilidade.md)
- **Agente de Acompanhamento**: `.agents/agents/observabilidade-api.md`
- **Skill de Implementação**: `.agents/skills/observabilidade-api/SKILL.md`

## Como usar no dia a dia

1. Garanta que a stack Docker esteja no ar (`docker compose -f C:\Projetos\Monitoring\docker-compose.yml up -d`).
2. Chame o agente `observabilidade-api` (ex.: *"verificar status da observabilidade"* ou *"implementar próximo ponto de observabilidade"*).
3. O agente lê [plano-observabilidade.md](./plano-observabilidade.md), valida no código-fonte e na stack `monitoring` o que já está concluído, atualiza os checks (`[x]` / `[ ]`) e segue a skill `observabilidade-api` para executar o próximo item pendente.
