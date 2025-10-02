#!/bin/bash

set -e

# =============================================================================
# CHALLENGE 3 - DevOps & Cloud Computing
# Script de Deploy para Azure Container Instances (ACI)
# =============================================================================

# Configurações
export RM=556221
export AZURE_RG=rg-challenge3-rm${RM}
export ACR_NAME=acrchallenge3rm${RM}
export DB_NAME=mottu-api
export DB_USER=postgres
export DB_PASSWORD=Mottu@2025!Secure

echo ""
echo "========================================================================="
echo "  CHALLENGE 3 - Deploy em Azure Container Instances (ACI)"
echo "========================================================================="
echo "  RM: ${RM}"
echo "  Resource Group: ${AZURE_RG}"
echo "  Database: ${DB_NAME}"
echo "========================================================================="
echo ""

# [1/4] Obter credenciais do ACR
echo "[1/4] Obtendo credenciais do ACR..."
ACR_PASSWORD=$(az acr credential show --name "${ACR_NAME}" --query "passwords[0].value" -o tsv)
echo "Credenciais obtidas"
echo ""

# [2/4] Deploy do PostgreSQL
echo "[2/4] Fazendo deploy do PostgreSQL..."
echo ""

cat > aci-db-temp.yaml << EOF
apiVersion: 2021-09-01
location: eastus
name: mottu-db-aci
properties:
  containers:
  - name: postgres
    properties:
      image: ${ACR_NAME}.azurecr.io/mottu-db:v1.0
      resources:
        requests:
          cpu: 1
          memoryInGb: 1
      ports:
      - port: 5432
        protocol: TCP
      environmentVariables:
      - name: POSTGRES_DB
        value: ${DB_NAME}
      - name: POSTGRES_USER
        value: ${DB_USER}
      - name: POSTGRES_PASSWORD
        secureValue: ${DB_PASSWORD}
  osType: Linux
  restartPolicy: Always
  ipAddress:
    type: Public
    ports:
    - protocol: TCP
      port: 5432
  imageRegistryCredentials:
  - server: ${ACR_NAME}.azurecr.io
    username: ${ACR_NAME}
    password: ${ACR_PASSWORD}
tags: null
type: Microsoft.ContainerInstance/containerGroups
EOF

if az container show --resource-group "${AZURE_RG}" --name mottu-db-aci &> /dev/null; then
    echo "Removendo container DB existente..."
    az container delete --resource-group "${AZURE_RG}" --name mottu-db-aci --yes
    sleep 10
fi

echo "Criando container PostgreSQL..."
az container create \
    --resource-group "${AZURE_RG}" \
    --file aci-db-temp.yaml

echo ""
DB_IP=$(az container show --resource-group "${AZURE_RG}" --name mottu-db-aci --query "ipAddress.ip" -o tsv)
echo "PostgreSQL criado"
echo "IP do banco: ${DB_IP}"
echo ""

# [3/4] Aguardar banco ficar pronto
echo "[3/4] Aguardando banco de dados ficar pronto..."
sleep 30

for i in {1..12}; do
    STATE=$(az container show \
        --resource-group "${AZURE_RG}" \
        --name mottu-db-aci \
        --query "containers[0].instanceView.currentState.state" -o tsv)
    
    if [ "$STATE" = "Running" ]; then
        echo "Banco de dados está rodando"
        break
    fi
    
    echo "Estado: ${STATE} - Aguardando... (${i}/12)"
    sleep 5
done

sleep 20
echo ""

# [4/4] Deploy da Aplicação
echo "[4/4] Fazendo deploy da aplicação Java..."
echo ""

DB_URL="jdbc:postgresql://${DB_IP}:5432/${DB_NAME}"

cat > aci-app-temp.yaml << EOF
apiVersion: 2021-09-01
location: eastus
name: mottu-api-aci
properties:
  containers:
  - name: mottu-api
    properties:
      image: ${ACR_NAME}.azurecr.io/mottu-api:v1.0
      resources:
        requests:
          cpu: 1
          memoryInGb: 1.5
      ports:
      - port: 8080
        protocol: TCP
      environmentVariables:
      - name: SPRING_DATASOURCE_URL
        value: ${DB_URL}
      - name: SPRING_DATASOURCE_USERNAME
        value: ${DB_USER}
      - name: SPRING_DATASOURCE_PASSWORD
        secureValue: ${DB_PASSWORD}
      - name: JAVA_OPTS
        value: "-Xms512m -Xmx1024m"
  osType: Linux
  restartPolicy: Always
  ipAddress:
    type: Public
    ports:
    - protocol: TCP
      port: 8080
  imageRegistryCredentials:
  - server: ${ACR_NAME}.azurecr.io
    username: ${ACR_NAME}
    password: ${ACR_PASSWORD}
tags: null
type: Microsoft.ContainerInstance/containerGroups
EOF

if az container show --resource-group "${AZURE_RG}" --name mottu-api-aci &> /dev/null; then
    echo "Removendo container App existente..."
    az container delete --resource-group "${AZURE_RG}" --name mottu-api-aci --yes
    sleep 10
fi

echo "Criando container da aplicação..."
az container create \
    --resource-group "${AZURE_RG}" \
    --file aci-app-temp.yaml

echo ""
APP_IP=$(az container show --resource-group "${AZURE_RG}" --name mottu-api-aci --query "ipAddress.ip" -o tsv)
echo "Aplicação criada"
echo "IP da aplicação: ${APP_IP}"
echo ""

# Limpar arquivos temporários
rm -f aci-db-temp.yaml aci-app-temp.yaml

echo "========================================================================="
echo "  DEPLOY CONCLUÍDO COM SUCESSO"
echo "========================================================================="
echo ""
echo "BANCO DE DADOS (PostgreSQL):"
echo "  Container: mottu-db-aci"
echo "  IP: ${DB_IP}"
echo "  Porta: 5432"
echo "  Database: ${DB_NAME}"
echo "  Usuário: ${DB_USER}"
echo ""
echo "APLICAÇÃO (Mottu API):"
echo "  Container: mottu-api-aci"
echo "  IP: ${APP_IP}"
echo "  Porta: 8080"
echo ""
echo "========================================================================="
echo "  ACESSO À APLICAÇÃO"
echo "========================================================================="
echo ""
echo "Interface Web:"
echo "  http://${APP_IP}:8080"
echo ""
echo "API REST - Endpoints CRUD:"
echo "  Motos:        http://${APP_IP}:8080/api/moto"
echo "  Motoqueiros:  http://${APP_IP}:8080/api/motoqueiro"
echo "  Galpões:      http://${APP_IP}:8080/api/galpao"
echo "  Manutenções:  http://${APP_IP}:8080/api/manutencao"
echo ""
echo "========================================================================="
echo "  COMANDOS ÚTEIS"
echo "========================================================================="
echo ""
echo "Ver logs da aplicação:"
echo "  az container logs --resource-group ${AZURE_RG} --name mottu-api-aci"
echo ""
echo "Ver logs do banco:"
echo "  az container logs --resource-group ${AZURE_RG} --name mottu-db-aci"
echo ""
echo "Conectar ao banco via psql:"
echo "  psql -h ${DB_IP} -U ${DB_USER} -d ${DB_NAME}"
echo "  Senha: ${DB_PASSWORD}"
echo ""
echo "Remover todos os recursos:"
echo "  az group delete --name ${AZURE_RG} --yes --no-wait"
echo ""
echo "========================================================================="
echo ""
