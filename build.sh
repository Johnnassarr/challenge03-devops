#!/bin/bash

set -e

# =============================================================================
# CHALLENGE 3 - DevOps & Cloud Computing
# Script de Build e Push para Azure Container Registry (ACR)
# =============================================================================

# Configurações
export RM=556221
export AZURE_RG=rg-challenge3-rm${RM}
export ACR_NAME=acrchallenge3rm${RM}
export ACR_LOGIN_SERVER=${ACR_NAME}.azurecr.io
export IMAGE_NAME=mottu-api
export DB_IMAGE_NAME=mottu-db
export IMAGE_TAG=v1.0
export LOCATION="East US"

echo ""
echo "========================================================================="
echo "  CHALLENGE 3 - Build e Push para Azure Container Registry"
echo "========================================================================="
echo "  RM: ${RM}"
echo "  Resource Group: ${AZURE_RG}"
echo "  ACR: ${ACR_NAME}"
echo "  Location: ${LOCATION}"
echo "  Imagem App: ${IMAGE_NAME}:${IMAGE_TAG}"
echo "  Imagem DB: ${DB_IMAGE_NAME}:${IMAGE_TAG}"
echo "========================================================================="
echo ""

# [1/8] Verificando pré-requisitos
echo "[1/8] Verificando pré-requisitos..."

if ! command -v az &> /dev/null; then
    echo "ERRO: Azure CLI não está instalado!"
    exit 1
fi

if ! command -v docker &> /dev/null; then
    echo "ERRO: Docker não está instalado!"
    exit 1
fi

if ! docker info &> /dev/null; then
    echo "ERRO: Docker daemon não está rodando!"
    exit 1
fi

echo "Pré-requisitos verificados."
echo ""

# [2/8] Verificando login no Azure
echo "[2/8] Verificando login no Azure..."

if ! az account show &> /dev/null; then
    echo "Não logado no Azure CLI. Execute: az login"
    exit 1
fi

ACCOUNT_NAME=$(az account show --query "name" -o tsv)
echo "Logado no Azure CLI"
echo "Conta: ${ACCOUNT_NAME}"
echo ""

# [3/8] Criando Resource Group
echo "[3/8] Criando Resource Group..."

if az group show --name "${AZURE_RG}" &> /dev/null; then
    echo "Resource Group já existe"
else
    az group create \
        --name "${AZURE_RG}" \
        --location "${LOCATION}" \
        --output table
    echo "Resource Group criado"
fi
echo ""

# [4/8] Criando Azure Container Registry
echo "[4/8] Criando Azure Container Registry..."

if az acr show --name "${ACR_NAME}" --resource-group "${AZURE_RG}" &> /dev/null; then
    echo "ACR já existe"
else
    az acr create \
        --resource-group "${AZURE_RG}" \
        --name "${ACR_NAME}" \
        --sku Basic \
        --admin-enabled true \
        --output table
    
    echo "Aguardando ACR ficar disponível..."
    for i in {1..10}; do
        if az acr show --name "${ACR_NAME}" --resource-group "${AZURE_RG}" &> /dev/null; then
            echo "ACR criado e disponível"
            break
        fi
        echo "Tentativa ${i}/10..."
        sleep 5
    done
fi
echo ""

# [5/8] Login no ACR
echo "[5/8] Fazendo login no ACR..."

if az acr login --name "${ACR_NAME}"; then
    echo "Login no ACR via Azure CLI realizado"
else
    echo "Tentando login alternativo com credenciais admin..."
    ACR_USERNAME=$(az acr credential show --name "${ACR_NAME}" --query "username" -o tsv)
    ACR_PASSWORD=$(az acr credential show --name "${ACR_NAME}" --query "passwords[0].value" -o tsv)
    echo "${ACR_PASSWORD}" | docker login "${ACR_LOGIN_SERVER}" --username "${ACR_USERNAME}" --password-stdin
    echo "Login no ACR via Docker realizado"
fi
echo ""

# [6/8] Build das imagens Docker
echo "[6/8] Fazendo build das imagens Docker..."
echo ""

echo "Building: ${IMAGE_NAME}:${IMAGE_TAG} (Aplicação Java Spring Boot)"
docker build \
    -t "${IMAGE_NAME}:${IMAGE_TAG}" \
    -f Dockerfile \
    .

echo ""
echo "Building: ${DB_IMAGE_NAME}:${IMAGE_TAG} (PostgreSQL Database)"
docker build \
    -t "${DB_IMAGE_NAME}:${IMAGE_TAG}" \
    -f Dockerfile.postgres \
    .

echo ""
echo "Build das imagens concluído"
echo ""

# [7/8] Tag das imagens para o ACR
echo "[7/8] Criando tags das imagens para o ACR..."

docker tag "${IMAGE_NAME}:${IMAGE_TAG}" "${ACR_LOGIN_SERVER}/${IMAGE_NAME}:${IMAGE_TAG}"
docker tag "${DB_IMAGE_NAME}:${IMAGE_TAG}" "${ACR_LOGIN_SERVER}/${DB_IMAGE_NAME}:${IMAGE_TAG}"

echo "Tags criadas:"
echo "  ${ACR_LOGIN_SERVER}/${IMAGE_NAME}:${IMAGE_TAG}"
echo "  ${ACR_LOGIN_SERVER}/${DB_IMAGE_NAME}:${IMAGE_TAG}"
echo ""

# [8/8] Push das imagens para o ACR
echo "[8/8] Fazendo push das imagens para o ACR..."
echo ""

echo "Pushing: ${ACR_LOGIN_SERVER}/${IMAGE_NAME}:${IMAGE_TAG}"
docker push "${ACR_LOGIN_SERVER}/${IMAGE_NAME}:${IMAGE_TAG}"

echo ""
echo "Pushing: ${ACR_LOGIN_SERVER}/${DB_IMAGE_NAME}:${IMAGE_TAG}"
docker push "${ACR_LOGIN_SERVER}/${DB_IMAGE_NAME}:${IMAGE_TAG}"

echo ""
echo "Push concluído"
echo ""

# Verificação final
echo "========================================================================="
echo "  VERIFICAÇÃO FINAL"
echo "========================================================================="
echo ""
echo "Repositórios no ACR:"
az acr repository list --name "${ACR_NAME}" --output table

echo ""
echo "Tags da imagem ${IMAGE_NAME}:"
az acr repository show-tags --name "${ACR_NAME}" --repository "${IMAGE_NAME}" --output table

echo ""
echo "Tags da imagem ${DB_IMAGE_NAME}:"
az acr repository show-tags --name "${ACR_NAME}" --repository "${DB_IMAGE_NAME}" --output table

echo ""
echo "========================================================================="
echo "  BUILD E PUSH CONCLUÍDOS COM SUCESSO"
echo "========================================================================="
echo ""
echo "Resumo:"
echo "  Resource Group: ${AZURE_RG}"
echo "  ACR: ${ACR_NAME}"
echo "  Login Server: ${ACR_LOGIN_SERVER}"
echo ""
echo "Imagens Publicadas:"
echo "  ${ACR_LOGIN_SERVER}/${IMAGE_NAME}:${IMAGE_TAG}"
echo "  ${ACR_LOGIN_SERVER}/${DB_IMAGE_NAME}:${IMAGE_TAG}"
echo ""
echo "Próximo passo: Execute ./deploy-yaml.sh"
echo ""
echo "========================================================================="
echo ""
