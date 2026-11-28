# Plano de Implementação — Observabilidade da API

> **Fonte única de progresso** lida e atualizada pelo agente `.agents/agents/observabilidade-api.md` usando os procedimentos de `.agents/skills/observabilidade-api/SKILL.md` e a stack Docker documentada em [stack-docker-monitoring.md](./stack-docker-monitoring.md).

## Resumo de Progresso

| # | Ponto de Atenção | Prioridade | Status |
| :-: | :--- | :---: | :---: |
| 1 | Health Checks (`/health`, `/health/live`, `/health/ready` + MySQL) | Alta | Pendente |
| 2 | Autorização e segurança do endpoint `/metrics` (Prometheus) | Alta | Pendente |
| 3 | Correlação Logs ↔ Traces (`TraceId` / `SpanId` no Serilog) | Média | Pendente |
| 4 | Métricas de Runtime (.NET CLR/GC) e Métricas de Negócio | Média | Pendente |
| 5 | Atualização de segurança dos pacotes OpenTelemetry (`NU1902`) | Alta | Pendente |
| 6 | Integração ponta a ponta com a stack Docker `monitoring` (`C:\Projetos\Monitoring`) | Alta | Pendente |

---

## Checklist Detalhado

### Ponto 1 — Health Checks (Liveness & Readiness + MySQL)
- [ ] **OBS-01** Implementar Health Checks na `OficinaMotos.API`
  - **Objetivo**: expor endpoints de saúde para monitoramento, Docker/Kubernetes e diagnóstico de conectividade com o banco MySQL (`oficina_db_new`).
  - **Arquivos alvo**:
    - `oficina-motos-api/src/OficinaMotos.API/OficinaMotos.API.csproj`
    - `oficina-motos-api/src/OficinaMotos.API/Program.cs`
  - **Critério de conclusão (Check)**:
    - `AddHealthChecks()` registrado com check de liveness (`self`) e check do `OficinaContext` (`mysql-db`).
    - Endpoints `/health`, `/health/live` e `/health/ready` mapeados com `.AllowAnonymous()` e retorno JSON estruturado.
    - `dotnet build` sem erros.

### Ponto 2 — Autorização do Endpoint `/metrics` (Prometheus)
- [ ] **OBS-02** Permitir coleta do Prometheus em `/metrics` respeitando a `FallbackPolicy`
  - **Objetivo**: evitar `401 Unauthorized` quando o Prometheus (ou diagnóstico local) acessar `/metrics`, mantendo segurança adequada para produção.
  - **Arquivos alvo**:
    - `oficina-motos-api/src/OficinaMotos.API/Program.cs`
    - `oficina-motos-api/src/OficinaMotos.API/appsettings.json`
    - `oficina-motos-api/src/OficinaMotos.API/appsettings.Development.json`
  - **Critério de conclusão (Check)**:
    - `app.MapPrometheusScrapingEndpoint()` configurado com `.AllowAnonymous()` (ou política dedicada para scraping interno).
    - `GET /metrics` retorna `200 OK` com métricas em formato Prometheus quando `OpenTelemetry:EnablePrometheus` for `true`.

### Ponto 3 — Correlação Logs ↔ Traces (`TraceId` e `SpanId` no Serilog)
- [ ] **OBS-03** Injetar `TraceId` e `SpanId` nos logs estruturados do Serilog
  - **Objetivo**: permitir navegar diretamente de um log no **Loki/Grafana** (e Console) para o trace correspondente no **Tempo/Grafana**.
  - **Arquivos alvo**:
    - `oficina-motos-api/src/OficinaMotos.API/Observability/ActivityEnricher.cs`
    - `oficina-motos-api/src/OficinaMotos.API/Program.cs`
  - **Critério de conclusão (Check)**:
    - Cada log emitido dentro de uma requisição HTTP contém `TraceId` e `SpanId` provenientes de `System.Diagnostics.Activity.Current`.
    - `app.UseSerilogRequestLogging(...)` inclui `TraceId` e `SpanId` no `DiagnosticContext`.
    - `dotnet build` sem erros.

### Ponto 4 — Métricas de Runtime (.NET) e Métricas de Negócio
- [ ] **OBS-04** Adicionar instrumentação de Runtime (.NET) e `Meter` customizado de domínio
  - **Objetivo**: monitorar saúde da CLR (GC, memória, ThreadPool) e KPIs operacionais da oficina (OS criadas, OS concluídas, pagamentos) no **Prometheus/Grafana** via `otel-collector`.
  - **Arquivos alvo**:
    - `oficina-motos-api/src/OficinaMotos.API/OficinaMotos.API.csproj`
    - `oficina-motos-api/src/OficinaMotos.API/Program.cs`
    - `oficina-motos-api/src/OficinaMotos.Application/Observability/OficinaMetrics.cs`
    - `oficina-motos-api/src/OficinaMotos.Application/Services/OrdemServico/OrdemServicoService.cs`
  - **Critério de conclusão (Check)**:
    - Pacote `OpenTelemetry.Instrumentation.Runtime` instalado e `metrics.AddRuntimeInstrumentation()` registrado em `Program.cs`.
    - `Meter` `"OficinaMotos.Business"` registrado com `metrics.AddMeter("OficinaMotos.Business")`.
    - Contadores de negócio (`oficina_os_criadas_total`, `oficina_os_concluidas_total`, `oficina_pagamentos_registrados_total`, `oficina_pagamentos_valor_total`) emitidos em `OrdemServicoService`.
    - `dotnet build` sem erros.

### Ponto 5 — Atualização de Segurança dos Pacotes OpenTelemetry (`NU1902`)
- [ ] **OBS-05** Eliminar os avisos `NU1902` de vulnerabilidade no `OpenTelemetry.Exporter.OpenTelemetryProtocol`
  - **Objetivo**: atualizar os pacotes `OpenTelemetry*` nos projetos afetados (`API`, `Application`, `Infrastructure`) para uma versão livre das vulnerabilidades (`GHSA-4625-4j76-fww9`, `GHSA-mr8r-92fq-pj8p`, `GHSA-q834-8qmm-v933`).
  - **Arquivos alvo**:
    - `oficina-motos-api/src/OficinaMotos.API/OficinaMotos.API.csproj`
    - `oficina-motos-api/src/OficinaMotos.Application/OficinaMotos.Application.csproj`
    - `oficina-motos-api/src/OficinaMotos.Infrastructure/OficinaMotos.Infrastructure.csproj`
  - **Critério de conclusão (Check)**:
    - Pacote `OpenTelemetry.Exporter.OpenTelemetryProtocol` (e família `OpenTelemetry*` compatível) atualizado.
    - `dotnet restore` e `dotnet build` executam com **0 avisos `NU1902`** e **0 erros**.

### Ponto 6 — Integração com a Stack Docker `monitoring` (`C:\Projetos\Monitoring`)
- [ ] **OBS-06** Conectar Logs, Métricas e Traces da API ao `otel-collector` → Prometheus / Tempo / Loki / Grafana
  - **Objetivo**: usar integralmente o projeto Docker em `C:\Projetos\Monitoring` (substituindo sinks não usados como Seq/Elasticsearch por envio via OTLP para o `otel-collector`), garantindo que os 3 pilares cheguem ao Grafana (`http://localhost:3000`).
  - **Arquivos alvo**:
    - `oficina-motos-api/src/OficinaMotos.API/appsettings.Development.json` (definir `OpenTelemetry:OtlpEndpoint` = `http://localhost:4317`)
    - `oficina-motos-api/src/OficinaMotos.API/appsettings.json` (alinhar sinks do Serilog com a stack `monitoring`)
    - `oficina-motos-api/src/OficinaMotos.API/Program.cs` (exportação de logs via OTLP para o `otel-collector`)
    - `C:\Projetos\Monitoring\otel\config.yml` (adicionar exporter `otlphttp/loki` no pipeline `logs`)
    - `C:\Projetos\Monitoring\loki\config.yml` (habilitar `allow_structured_metadata: true` para OTLP)
    - `C:\Projetos\Monitoring\grafana\provisioning\datasources\datasources.yml` (provisionar Prometheus, Tempo e Loki com correlação Trace ↔ Logs)
  - **Critério de conclusão (Check)**:
    - `appsettings.Development.json` aponta `OpenTelemetry:OtlpEndpoint` para `http://localhost:4317`.
    - Traces da API aparecem no **Tempo** / Grafana.
    - Métricas da API aparecem em `http://localhost:8889/metrics` e no **Prometheus** (`http://localhost:9090`).
    - Logs da API chegam ao **Loki** (`http://localhost:3100`) com `TraceId` correlacionado ao Tempo no **Grafana** (`http://localhost:3000`).

---

## Histórico de Execução

| Data | Ponto | Ação Realizada | Responsável |
| :--- | :--- | :--- | :--- |
| 2026-11-28 | — | Criação do plano inicial, skill e agente de observabilidade | Antigravity |
| 2026-11-28 | OBS-06 | Documentação da stack Docker `monitoring` (`C:\Projetos\Monitoring`) e inclusão do ponto `OBS-06` | Antigravity |
