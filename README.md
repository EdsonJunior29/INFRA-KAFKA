# 🏗️ Infra — Infraestrutura Compartilhada

Infraestrutura compartilhada entre os projetos do ecossistema de microsserviços.

Organizada em Profiles para permitir iniciar somente os serviços necessários durante o desenvolvimento, economizando memória RAM e recursos da máquina.

---

## 📋 Pré-requisitos

- [Docker](https://www.docker.com/) instalado.
- [Docker Compose](https://docs.docker.com/compose/) instalado.
- Arquivo `.env` configurado.
- Rede Docker `notification_network` criada.

---

## 🚀 Como configurar

```bash
# 1. Clone o repositório
git clone git@github.com:EdsonJunior29/INFRA-KAFKA.git

# 2. Entre na pasta
cd INFRA-KAFKA

# 3. Copie o arquivo de variáveis de ambiente
cp .env.example .env

# 4. Configure as variáveis de ambiente
nano .env

# 5. Crie a rede compartilhada, caso ainda não exista
docker network inspect notification_network >/dev/null 2>&1 || docker network create notification_network
```

> **⚠️ Importante:** A infraestrutura utiliza a rede externa `notification_network`, compartilhada entre os projetos. Ela precisa existir antes de iniciar os containers.

---

## 🎯 Profiles disponíveis

A infraestrutura está dividida em Profiles independentes. Inicie somente os serviços necessários para o projeto em desenvolvimento.

| Profile | Serviços | Quando utilizar |
|---|---|---|
| `database` | PostgreSQL | Banco de dados relacional |
| `database-tools` | pgAdmin | Administração do PostgreSQL |
| `cache` | Redis | Cache, sessões e rate limiting |
| `messaging` | Kafka, Init-Kafka e Kafka UI | Mensageria e processamento assíncrono |
| `gateway` | Kong, Kong DB, Kong Migration e Kong Manager | API Gateway |
| `auth` | Keycloak e Keycloak DB | Autenticação e SSO |
| `search` | Elasticsearch e Kafka Connect (Debezium) | Busca e Change Data Capture (CDC) |

### Comandos por Profile

```bash
# Somente PostgreSQL
docker compose --profile database up -d

# PostgreSQL + pgAdmin
docker compose --profile database --profile database-tools up -d

# PostgreSQL + Redis
docker compose --profile database --profile cache up -d

# Somente mensageria
docker compose --profile messaging up -d

# API Gateway
docker compose --profile gateway up -d

# Autenticação
docker compose --profile auth up -d

# Elasticsearch
docker compose --profile search up -d
```

### Combinações para desenvolvimento

```bash
# Banco de dados + ferramentas administrativas
docker compose \
  --profile database \
  --profile database-tools \
  up -d

# Banco de dados + cache + mensageria
docker compose \
  --profile database \
  --profile cache \
  --profile messaging \
  up -d

# Ambiente completo
docker compose \
  --profile database \
  --profile database-tools \
  --profile cache \
  --profile messaging \
  --profile gateway \
  --profile auth \
  --profile search \
  up -d
```

### ⚠️ Dependências entre Profiles

Alguns serviços dependem de recursos disponibilizados por outros Profiles.

O Kafka Connect (Debezium), por exemplo, depende do PostgreSQL e do Kafka.

Para iniciá-lo corretamente:

```bash
docker compose \
  --profile database \
  --profile messaging \
  --profile search \
  up -d
```

O pgAdmin também deve ser iniciado junto com o Profile `database` para acessar o PostgreSQL.

---

## 📦 Serviços disponíveis

### Profile `database`

| Serviço | Descrição | Porta |
|---|---|---|
| **PostgreSQL** | Banco de dados relacional | `5432` |

### Profile `database-tools`

| Serviço | Descrição | Porta |
|---|---|---|
| **pgAdmin** | Interface visual para administrar o PostgreSQL | `5050` |

### Profile `cache`

| Serviço | Descrição | Porta |
|---|---|---|
| **Redis** | Cache e rate limiting | `6380` |

### Profile `messaging`

| Serviço | Descrição | Porta |
|---|---|---|
| **Kafka** | Broker de mensagens | `9092` |
| **Kafka UI** | Interface visual do Kafka | `8081` |
| **Init-Kafka** | Criação automática dos tópicos | - |

### Profile `gateway`

| Serviço | Descrição | Porta |
|---|---|---|
| **Kong** | API Gateway | `80` (proxy), `8444` (admin) |
| **Kong DB** | PostgreSQL dedicado ao Kong | Interna |
| **Kong Migration** | Inicialização do banco do Kong | - |
| **Kong Manager** | Interface visual do Kong (Konga) | `8445` |

### Profile `auth`

| Serviço | Descrição | Porta |
|---|---|---|
| **Keycloak** | Autenticação centralizada (SSO) | `8080` |
| **Keycloak DB** | PostgreSQL dedicado ao Keycloak | Interna |

### Profile `search`

| Serviço | Descrição | Porta |
|---|---|---|
| **Elasticsearch** | Busca full-text e indexação | `9200` |
| **Kafka Connect** | Integração Debezium / CDC | `8083` |

> **Observação:** O Kafka Connect também necessita dos Profiles `database` e `messaging`.

---

## 🔍 Acessando os serviços

### Kafka UI

Acesse:

http://localhost:8081

Permite visualizar:

- Tópicos criados.
- Mensagens em cada tópico.
- Consumer Groups e lag.
- Partitions e offsets.

### pgAdmin

Acesse:

http://localhost:5050

Faça login com as credenciais definidas no `.env`.

Para conectar ao PostgreSQL:

| Campo | Valor |
|---|---|
| Host | `postgres` |
| Port | `5432` |
| Database | Valor de `DB_DATABASE` |
| Username | Valor de `DB_USERNAME` |
| Password | Valor de `DB_PASSWORD` |

> **Importante:** Como o pgAdmin está dentro do Docker, utilize `postgres` como Host, e não `localhost`.

### Redis

Porta:

`6380`

A porta interna do container é `6379`.

### Kong Admin API

Acesse:

http://localhost:8444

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

Acesse:

http://localhost:8445

Interface visual para gerenciar Services, Routes e Plugins do Kong.

### Keycloak

Acesse:

http://localhost:8080

Login com as credenciais `KEYCLOAK_ADMIN_USER` e `KEYCLOAK_ADMIN_PASSWORD` definidas no `.env`.

### Elasticsearch

Acesse:

http://localhost:9200

```bash
# Verifica status do cluster
curl http://localhost:9200/_cluster/health

# Lista índices
curl http://localhost:9200/_cat/indices
```

### Debezium (Kafka Connect)

Acesse:

http://localhost:8083

Para registrar um conector PostgreSQL:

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

Os tópicos são criados pelo container `init-kafka` quando o Profile `messaging` é iniciado.

| Tópico | Partitions | Descrição |
|---|---:|---|
| `notifications` | 4 | Tópico principal de notificações |
| `notifications.status` | 4 | Status de entrega via webhooks |
| `notifications.dlq` | 2 | Dead Letter Queue — mensagens que falharam |

---

## 🌐 Rede Docker

A rede `notification_network` é compartilhada entre a infraestrutura e os demais projetos.

Ela é declarada como uma rede externa no Docker Compose.

Para verificar se existe:

```bash
docker network inspect notification_network
```

Caso ainda não exista:

```bash
docker network create notification_network
```

Para conectar um novo projeto à rede, adicione ao `docker-compose.yml`:

```yaml
networks:
  notification_network:
    external: true
    name: notification_network
```

---

## 🛑 Como parar os serviços

### Parar serviços específicos

```bash
# PostgreSQL
docker compose stop postgres

# pgAdmin
docker compose stop pgadmin

# Redis
docker compose stop redis

# Kafka e ferramentas relacionadas
docker compose stop kafka init-kafka kafka-ui
```

### Parar e remover os containers

```bash
# Remove os containers do ambiente de banco
docker compose --profile database --profile database-tools down
```

Para remover os containers de todos os Profiles:

```bash
docker compose \
  --profile database \
  --profile database-tools \
  --profile cache \
  --profile messaging \
  --profile gateway \
  --profile auth \
  --profile search \
  down
```

> **⚠️ Atenção:** O comando `down` remove os containers e a rede padrão do projeto Compose, mas preserva os volumes nomeados.

### Apagar também os volumes

```bash
docker compose \
  --profile database \
  --profile database-tools \
  --profile cache \
  --profile messaging \
  --profile gateway \
  --profile auth \
  --profile search \
  down -v
```

> **Cuidado:** `down -v` apaga os volumes persistentes, incluindo dados do PostgreSQL, Kafka, Redis, Kong, Keycloak e Elasticsearch. Utilize somente quando realmente quiser apagar esses dados.

---

## 📁 Estrutura de pastas

```text
INFRA-KAFKA/
├── docker-compose.yml
├── .env
├── .env.example
└── docker/
    ├── kafka/
    │   └── init-kafka.sh
    └── postgres/
        └── init.sql
```

---

## 🔗 Projetos que utilizam esta infraestrutura

- [notification-center](https://github.com/EdsonJunior29/notification-center) — Central de notificações.
- [salon-api](https://github.com/EdsonJunior29/salon-api) — API do salão de beleza.

---

## 💡 Boas práticas

- Inicie somente os Profiles necessários para o projeto em desenvolvimento.
- Utilize bancos de dados separados para cada aplicação.
- Mantenha os volumes persistentes para evitar perda de dados.
- Não compartilhe credenciais entre ambientes de desenvolvimento e produção.
- Utilize a rede `notification_network` para comunicação entre os containers.
- Evite iniciar serviços pesados, como Elasticsearch e Keycloak, quando não forem necessários.

**Objetivo:** manter uma infraestrutura compartilhada, modular e escalável, permitindo que cada projeto utilize somente os recursos necessários.
