-- =============================================================================
-- SCRIPT DDL - MOTTU API - Sistema de Gerenciamento de Motos e Motoqueiros
-- =============================================================================
-- Desenvolvido para: Challenge 3 - DevOps Tools & Cloud Computing
-- RM: 556221
-- Banco de Dados: PostgreSQL 15+
-- Data: 30/09/2025
-- =============================================================================

-- =============================================================================
-- TABELA: roles
-- =============================================================================
-- Descrição: Armazena os perfis de acesso do sistema (ADMIN, OPERADOR, etc)
-- Utilizada para controle de permissões e autorização de usuários
-- =============================================================================
CREATE TABLE roles (
    id BIGINT PRIMARY KEY,                    -- Identificador único da role
    nome VARCHAR(50) NOT NULL UNIQUE          -- Nome da role (ex: ADMIN, OPERADOR)
);

-- Comentários nas colunas
COMMENT ON TABLE roles IS 'Perfis de acesso e permissões do sistema';
COMMENT ON COLUMN roles.id IS 'Identificador único da role';
COMMENT ON COLUMN roles.nome IS 'Nome do perfil de acesso (ADMIN, OPERADOR)';

-- =============================================================================
-- TABELA: usuarios
-- =============================================================================
-- Descrição: Armazena os usuários do sistema com suas credenciais
-- Relaciona cada usuário a um perfil de acesso (role)
-- =============================================================================
CREATE TABLE usuarios (
    id BIGSERIAL PRIMARY KEY,                 -- Identificador único do usuário (auto incremento)
    email VARCHAR(255) NOT NULL,              -- Email do usuário
    username VARCHAR(255) NOT NULL,           -- Nome de usuário para login
    password VARCHAR(255) NOT NULL,           -- Senha do usuário (deve ser criptografada na aplicação)
    role_id BIGINT NOT NULL,                  -- Referência ao perfil de acesso
    CONSTRAINT fk_role                        -- Chave estrangeira para roles
        FOREIGN KEY(role_id)
        REFERENCES roles(id)
        ON DELETE RESTRICT                     -- Não permite excluir role se houver usuários associados
);

-- Comentários nas colunas
COMMENT ON TABLE usuarios IS 'Usuários do sistema com credenciais e perfis de acesso';
COMMENT ON COLUMN usuarios.id IS 'Identificador único do usuário';
COMMENT ON COLUMN usuarios.email IS 'Endereço de email do usuário';
COMMENT ON COLUMN usuarios.username IS 'Nome de usuário para autenticação';
COMMENT ON COLUMN usuarios.password IS 'Senha criptografada do usuário';
COMMENT ON COLUMN usuarios.role_id IS 'Referência ao perfil de acesso do usuário';

-- =============================================================================
-- TABELA: motoqueiros
-- =============================================================================
-- Descrição: Armazena informações dos motoqueiros/entregadores
-- Utilizada para gerenciar a frota de profissionais disponíveis
-- =============================================================================
CREATE TABLE motoqueiros (
    id BIGSERIAL PRIMARY KEY,                 -- Identificador único do motoqueiro
    nomeCompleto VARCHAR(255) NOT NULL,       -- Nome completo do motoqueiro
    cpf VARCHAR(255) NOT NULL,                -- CPF do motoqueiro (deve ser validado na aplicação)
    telefone VARCHAR(255) NOT NULL,           -- Telefone de contato
    ativo BOOLEAN NOT NULL                    -- Indica se o motoqueiro está ativo no sistema
);

-- Comentários nas colunas
COMMENT ON TABLE motoqueiros IS 'Cadastro de motoqueiros/entregadores do sistema';
COMMENT ON COLUMN motoqueiros.id IS 'Identificador único do motoqueiro';
COMMENT ON COLUMN motoqueiros.nomeCompleto IS 'Nome completo do motoqueiro';
COMMENT ON COLUMN motoqueiros.cpf IS 'CPF do motoqueiro (deve ser único e válido)';
COMMENT ON COLUMN motoqueiros.telefone IS 'Telefone de contato do motoqueiro';
COMMENT ON COLUMN motoqueiros.ativo IS 'Indica se o motoqueiro está ativo (true) ou inativo (false)';

-- =============================================================================
-- TABELA: galpoes
-- =============================================================================
-- Descrição: Armazena os galpões/bases de armazenamento de motos
-- Utilizada para controlar a localização e capacidade de cada base
-- =============================================================================
CREATE TABLE galpoes (
    id BIGSERIAL PRIMARY KEY,                 -- Identificador único do galpão
    nome VARCHAR(255) NOT NULL,               -- Nome do galpão
    endereco VARCHAR(255) NOT NULL,           -- Endereço completo do galpão
    capacidade INT NOT NULL                   -- Capacidade máxima de motos
);

-- Comentários nas colunas
COMMENT ON TABLE galpoes IS 'Galpões/bases para armazenamento de motos';
COMMENT ON COLUMN galpoes.id IS 'Identificador único do galpão';
COMMENT ON COLUMN galpoes.nome IS 'Nome de identificação do galpão';
COMMENT ON COLUMN galpoes.endereco IS 'Endereço completo do galpão';
COMMENT ON COLUMN galpoes.capacidade IS 'Capacidade máxima de motos que o galpão pode armazenar';

-- =============================================================================
-- TABELA: manutencao
-- =============================================================================
-- Descrição: Registra as manutenções realizadas ou agendadas para as motos
-- Permite controle de histórico e planejamento de manutenções preventivas
-- =============================================================================
CREATE TABLE manutencao (
    id BIGSERIAL PRIMARY KEY,                 -- Identificador único da manutenção
    descricao VARCHAR(255) NOT NULL,          -- Descrição do serviço de manutenção
    prioridade_manutencao VARCHAR(20) NOT NULL DEFAULT 'MEDIA',  -- Prioridade: BAIXA, MEDIA, ALTA, URGENTE
    data_abertura TIMESTAMP                   -- Data de abertura da manutenção
        CHECK (data_abertura <= CURRENT_TIMESTAMP),  -- Não pode ser data futura
    data_fechamento TIMESTAMP                 -- Data de conclusão da manutenção
        CHECK (data_fechamento <= CURRENT_TIMESTAMP),  -- Não pode ser data futura
    em_andamento BOOLEAN NOT NULL DEFAULT TRUE,  -- Indica se a manutenção está em andamento
    placa_moto VARCHAR(20)                    -- Placa da moto (relacionamento lógico)
);

-- Comentários nas colunas
COMMENT ON TABLE manutencao IS 'Registro de manutenções de motos do sistema';
COMMENT ON COLUMN manutencao.id IS 'Identificador único da manutenção';
COMMENT ON COLUMN manutencao.descricao IS 'Descrição detalhada do serviço de manutenção';
COMMENT ON COLUMN manutencao.prioridade_manutencao IS 'Prioridade da manutenção (BAIXA, MEDIA, ALTA, URGENTE)';
COMMENT ON COLUMN manutencao.data_abertura IS 'Data e hora de abertura da ordem de manutenção';
COMMENT ON COLUMN manutencao.data_fechamento IS 'Data e hora de conclusão da manutenção';
COMMENT ON COLUMN manutencao.em_andamento IS 'Indica se a manutenção está em andamento (true) ou concluída (false)';
COMMENT ON COLUMN manutencao.placa_moto IS 'Placa da moto que está em manutenção';

-- =============================================================================
-- TABELA: motos
-- =============================================================================
-- Descrição: Tabela principal para gerenciamento de motos
-- Armazena informações completas de cada veículo, incluindo status e localização
-- =============================================================================
CREATE TABLE motos (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,  -- Identificador único (auto incremento)
    placa VARCHAR(20) NOT NULL,               -- Placa do veículo
    modelo VARCHAR(20) NOT NULL DEFAULT 'MOTTU_POP',  -- Modelo: MOTTU_POP, MOTTU_E, MOTTU_SPORT
    ano VARCHAR(10),                          -- Ano de fabricação (formato: ANO_XXXX)
    status VARCHAR(20) NOT NULL DEFAULT 'DISPONIVEL',  -- Status: DISPONIVEL, TRANSITO, MANUTENCAO
    data_saida TIMESTAMP,                     -- Data de saída para entrega
    data_retorno TIMESTAMP,                   -- Data de retorno ao galpão
    em_manutencao BOOLEAN DEFAULT FALSE,      -- Indica se está em manutenção
    motoboy_id BIGINT,                        -- Referência ao motoqueiro responsável
    galpao_id BIGINT NOT NULL,                -- Referência ao galpão onde está armazenada
    CONSTRAINT fk_motoboy                     -- Chave estrangeira para motoqueiros
        FOREIGN KEY (motoboy_id) 
        REFERENCES motoqueiros(id),
    CONSTRAINT fk_galpao                      -- Chave estrangeira para galpões
        FOREIGN KEY (galpao_id) 
        REFERENCES galpoes(id)
);

-- Comentários nas colunas
COMMENT ON TABLE motos IS 'Cadastro completo de motos do sistema';
COMMENT ON COLUMN motos.id IS 'Identificador único da moto';
COMMENT ON COLUMN motos.placa IS 'Placa do veículo (deve ser única)';
COMMENT ON COLUMN motos.modelo IS 'Modelo da moto (MOTTU_POP, MOTTU_E, MOTTU_SPORT)';
COMMENT ON COLUMN motos.ano IS 'Ano de fabricação da moto';
COMMENT ON COLUMN motos.status IS 'Status atual da moto (DISPONIVEL, TRANSITO, MANUTENCAO)';
COMMENT ON COLUMN motos.data_saida IS 'Data e hora de saída da moto para entrega';
COMMENT ON COLUMN motos.data_retorno IS 'Data e hora de retorno da moto ao galpão';
COMMENT ON COLUMN motos.em_manutencao IS 'Indica se a moto está em manutenção';
COMMENT ON COLUMN motos.motoboy_id IS 'Identificador do motoqueiro responsável pela moto';
COMMENT ON COLUMN motos.galpao_id IS 'Identificador do galpão onde a moto está armazenada';

-- =============================================================================
-- ÍNDICES PARA OTIMIZAÇÃO DE CONSULTAS
-- =============================================================================

-- Índice para busca rápida por placa de moto
CREATE INDEX idx_motos_placa ON motos(placa);

-- Índice para busca de motos por status
CREATE INDEX idx_motos_status ON motos(status);

-- Índice para busca de motos por galpão
CREATE INDEX idx_motos_galpao ON motos(galpao_id);

-- Índice para busca de motos por motoqueiro
CREATE INDEX idx_motos_motoboy ON motos(motoboy_id);

-- Índice para busca de usuários por username
CREATE INDEX idx_usuarios_username ON usuarios(username);

-- Índice para busca de motoqueiros ativos
CREATE INDEX idx_motoqueiros_ativo ON motoqueiros(ativo);

-- Índice para busca de manutenções em andamento
CREATE INDEX idx_manutencao_andamento ON manutencao(em_andamento);

-- =============================================================================
-- DADOS INICIAIS (SEED DATA)
-- =============================================================================

-- Inserir Roles
INSERT INTO roles (id, nome) VALUES (1, 'ADMIN');
INSERT INTO roles (id, nome) VALUES (2, 'OPERADOR');

-- Inserir Usuários
INSERT INTO usuarios (id, email, username, password, role_id)
VALUES 
    (1, 'admin1@test.com', 'admin1', 'senha123', 1),
    (2, 'operador1@test.com', 'operador1', 'senha123', 2);

-- Inserir Galpões
INSERT INTO galpoes (id, nome, endereco, capacidade)
VALUES 
    (1, 'Galpão Central', 'Rua A, 100 - Centro', 50),
    (2, 'Galpão Norte', 'Rua B, 200 - Zona Norte', 30);

-- Inserir Motoqueiros
INSERT INTO motoqueiros (id, nomeCompleto, cpf, telefone, ativo)
VALUES 
    (1, 'João Silva', '11122233344', '11999999999', true),
    (2, 'Carlos Souza', '55566677788', '11988888888', true);

-- Inserir Manutenções
INSERT INTO manutencao (id, descricao, prioridade_manutencao, data_abertura, data_fechamento, em_andamento, placa_moto)
VALUES 
    (1, 'Troca de óleo', 'BAIXA', '2025-09-20T08:00:00', '2025-09-21T12:00:00', false, 'ABC-1234'),
    (2, 'Revisão freios', 'ALTA', '2025-09-19T09:00:00', NULL, true, 'XYZ-5678');

-- Inserir Motos (IDs gerados automaticamente)
INSERT INTO motos (placa, modelo, ano, status, data_saida, data_retorno, motoboy_id, galpao_id, em_manutencao)
VALUES
    ('ABC-1234', 'MOTTU_POP', 'ANO_2016', 'DISPONIVEL', NULL, NULL, NULL, 1, false),
    ('DEF-5678', 'MOTTU_E', 'ANO_2018', 'DISPONIVEL', NULL, NULL, NULL, 2, false),
    ('XYZ-5678', 'MOTTU_SPORT', 'ANO_2020', 'MANUTENCAO', NULL, NULL, NULL, 2, true),
    ('LMN-9012', 'MOTTU_POP', 'ANO_2018', 'TRANSITO', '2025-09-20T09:00:00', NULL, 1, 1, false);

-- =============================================================================
-- VIEWS ÚTEIS PARA RELATÓRIOS
-- =============================================================================

-- View: Motos disponíveis com informações do galpão
CREATE VIEW v_motos_disponiveis AS
SELECT 
    m.id,
    m.placa,
    m.modelo,
    m.ano,
    g.nome AS galpao_nome,
    g.endereco AS galpao_endereco
FROM motos m
INNER JOIN galpoes g ON m.galpao_id = g.id
WHERE m.status = 'DISPONIVEL' AND m.em_manutencao = false;

COMMENT ON VIEW v_motos_disponiveis IS 'Motos disponíveis para uso com informações do galpão';

-- View: Motos em trânsito com informações do motoqueiro
CREATE VIEW v_motos_transito AS
SELECT 
    m.id,
    m.placa,
    m.modelo,
    m.data_saida,
    mq.nomeCompleto AS motoqueiro_nome,
    mq.telefone AS motoqueiro_telefone
FROM motos m
INNER JOIN motoqueiros mq ON m.motoboy_id = mq.id
WHERE m.status = 'TRANSITO';

COMMENT ON VIEW v_motos_transito IS 'Motos em trânsito com informações do motoqueiro responsável';

-- =============================================================================
-- FIM DO SCRIPT DDL
-- =============================================================================
