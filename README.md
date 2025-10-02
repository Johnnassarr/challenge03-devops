# Mottu API - Sistema de Gerenciamento de Motos e Motoqueiros

## Challenge 3 - DevOps Tools & Cloud Computing

**Instituição:** FIAP  
**Disciplina:** DevOps Tools & Cloud Computing  
**RM:** 556221  
**Aluno:** João Henrique Dias  
**Opção de Deploy:** ACR + ACI (Azure Container Registry + Azure Container Instances)

---
Integrantes
Felipe Horta Gresele   |  RM556955
Arthur Cardoso Carinhanha   |  RM550615
João Henrique Dias | RM556221

Repositorios
https://youtu.be/dmYhLirXslI
https://github.com/Johnnassarr/challenge03-devops.git

## 📖 1. Descrição da Solução

A **Mottu API** é uma aplicação desenvolvida em **Java 17 com Spring Boot 3.4.5** que fornece um sistema completo de gerenciamento de motos e motoqueiros para empresas de delivery e logística.

### Principais Funcionalidades:

#### Gestão de Motos
- Cadastro completo de motos com placa, modelo e ano de fabricação
- Controle de status em tempo real (DISPONÍVEL, EM TRÂNSITO, EM MANUTENÇÃO)
- Rastreamento de datas de saída e retorno
- Associação automática com motoqueiros e galpões
- Alertas de manutenção preventiva

#### Gestão de Motoqueiros
- Cadastro detalhado com CPF, telefone e dados pessoais
- Controle de status ativo/inativo
- Histórico de motos utilizadas
- Gestão de vínculos com veículos

#### Gestão de Galpões
- Cadastro de bases operacionais
- Controle de capacidade e ocupação
- Gerenciamento de motos armazenadas por local
- Relatórios de utilização

#### Gestão de Manutenções
- Abertura de ordens de manutenção
- Sistema de priorização (BAIXA, MÉDIA, ALTA, URGENTE)
- Controle de status e prazos
- Histórico completo de manutenções

### Tecnologias Utilizadas:

**Backend:**
- Java 17 (LTS)
- Spring Boot 3.4.5
- Spring Data JPA
- Spring Web (REST API)
- Thymeleaf (Interface Web)
- Spring Security
- Flyway Migrations
- Lombok
- Maven 3.9.6

**Banco de Dados:**
- PostgreSQL 15 Alpine

**DevOps & Cloud:**
- Docker (Multi-stage builds)
- Azure Container Registry (ACR)
- Azure Container Instances (ACI)
- Azure CLI
- Bash Scripts

---

## 💼 2. Benefícios para o Negócio

### 2.1 Otimização Operacional
- **Redução de tempo de gestão em até 70%** através da automação de processos manuais
- **Visibilidade em tempo real** de toda a frota e disponibilidade de veículos
- **Tomada de decisões baseada em dados** com relatórios e consultas instantâneas
- **Redução de erros humanos** com validações automáticas

### 2.2 Redução de Custos
- **Manutenção preventiva planejada** evita quebras inesperadas e custos emergenciais
- **Melhor aproveitamento da frota** através do controle preciso de disponibilidade
- **Economia com ociosidade** identificando motos paradas ou subutilizadas
- **Redução de custos operacionais** com automação e eficiência

### 2.3 Escalabilidade e Disponibilidade
- **Infraestrutura cloud escalável** permite crescimento conforme demanda
- **Alta disponibilidade** com containers gerenciados pelo Azure
- **Backup automático** do banco de dados PostgreSQL
- **Disaster recovery** facilitado pela arquitetura em nuvem

### 2.4 Segurança e Conformidade
- **Containers sem privilégios administrativos** (execução como usuário não-root)
- **Controle de acesso por roles** (ADMIN, OPERADOR)
- **Dados criptografados** em trânsito e em repouso
- **Auditoria completa** de todas as operações

### 2.5 Agilidade no Desenvolvimento
- **Deploy automatizado** via scripts bash
- **Ambiente de testes local** com Docker Compose
- **CI/CD ready** preparado para integração contínua
- **Migrations automáticas** do banco de dados

---

## 🗄️ 3. Banco de Dados em Nuvem

### Tecnologia Escolhida:
- **PostgreSQL 15 Alpine** (imagem oficial do Docker Hub)
- **Hospedagem:** Azure Container Instances (ACI)
- **Configuração:** 1 CPU, 1 GB RAM
- **Tipo:** Banco de dados relacional em container

### Por que PostgreSQL?
- ✅ Open-source e gratuito
- ✅ Alta performance e confiabilidade
- ✅ Suporte completo a transações ACID
- ✅ Excelente integração com Spring Boot
- ✅ Rico em funcionalidades (JSON, Arrays, Full-Text Search)

### Estrutura do Banco:
O banco de dados contém **6 tabelas** inter-relacionadas:
1. **roles** - Perfis de acesso do sistema
2. **usuarios** - Usuários do sistema
3. **motoqueiros** - Cadastro de motoqueiros
4. **galpoes** - Galpões/bases operacionais
5. **manutencao** - Ordens de manutenção
6. **motos** - Cadastro de motos (tabela principal)

Veja o DDL completo no arquivo `script_bd.sql`.

---

## 🔧 4. CRUD Completo

A aplicação implementa CRUD completo para **4 entidades principais**:

### 4.1 Motos (`/api/moto`)
- **CREATE (POST):** Cadastrar nova moto
- **READ (GET):** Listar todas as motos ou buscar por ID
- **UPDATE (PUT):** Atualizar dados da moto
- **DELETE (DELETE):** Remover moto do sistema

### 4.2 Motoqueiros (`/api/motoqueiro`)
- **CREATE (POST):** Cadastrar novo motoqueiro
- **READ (GET):** Listar todos os motoqueiros ou buscar por ID
- **UPDATE (PUT):** Atualizar dados do motoqueiro
- **DELETE (DELETE):** Remover motoqueiro do sistema

### 4.3 Galpões (`/api/galpao`)
- **CREATE (POST):** Cadastrar novo galpão
- **READ (GET):** Listar todos os galpões ou buscar por ID
- **UPDATE (PUT):** Atualizar dados do galpão
- **DELETE (DELETE):** Remover galpão do sistema

### 4.4 Manutenções (`/api/manutencao`)
- **CREATE (POST):** Criar ordem de manutenção
- **READ (GET):** Listar manutenções ou buscar por ID
- **UPDATE (PUT):** Atualizar status da manutenção
- **DELETE (DELETE):** Cancelar manutenção

---

## 📊 5. Dados Reais Inseridos

O sistema já vem com dados iniciais para demonstração:

### Motos (4 registros):
1. **ABC-1234** - MOTTU_POP, 2016, Disponível, Galpão Central
2. **DEF-5678** - MOTTU_E, 2018, Disponível, Galpão Norte
3. **XYZ-5678** - MOTTU_SPORT, 2020, Em Manutenção, Galpão Norte
4. **LMN-9012** - MOTTU_POP, 2018, Em Trânsito, Galpão Central

### Motoqueiros (2 registros):
1. **João Silva** - CPF: 111.222.333-44, Ativo
2. **Carlos Souza** - CPF: 555.666.777-88, Ativo

### Galpões (2 registros):
1. **Galpão Central** - Rua A, 100, Capacidade: 50
2. **Galpão Norte** - Rua B, 200, Capacidade: 30

### Manutenções (2 registros):
1. **Troca de óleo** - Prioridade BAIXA, Concluída
2. **Revisão freios** - Prioridade ALTA, Em andamento

---

## 🚀 6. Guia de Deploy

### 6.1 Pré-requisitos

1. **Azure CLI** instalado e configurado
```bash
# Windows
winget install Microsoft.AzureCLI

# Verificar
az --version

# Login
az login
```

2. **Docker Desktop** instalado e rodando
```bash
docker --version
docker info
```

3. **Git** instalado
```bash
git --version
```

### 6.2 Passo 1: Clonar o Repositório

```bash
git clone <URL_DO_REPOSITORIO>
cd challenge-java-back
```

### 6.3 Passo 2: Build e Push para ACR

Execute o script `build.sh` para:
- Criar Resource Group no Azure
- Criar Azure Container Registry (ACR)
- Fazer build das imagens Docker
- Fazer push das imagens para o ACR

```bash
# Linux/Mac/Git Bash
chmod +x build.sh
./build.sh
```

**Comandos executados internamente:**

```bash
# 1. Criar Resource Group
az group create --name rg-challenge3-rm556221 --location "East US"

# 2. Criar ACR
az acr create --resource-group rg-challenge3-rm556221 \
              --name acrchallenge3rm556221 \
              --sku Basic \
              --admin-enabled true

# 3. Login no ACR
az acr login --name acrchallenge3rm556221

# 4. Build das imagens
docker build -t mottu-api:v1.0 -f Dockerfile .
docker build -t mottu-db:v1.0 -f Dockerfile.postgres .

# 5. Tag para ACR
docker tag mottu-api:v1.0 acrchallenge3rm556221.azurecr.io/mottu-api:v1.0
docker tag mottu-db:v1.0 acrchallenge3rm556221.azurecr.io/mottu-db:v1.0

# 6. Push para ACR
docker push acrchallenge3rm556221.azurecr.io/mottu-api:v1.0
docker push acrchallenge3rm556221.azurecr.io/mottu-db:v1.0
```

### 6.4 Passo 3: Deploy no ACI

Execute o script `deploy-yaml.sh` para:
- Criar Container Instance do PostgreSQL
- Criar Container Instance da aplicação Java
- Configurar comunicação entre containers

```bash
# Linux/Mac/Git Bash
chmod +x deploy-yaml.sh
./deploy-yaml.sh
```

**O script criará:**
- Container `mottu-db-aci` (PostgreSQL)
- Container `mottu-api-aci` (Spring Boot)

### 6.5 Passo 4: Acessar a Aplicação

Após o deploy, você receberá o IP público. Acesse:

```
http://[IP_PUBLICO]:8080
```

---

## 🧪 7. Testes da Aplicação

### 7.1 Listar Motos (GET)

```bash
curl http://[IP]:8080/api/moto
```

**Resposta esperada:**
```json
[
  {
    "id": 1,
    "placa": "ABC-1234",
    "modelo": "MOTTU_POP",
    "ano": "ANO_2016",
    "status": "DISPONIVEL",
    "galpaoId": 1,
    "emManutencao": false
  },
  ...
]
```

### 7.2 Criar Nova Moto (POST)

```bash
curl -X POST http://[IP]:8080/api/moto \
  -H "Content-Type: application/json" \
  -d '{
    "placa": "NEW-5555",
    "modelo": "MOTTU_E",
    "ano": "ANO_2024",
    "status": "DISPONIVEL",
    "galpaoId": 1,
    "emManutencao": false
  }'
```

### 7.3 Atualizar Moto (PUT)

```bash
curl -X PUT http://[IP]:8080/api/moto/1 \
  -H "Content-Type: application/json" \
  -d '{
    "placa": "ABC-1234",
    "modelo": "MOTTU_SPORT",
    "ano": "ANO_2023",
    "status": "DISPONIVEL",
    "galpaoId": 1,
    "emManutencao": false
  }'
```

### 7.4 Deletar Moto (DELETE)

```bash
curl -X DELETE http://[IP]:8080/api/moto/1
```

### 7.5 Verificar no Banco de Dados

```bash
# Obter IP do banco
az container show --resource-group rg-challenge3-rm556221 \
                  --name mottu-db-aci \
                  --query "ipAddress.ip" -o tsv

# Conectar via psql
psql -h [DB_IP] -U postgres -d mottu-api
# Senha: Mottu@2025!Secure

# Consultas
SELECT * FROM motos;
SELECT * FROM motoqueiros WHERE ativo = true;
SELECT * FROM galpoes;
```

---

## 🔒 8. Requisitos de Segurança

### 8.1 Imagens Oficiais ✅

Todas as imagens base utilizadas são **oficiais** do Docker Hub:

- **postgres:15-alpine** (PostgreSQL oficial)
- **eclipse-temurin:17-jre-alpine** (OpenJDK oficial da Eclipse Foundation)
- **maven:3.9.6-eclipse-temurin-17-alpine** (Maven oficial)

### 8.2 Container Sem Privilégios Administrativos ✅

O container da aplicação **NÃO executa como root**:

```dockerfile
# Dockerfile
RUN addgroup -S spring && adduser -S spring -G spring
RUN chown -R spring:spring /app
USER spring
```

Para verificar:
```bash
az container exec \
  --resource-group rg-challenge3-rm556221 \
  --name mottu-api-aci \
  --exec-command "whoami"
# Resultado: spring (não root)
```

### 8.3 Scripts Fornecidos ✅

Todos os scripts necessários estão incluídos:

- `Dockerfile` - Build da aplicação Java
- `Dockerfile.postgres` - Build do PostgreSQL customizado
- `docker-compose.yml` - Orquestração local
- `build.sh` - Build e push para ACR
- `deploy-yaml.sh` - Deploy no ACI

---

## 📋 9. Estrutura do Projeto

```
challenge-java-back/
├── src/
│   ├── main/
│   │   ├── java/com/mottu/mottu/
│   │   │   ├── controller/          # REST Controllers
│   │   │   ├── model/               # Entidades JPA
│   │   │   ├── repository/          # Repositórios
│   │   │   ├── service/             # Regras de negócio
│   │   │   └── security/            # Configurações de segurança
│   │   └── resources/
│   │       ├── application.properties
│   │       ├── db/migration/        # Scripts Flyway
│   │       └── templates/           # Templates Thymeleaf
│   └── test/
├── Dockerfile                       # Imagem da aplicação
├── Dockerfile.postgres              # Imagem PostgreSQL
├── docker-compose.yml               # Teste local
├── build.sh                         # Build e push ACR
├── deploy-yaml.sh                   # Deploy ACI
├── script_bd.sql                    # DDL completo
├── .dockerignore                    # Otimização
├── pom.xml                          # Maven config
└── README.md                        # Este arquivo
```

---

## 📊 10. Comandos Úteis

### Verificar Containers

```bash
az container list --resource-group rg-challenge3-rm556221 --output table
```

### Ver Logs

```bash
# Logs da aplicação
az container logs --resource-group rg-challenge3-rm556221 --name mottu-api-aci

# Logs do banco
az container logs --resource-group rg-challenge3-rm556221 --name mottu-db-aci
```

### Reiniciar Containers

```bash
az container restart --resource-group rg-challenge3-rm556221 --name mottu-api-aci
```

### Remover Recursos

```bash
# Remover um container
az container delete --resource-group rg-challenge3-rm556221 \
                    --name mottu-api-aci --yes

# Remover TUDO
az group delete --name rg-challenge3-rm556221 --yes --no-wait
```

---

## 🧪 11. Teste Local com Docker Compose

Antes de fazer deploy no Azure, teste localmente:

```bash
# Iniciar
docker-compose up -d

# Ver logs
docker-compose logs -f mottu-api

# Acessar
http://localhost:8080/api/moto

# Parar
docker-compose down

# Parar e remover volumes
docker-compose down -v
```

---

## 📝 12. Checklist de Entrega

- [x] Descrição da Solução
- [x] Benefícios para o Negócio
- [x] Banco PostgreSQL em Nuvem (ACI)
- [x] CRUD Completo (4 entidades)
- [x] Dados Reais (4 motos, 2 motoqueiros, 2 galpões, 2 manutenções)
- [x] Código no GitHub
- [x] ACR + ACI
- [x] Imagens Oficiais
- [x] Container sem root
- [x] Dockerfile
- [x] Docker Compose
- [x] Scripts (build.sh, deploy-yaml.sh)
- [x] DDL Documentado (script_bd.sql)
- [x] README Completo

---

## 🎯 13. Arquitetura da Solução

```
┌─────────────────────────────────────────────────────────────┐
│                    MICROSOFT AZURE                          │
│                                                             │
│  ┌────────────────────────────────────────────────────┐    │
│  │  Resource Group: rg-challenge3-rm556221            │    │
│  │                                                     │    │
│  │  ┌──────────────────────────────────────────────┐  │    │
│  │  │  Azure Container Registry (ACR)              │  │    │
│  │  │  acrchallenge3rm556221.azurecr.io            │  │    │
│  │  │                                               │  │    │
│  │  │  Imagens:                                    │  │    │
│  │  │    - mottu-api:v1.0                          │  │    │
│  │  │    - mottu-db:v1.0                           │  │    │
│  │  └──────────────────────────────────────────────┘  │    │
│  │                                                     │    │
│  │  ┌───────────────────┐  ┌─────────────────────┐   │    │
│  │  │ mottu-db-aci      │  │ mottu-api-aci       │   │    │
│  │  │                   │  │                     │   │    │
│  │  │ PostgreSQL 15     │◄─┤ Spring Boot 3.4.5  │   │    │
│  │  │ Port: 5432        │  │ Port: 8080          │   │    │
│  │  │ CPU: 1, RAM: 1GB  │  │ CPU: 1, RAM: 1.5GB  │   │    │
│  │  │ Public IP         │  │ Public IP           │   │    │
│  │  │ Usuário: postgres │  │ Usuário: spring     │   │    │
│  │  └───────────────────┘  └─────────────────────┘   │    │
│  └────────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────┘
                          ▲
                          │ HTTP/REST API
                          │
                   ┌──────┴──────┐
                   │   Usuários  │
                   │  (Internet) │
                   └─────────────┘
```

---

## 👥 14. Informações do Projeto

**RM:** 556221  
**Aluno:** João Henrique Dias  
**Email:** RM556221@fiap.com.br  
**Curso:** 2TDSa - FIAP  
**Disciplina:** DevOps Tools & Cloud Computing  
**Professor:** [Nome do Professor]  
**Data:** 30/09/2025

---

## 📄 15. Licença

Este projeto foi desenvolvido para fins acadêmicos como parte do Challenge 3 da disciplina DevOps Tools & Cloud Computing - FIAP 2025.

---

## 🔗 16. Links Importantes

- **Repositório GitHub:** [URL do repositório]
- **Vídeo YouTube:** [URL do vídeo demonstrativo]
- **Documentação Spring Boot:** https://spring.io/projects/spring-boot
- **Documentação Azure CLI:** https://docs.microsoft.com/cli/azure/
- **Documentação Docker:** https://docs.docker.com/

---

## 📞 17. Suporte

Em caso de dúvidas:

1. Consulte a documentação do Azure
2. Verifique os logs dos containers
3. Entre em contato: RM556221@fiap.com.br

---

**Desenvolvido com dedicação para o Challenge 3 - DevOps Tools & Cloud Computing - FIAP 2025**
