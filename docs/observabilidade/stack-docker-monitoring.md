# Stack Docker de Observabilidade (`monitoring`)

A stack oficial de observabilidade utilizada pelo projeto **OficinaMotos.API** está localizada em:
- **Diretório do projeto Docker**: `C:\Projetos\Monitoring`
- **Arquivo Compose**: `C:\Projetos\Monitoring\docker-compose.yml`
- **Rede Docker**: `monitoring` (`driver: bridge`)

## Fluxo de Telemetria

```mermaid
flowchart LR
    API["OficinaMotos.API (.NET 8)"] -->|"OTLP gRPC :4317 / HTTP :4318 (Traces, Métricas, Logs)"| OTEL["otel-collector (:4317, :4318)"]
    OTEL -->|"Exposição Prometheus :8889"| PROM["Prometheus (:9090)"]
    OTEL -->|"OTLP gRPC tempo:4317"| TEMPO["Tempo (:3200)"]
    OTEL -->|"OTLP HTTP loki:3100/otlp"| LOKI["Loki (:3100)"]
    PROM --> GRAF["Grafana (:3000)"]
    TEMPO --> GRAF
    LOKI --> GRAF
```

## Serviços e Portas

| Container | Imagem | Portas (Host:Container) | URL Local | Função |
| :--- | :--- | :--- | :--- | :--- |
| `otel-collector` | `otel/opentelemetry-collector-contrib:0.166.0` | `4317:4317`, `4318:4318`, `8889:8889`, `13133:13133` | `http://localhost:13133` (health) / `http://localhost:8889/metrics` | Receptor central OTLP (gRPC e HTTP) |
| `grafana` | `grafana/grafana:13.3.2` | `3000:3000` | `http://localhost:3000` | Dashboards e exploração unificada (`admin`/`admin`) |
| `prometheus` | `prom/prometheus:v3.16.0` | `9090:9090` | `http://localhost:9090` | Armazenamento e consulta de métricas (retenção 30d) |
| `loki` | `grafana/loki:3.7.10` | `3100:3100` | `http://localhost:3100` | Agregação e consulta de logs |
| `tempo` | `grafana/tempo:3.1.1` | `3200:3200` (internas: `4317`, `4318`) | `http://localhost:3200` | Armazenamento e consulta de traces distribuídos |

---

## Configurações Detalhadas das Ferramentas

### 1. OpenTelemetry Collector (`C:\Projetos\Monitoring\otel\config.yml`)
- **Extensões**: `health_check` (`endpoint: 0.0.0.0:13133`).
- **Receivers**:
  - `otlp.protocols.grpc`: `0.0.0.0:4317`
  - `otlp.protocols.http`: `0.0.0.0:4318`
- **Processors**: `batch`.
- **Exporters**:
  - `prometheus`: expõe métricas recebidas via OTLP em `0.0.0.0:8889`.
  - `otlp_grpc/tempo`: encaminha traces para `tempo:4317` (`tls.insecure: true`).
  - `otlp_http/loki`: encaminha logs OTLP para `http://loki:3100/otlp` (`tls.insecure: true`).
  - `debug`: saída de diagnóstico no stdout do container.
- **Pipelines ativos**:
  - `metrics`: `otlp` → `batch` → `prometheus`
  - `traces`: `otlp` → `batch` → `otlp_grpc/tempo`, `debug`
  - `logs`: `otlp` → `batch` → `otlp_http/loki`, `debug`

### 2. Prometheus (`C:\Projetos\Monitoring\prometheus\prometheus.yml`)
- **Intervalo global**: `scrape_interval: 5s` e `evaluation_interval: 5s`.
- **Retenção**: `30d` (`--storage.tsdb.retention.time=30d`), reload habilitado (`--web.enable-lifecycle`).
- **Jobs configurados**:
  - `otel-collector`: coleta de `otel-collector:8889` (métricas enviadas pela API via OTLP).
  - `prometheus`: auto-monitoramento em `localhost:9090`.
- *(Opcional)* Caso deseje scrape direto da API (`/metrics`) além do OTLP, adicionar um job apontando para `host.docker.internal:<porta-da-api>`.

### 3. Loki (`C:\Projetos\Monitoring\loki\config.yml`)
- **Autenticação**: `auth_enabled: false`.
- **Portas**: HTTP `3100`, gRPC `9096`.
- **Storage**: `filesystem` (`/loki/chunks`, `/loki/rules`), schema `v13` com `store: tsdb`, índice diário (`24h`).
- **Limites**: `allow_structured_metadata: true` (habilitado para ingestão OTLP com atributos estruturados como `TraceId` e `SpanId`), `reject_old_samples: true` (`168h` / 7 dias), compactor com retenção habilitada.

### 4. Tempo (`C:\Projetos\Monitoring\tempo\tempo.yml`)
- **Porta HTTP**: `3200`.
- **Receivers OTLP internos**: gRPC `0.0.0.0:4317` e HTTP `0.0.0.0:4318` (acessíveis na rede `monitoring` por `tempo:4317` e `tempo:4318`).
- **Storage**: backend `local` em `/tmp/var/traces` (volume persistente `tempo-data`).

### 5. Grafana (`C:\Projetos\Monitoring\docker-compose.yml`)
- **Credenciais padrão**: `admin` / `admin` (variáveis `GRAFANA_ADMIN_USER` e `GRAFANA_ADMIN_PASSWORD`).
- **Tema e Fuso**: `dark`, `America/Sao_Paulo`.
- **Provisionamento**:
  - `./grafana/provisioning` → `/etc/grafana/provisioning:ro`
  - `./grafana/dashboards` → `/var/lib/grafana/dashboards:ro`
- **Datasources provisionados** (`C:\Projetos\Monitoring\grafana\provisioning\datasources\datasources.yml`):
  - **Prometheus**: `http://prometheus:9090` (default)
  - **Tempo**: `http://tempo:3200` (com `tracesToLogsV2` apontando para o `Loki`)
  - **Loki**: `http://loki:3100` (com `derivedFields` extraindo `TraceID` para navegação direta ao `Tempo`)
- **Dashboard provisionado** (`C:\Projetos\Monitoring\grafana\dashboards\oficina-motos-api.json` via `provisioning/dashboards/dashboards.yml`):
  - Pasta **Oficina Motos** → **OficinaMotos.API — Observabilidade** (`http://localhost:3000/d/oficina-motos-api`) com painéis de HTTP (RPS, erros 5xx, latência P50/P95/P99, rotas mais lentas), Negócio (`OficinaMotos.Business`), Runtime .NET (GC, ThreadPool, exceções) e Logs recentes (Loki → Tempo).

---

## Comandos Úteis

```powershell
# Subir a stack de observabilidade
docker compose -f C:\Projetos\Monitoring\docker-compose.yml up -d

# Verificar status dos containers
docker compose -f C:\Projetos\Monitoring\docker-compose.yml ps

# Ver logs do OpenTelemetry Collector
docker logs -f otel-collector

# Testar saúde do Collector
Invoke-RestMethod http://localhost:13133
```
