# 🏗️ Infra — Infraestrutura Compartilhada

Infraestrutura compartilhada entre todos os projetos do ecossistema de microsserviços.
Contém o Apache Kafka, PostgreSQL, Redis, Kafka UI e pgAdmin.

---

## 📋 Pré-requisitos

- [Docker](https://www.docker.com/) instalado
- [Docker Compose](https://docs.docker.com/compose/) instalado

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

# 4. Suba os containers
docker compose up -d
```

> **⚠️ Importante:** A infra deve ser iniciada **antes** de qualquer outro projeto, pois ela cria a rede `notification_network` que todos os outros projetos utilizam.

---

## 📦 Serviços disponíveis

| Serviço | Descrição | Porta |
|---|---|---|
| **Kafka** | Broker de mensagens | `9092` |
| **Kafka UI** | Interface visual do Kafka | `8081` |
| **PostgreSQL** | Banco de dados relacional | `5432` |
| **pgAdmin** | Interface visual do PostgreSQL | `5050` |
| **Redis** | Cache e rate limiting | `6380` |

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

---

## 📨 Tópicos Kafka criados automaticamente

| Tópico | Partitions | Descrição |
|---|---|---|
| `notifications` | 4 | Tópico principal de notificações |
| `notifications.status` | 4 | Status de entrega via webhooks |
| `notifications.dlq` | 2 | Dead Letter Queue — mensagens que falharam |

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
docker compose down

# Para os containers e apaga todos os dados (volumes)
docker compose down -v
```

> **⚠️ Atenção:** `docker compose down -v` apaga todos os dados do banco e do Kafka. Use com cuidado.

---

## 📁 Estrutura de pastas

```
infra/
├── docker-compose.yml      # Orquestração dos containers
├── .env                    # Variáveis de ambiente (não versionado)
├── .env.example            # Exemplo de variáveis de ambiente
└── docker/
    └── kafka/
        └── init-kafka.sh   # Script que cria os tópicos automaticamente
```

---

## 🔗 Projetos que utilizam esta infra

- [notification-center](https://github.com/seu-usuario/notification-center) — Central de notificações
