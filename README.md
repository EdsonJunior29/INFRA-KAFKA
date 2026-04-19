# 🏗️ Infra — Infraestrutura Compartilhada

Infraestrutura compartilhada entre todos os projetos do ecossistema de microsserviços.
Organizada em perfis para economizar memória RAM durante o desenvolvimento.

---

## 📋 Pré-requisitos

- [Docker](https://www.docker.com/) instalado
- [Docker Compose](https://docs.docker.com/compose/) instalado
- Mínimo **2GB de RAM** disponível para o perfil `core`

---

## 🚀 Como subir

```bash
# 1. Clone o repositório
git clone https://github.com/EdsonJunior29/INFRA-KAFKA.git
cd infra

# 2. Copie o arquivo de variáveis de ambiente
cp .env.example .env

# 3. Preencha as variáveis no .env com seus valores
nano .env

# 4. Suba o perfil desejado (veja perfis abaixo)
docker compose --profile core up -d
```

> **⚠️ Importante:** A infra deve ser iniciada **antes** de qualquer outro projeto, pois ela cria a rede `notification_network` que todos os outros projetos utilizam.

---

## 🎯 Perfis disponíveis

A infra é dividida em perfis para economizar memória RAM. Suba apenas o que precisar no momento.

| Perfil    | Serviços                                    | RAM estimada | Quando usar             |
| --------- | ------------------------------------------- | ------------ | ----------------------- |
| `core`    | Kafka, PostgreSQL, Redis, pgAdmin, Kafka UI | ~1.5GB       | Desenvolvimento diário  |
| `gateway` | Kong, Kong Manager                          | ~512MB       | Configurar API Gateway  |
| `auth`    | Keycloak                                    | ~768MB       | Configurar autenticação |
| `search`  | Elasticsearch, Debezium                     | ~1GB         | Configurar busca e CDC  |

### Comandos por fase

```bash
# Desenvolvimento diário (só o essencial)
docker compose --profile core up -d

# Core + API Gateway
docker compose --profile core --profile gateway up -d

# Core + Autenticação
docker compose --profile core --profile auth up -d

# Core + Busca e CDC
docker compose --profile core --profile search up -d

# Tudo junto
docker compose --profile core --profile gateway --profile auth --profile search up -d
```

---

## 📦 Serviços disponíveis

### Perfil `core`

| Serviço        | Descrição                      | Porta  |
| -------------- | ------------------------------ | ------ |
| **Kafka**      | Broker de mensagens            | `9092` |
| **Kafka UI**   | Interface visual do Kafka      | `8081` |
| **PostgreSQL** | Banco de dados relacional      | `5432` |
| **pgAdmin**    | Interface visual do PostgreSQL | `5050` |
| **Redis**      | Cache e rate limiting          | `6380` |

### Perfil `gateway`

| Serviço          | Descrição                            | Porta                        |
| ---------------- | ------------------------------------ | ---------------------------- |
| **Kong**         | API Gateway — ponto de entrada único | `80` (proxy), `8444` (admin) |
| **Kong Manager** | Interface visual do Kong (Konga)     | `8445`                       |

### Perfil `auth`

| Serviço      | Descrição                       | Porta  |
| ------------ | ------------------------------- | ------ |
| **Keycloak** | Autenticação centralizada (SSO) | `8080` |

### Perfil `search`

| Serviço           | Descrição       | Porta  |
| ----------------- | --------------- | ------ |
| **Elasticsearch** | Busca full-text | `9200` |
| **Kafka Connect** | Debezium CDC    | `8083` |

---

## 🔍 Acessando os serviços

### Kafka UI

Acesse em: `http://localhost:8081`

Permite visualizar:

- Tópicos criados
- Mensagens em cada tópico
- Consumer groups e lag
- Partitions e offsets

### pgAdmin

Acesse em: `http://localhost:5050`

Login com as credenciais do seu `.env`. Para conectar ao banco:

- **Host:** `postgres`
- **Port:** `5432`
- **Database:** valor de `DB_DATABASE`
- **Username:** valor de `DB_USERNAME`
- **Password:** valor de `DB_PASSWORD`

### Kong Admin API

Acesse em: `http://localhost:8444`

Para registrar um microsserviço no Kong:

```bash
# 1. Cria o service
curl -X POST http://localhost:8444/services \
  -d name=notification-center \
  -d url=http://notification-center-nginx:80

# 2. Cria a route
curl -X POST http://localhost:8444/services/notification-center/routes \
  -d "paths[]=/api/v1/notifications"
```

### Kong Manager (Konga)

Acesse em: `http://localhost:8445`

Interface visual para gerenciar services, routes e plugins do Kong.

### Keycloak

Acesse em: `http://localhost:8080`

Login com as credenciais `KEYCLOAK_ADMIN_USER` e `KEYCLOAK_ADMIN_PASSWORD` do seu `.env`.

### Elasticsearch

Acesse em: `http://localhost:9200`

```bash
# Verifica status do cluster
curl http://localhost:9200/_cluster/health

# Lista índices
curl http://localhost:9200/_cat/indices
```

### Debezium (Kafka Connect)

Acesse em: `http://localhost:8083`

Para registrar o conector do PostgreSQL:

```bash
curl -X POST http://localhost:8083/connectors \
  -H "Content-Type: application/json" \
  -d '{
    "name": "notifications-connector",
    "config": {
      "connector.class": "io.debezium.connector.postgresql.PostgresConnector",
      "database.hostname": "postgres",
      "database.port": "5432",
      "database.dbname": "notifications_db",
      "table.include.list": "public.notifications",
      "topic.prefix": "db"
    }
  }'
```

---

## 📨 Tópicos Kafka criados automaticamente

| Tópico                 | Partitions | Descrição                                  |
| ---------------------- | ---------- | ------------------------------------------ |
| `notifications`        | 4          | Tópico principal de notificações           |
| `notifications.status` | 4          | Status de entrega via webhooks             |
| `notifications.dlq`    | 2          | Dead Letter Queue — mensagens que falharam |

Os tópicos são criados automaticamente pelo container `init-kafka` ao subir o ambiente.

---

## 🌐 Rede Docker

A rede `notification_network` é criada por esta infra e compartilhada com todos os outros projetos.

Para conectar um novo projeto à rede, adicione no `docker-compose.yml` do projeto:

```yaml
networks:
  notification_network:
    external: true
```

---

## 🛑 Como parar

```bash
# Para os containers mas mantém os dados
docker compose --profile core down

# Para todos os perfis
docker compose --profile core --profile gateway --profile auth --profile search down

# Para e apaga todos os dados (volumes)
docker compose --profile core --profile gateway --profile auth --profile search down -v
```

> **⚠️ Atenção:** `down -v` apaga todos os dados do banco e do Kafka. Use com cuidado.

---

## 📁 Estrutura de pastas

```
infra/
├── docker-compose.yml      # Orquestração dos containers
├── .env                    # Variáveis de ambiente (não versionado)
├── .env.example            # Exemplo de variáveis de ambiente
└── docker/
    ├── kafka/
    │   └── init-kafka.sh   # Script que cria os tópicos automaticamente
    └── postgres/
        └── init.sql        # Script de inicialização do banco
```

---

## 🔗 Projetos que utilizam esta infra

- [notification-center](https://github.com/EdsonJunior29/notification-center) — Central de notificações
- [salon-api](https://github.com/EdsonJunior29/salon-api) — API do salão de beleza
