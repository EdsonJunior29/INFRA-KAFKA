#!/bin/bash

# ============================================================
# init-kafka.sh
# Script de inicialização do Kafka
# Executado automaticamente pelo container init-kafka ao subir o ambiente
#
# Responsabilidade: criar todos os tópicos necessários no Kafka
# Este script roda UMA ÚNICA VEZ e encerra (restart: "no" no docker-compose)
#
# Por que criar tópicos aqui e não deixar o Kafka criar automaticamente?
# Com KAFKA_CFG_AUTO_CREATE_TOPICS_ENABLE=false, temos controle total:
# - definimos o número de partitions de cada tópico
# - definimos o fator de replicação
# - evitamos criação acidental de tópicos com nomes errados
# ============================================================

# Endereço do broker Kafka dentro da network do Docker
# Usa o hostname "kafka" (nome do container) e a porta 9092
KAFKA_BROKER="kafka:9092"

echo "========================================"
echo "Aguardando Kafka estar pronto..."
echo "========================================"

# Aguarda o Kafka estar totalmente pronto para aceitar conexões
# O healthcheck do docker-compose já garante isso, mas este sleep
# adiciona uma margem de segurança extra para evitar race conditions
sleep 5

echo "========================================"
echo "Criando tópicos..."
echo "========================================"

# ============================================================
# TÓPICO: notifications
# Tópico principal — recebe todas as notificações a serem enviadas
#
# --partitions 4: 4 partitions para processamento paralelo
#   → permite até 4 consumers lendo ao mesmo tempo
#   → cada tenant+canal vai para uma partition específica (via partition key)
#
# --replication-factor 1: 1 réplica (suficiente para desenvolvimento)
#   → em produção usar 3 para alta disponibilidade
#
# --if-not-exists: não gera erro se o tópico já existir
#   → seguro para rodar o script mais de uma vez
# ============================================================
/opt/kafka/bin/kafka-topics.sh --create \
  --bootstrap-server $KAFKA_BROKER \
  --topic notifications \
  --partitions 4 \
  --replication-factor 1 \
  --if-not-exists

# ============================================================
# TÓPICO: notifications.status
# Recebe eventos de status de entrega vindos dos webhooks
# Ex: WhatsApp confirma que mensagem foi lida → publica aqui
# Outros sistemas (salon-api, clinic-api) consomem deste tópico
# para saber se suas notificações foram entregues/lidas
# ============================================================
/opt/kafka/bin/kafka-topics.sh --create \
  --bootstrap-server $KAFKA_BROKER \
  --topic notifications.status \
  --partitions 4 \
  --replication-factor 1 \
  --if-not-exists

# ============================================================
# TÓPICO: notifications.dlq
# Dead Letter Queue — recebe mensagens que falharam 3 vezes
# Permite analisar e reprocessar manualmente mensagens problemáticas
# Usa 2 partitions pois o volume esperado é menor
# ============================================================
/opt/kafka/bin/kafka-topics.sh --create \
  --bootstrap-server $KAFKA_BROKER \
  --topic notifications.dlq \
  --partitions 2 \
  --replication-factor 1 \
  --if-not-exists

echo "========================================"
echo "Tópicos criados com sucesso!"
echo "Listando todos os tópicos disponíveis:"
echo "========================================"

# Lista todos os tópicos criados para confirmar que tudo está certo
# Você vai ver a lista no log do container init-kafka
/opt/kafka/bin/kafka-topics.sh --list --bootstrap-server $KAFKA_BROKER

echo "========================================"
echo "Init-kafka finalizado!"
echo "========================================"