-- =============================================================================
-- SEED COMPLETO: 3 CLIENTES PESSOA JURÍDICA (PJ) EM TODAS AS TABELAS
-- Referência: oficina-motos-docs/database/oficina_db_new_mysql8.sql
-- Banco: oficina_db_new (MySQL 8.0+)
-- Tabelas populadas:
--   1. cad_clientes_origens (garante existência das origens)
--   2. cad_pessoas (tipo_pessoa = 'PJ')
--   3. cad_pessoas_pj
--   4. cad_pessoas_contatos
--   5. cad_pessoas_enderecos
--   6. cad_pessoas_documentos
--   7. cad_pessoas_anexos
--   8. cad_clientes
--   9. cad_clientes_financeiro
--  10. cad_clientes_indicacoes
--  11. cad_clientes_lgpd_consentimentos
-- =============================================================================

SET NAMES utf8mb4;
USE oficina_db_new;

START TRANSACTION;

-- -----------------------------------------------------------------------------
-- 1. ORIGENS DE CLIENTES (reaproveita se já existir, senão cria)
-- -----------------------------------------------------------------------------
INSERT INTO cad_clientes_origens (nome, descricao, ativo)
SELECT 'Indicação Corporativa', 'Indicação de parceiro comercial ou frotista', 1
WHERE NOT EXISTS (SELECT 1 FROM cad_clientes_origens WHERE nome = 'Indicação Corporativa');

INSERT INTO cad_clientes_origens (nome, descricao, ativo)
SELECT 'Pesquisa Google', 'Captação orgânica via busca no Google', 1
WHERE NOT EXISTS (SELECT 1 FROM cad_clientes_origens WHERE nome = 'Pesquisa Google');

INSERT INTO cad_clientes_origens (nome, descricao, ativo)
SELECT 'Prospecção Comercial', 'Contato ativo da equipe comercial da oficina', 1
WHERE NOT EXISTS (SELECT 1 FROM cad_clientes_origens WHERE nome = 'Prospecção Comercial');

SET @origem_1 := (SELECT id FROM cad_clientes_origens WHERE nome = 'Indicação Corporativa' LIMIT 1);
SET @origem_2 := (SELECT id FROM cad_clientes_origens WHERE nome = 'Pesquisa Google' LIMIT 1);
SET @origem_3 := (SELECT id FROM cad_clientes_origens WHERE nome = 'Prospecção Comercial' LIMIT 1);

SET @next_cod_pessoa  := (SELECT COALESCE(MAX(codigo), 910000) FROM cad_pessoas);
SET @next_cod_cliente := (SELECT COALESCE(MAX(codigo), 910000) FROM cad_clientes);

-- =============================================================================
-- CLIENTE PJ 1: RÁPIDO MOTO EXPRESS LOGÍSTICA LTDA (Ativo, VIP)
-- =============================================================================
SET @next_cod_pessoa  := @next_cod_pessoa + 1;
SET @next_cod_cliente := @next_cod_cliente + 1;

INSERT INTO cad_pessoas (codigo, tipo_pessoa, documento, nome, nome_exibicao, ativo, observacoes)
VALUES (
  @next_cod_pessoa,
  'PJ',
  '12345678000195',
  'Rápido Moto Express Logística Ltda',
  'Rápido Moto Express',
  1,
  'Frotista de entregas urbanas com 18 motocicletas em manutenção preventiva mensal.'
);
SET @pessoa_pj_1 := LAST_INSERT_ID();

INSERT INTO cad_pessoas_pj (
  pessoa_id, razao_social, nome_fantasia, inscricao_estadual, inscricao_municipal, responsavel, website
)
VALUES (
  @pessoa_pj_1,
  'Rápido Moto Express Logística Ltda',
  'Rápido Moto Express',
  '110.042.490.114',
  '4.512.890-1',
  'Ricardo Almeida Souza',
  'https://rapidomotoexpress.com.br'
);

INSERT INTO cad_pessoas_contatos (pessoa_id, tipo, valor, principal, observacao) VALUES
  (@pessoa_pj_1, 'EMAIL',    'frota@rapidomotoexpress.com.br', 1, 'E-mail principal de manutenção e OS'),
  (@pessoa_pj_1, 'EMAIL',    'financeiro@rapidomotoexpress.com.br', 0, 'Envio de notas fiscais e boletos'),
  (@pessoa_pj_1, 'TELEFONE', '(11) 3456-7890', 1, 'Central de operações'),
  (@pessoa_pj_1, 'CELULAR',  '(11) 98765-4321', 0, 'WhatsApp do gestor de frota (Ricardo)');

INSERT INTO cad_pessoas_enderecos (
  pessoa_id, tipo, cep, logradouro, numero, bairro, cidade, estado, pais, complemento, principal, observacao
) VALUES
  (@pessoa_pj_1, 'COMERCIAL', '01310-100', 'Av. Paulista', '1578', 'Bela Vista', 'São Paulo', 'SP', 'Brasil', 'Conj. 402', 1, 'Sede administrativa'),
  (@pessoa_pj_1, 'ENTREGA',   '04012-090', 'Rua Domingos de Morais', '820', 'Vila Mariana', 'São Paulo', 'SP', 'Brasil', 'Galpão B', 0, 'Base operacional da frota');

INSERT INTO cad_pessoas_documentos (
  pessoa_id, tipo, numero, data_emissao, data_validade, orgao_expedidor, arquivo_url, observacoes
) VALUES
  (@pessoa_pj_1, 'CNPJ', '12.345.678/0001-95', '2019-03-15', NULL, 'Receita Federal', '/uploads/pessoas/pj1-cartao-cnpj.pdf', 'Cartão CNPJ atualizado'),
  (@pessoa_pj_1, 'CONTRATO_SOCIAL', 'JUCESP-35231984210', '2023-06-10', NULL, 'JUCESP', '/uploads/pessoas/pj1-contrato-social.pdf', '3ª Alteração Contratual');

INSERT INTO cad_pessoas_anexos (
  pessoa_id, nome, tipo, url, observacao, tamanho_bytes, mime_type
) VALUES
  (@pessoa_pj_1, 'cartao_cnpj_rapido_express.pdf', 'DOCUMENTO', '/uploads/pessoas/pj1-cartao-cnpj.pdf', 'Comprovante de inscrição CNPJ', 184320, 'application/pdf'),
  (@pessoa_pj_1, 'contrato_frota_2026.pdf', 'CONTRATO', '/uploads/pessoas/pj1-contrato-frota.pdf', 'Acordo de manutenção preventiva', 512000, 'application/pdf');

INSERT INTO cad_clientes (pessoa_id, codigo, status, vip, origem_id, observacoes)
VALUES (
  @pessoa_pj_1,
  @next_cod_cliente,
  1,
  1,
  @origem_1,
  'Cliente corporativo VIP com atendimento prioritário de frota.'
);
SET @cliente_pj_1 := LAST_INSERT_ID();

INSERT INTO cad_clientes_financeiro (cliente_id, limite_credito, prazo_pagamento, bloqueado, observacoes)
VALUES (
  @cliente_pj_1,
  25000.00,
  30,
  0,
  'Faturamento mensal consolidado com vencimento dia 15.'
);

INSERT INTO cad_clientes_indicacoes (cliente_id, indicador_nome, indicador_telefone, observacao)
VALUES (
  @cliente_pj_1,
  'Marcelo Tavares (MotoPeças Paulista)',
  '(11) 99111-2233',
  'Indicação de parceiro distribuidor de peças.'
);

INSERT INTO cad_clientes_lgpd_consentimentos (
  cliente_id, tipo, aceito, data_consentimento, valido_ate, observacoes, canal
) VALUES
  (@cliente_pj_1, 1, 1, NOW(6), DATE_ADD(NOW(6), INTERVAL 2 YEAR), 'Aceite para comunicações de manutenção e cobrança', 'PORTAL_WEB'),
  (@cliente_pj_1, 2, 1, NOW(6), DATE_ADD(NOW(6), INTERVAL 2 YEAR), 'Aceite para envio de avisos via WhatsApp', 'WHATSAPP');


-- =============================================================================
-- CLIENTE PJ 2: DUAS RODAS LOCAÇÕES E MOBILIDADE S.A. (Ativo, VIP)
-- =============================================================================
SET @next_cod_pessoa  := @next_cod_pessoa + 1;
SET @next_cod_cliente := @next_cod_cliente + 1;

INSERT INTO cad_pessoas (codigo, tipo_pessoa, documento, nome, nome_exibicao, ativo, observacoes)
VALUES (
  @next_cod_pessoa,
  'PJ',
  '23456789000160',
  'Duas Rodas Locações e Mobilidade S.A.',
  'Duas Rodas Locadora',
  1,
  'Locadora de motos para entregadores e turismo; revisões periódicas a cada 3.000 km.'
);
SET @pessoa_pj_2 := LAST_INSERT_ID();

INSERT INTO cad_pessoas_pj (
  pessoa_id, razao_social, nome_fantasia, inscricao_estadual, inscricao_municipal, responsavel, website
)
VALUES (
  @pessoa_pj_2,
  'Duas Rodas Locações e Mobilidade S.A.',
  'Duas Rodas Locadora',
  '148.920.331.119',
  '6.789.120-4',
  'Fernanda Costa Mendes',
  'https://duasrodaslocacoes.com.br'
);

INSERT INTO cad_pessoas_contatos (pessoa_id, tipo, valor, principal, observacao) VALUES
  (@pessoa_pj_2, 'EMAIL',    'manutencao@duasrodaslocacoes.com.br', 1, 'Abertura e aprovação de orçamentos'),
  (@pessoa_pj_2, 'TELEFONE', '(11) 2987-6543', 1, 'Recepção matriz'),
  (@pessoa_pj_2, 'CELULAR',  '(11) 97654-3210', 0, 'Contato direto Fernanda (operações)');

INSERT INTO cad_pessoas_enderecos (
  pessoa_id, tipo, cep, logradouro, numero, bairro, cidade, estado, pais, complemento, principal, observacao
) VALUES
  (@pessoa_pj_2, 'COMERCIAL', '05424-010', 'Av. Brigadeiro Faria Lima', '2391', 'Jardim Paulistano', 'São Paulo', 'SP', 'Brasil', 'Loja 03', 1, 'Loja principal de retirada'),
  (@pessoa_pj_2, 'COBRANCA',  '05424-010', 'Av. Brigadeiro Faria Lima', '2391', 'Jardim Paulistano', 'São Paulo', 'SP', 'Brasil', 'Sala 1102', 0, 'Departamento financeiro');

INSERT INTO cad_pessoas_documentos (
  pessoa_id, tipo, numero, data_emissao, data_validade, orgao_expedidor, arquivo_url, observacoes
) VALUES
  (@pessoa_pj_2, 'CNPJ', '23.456.789/0001-60', '2020-08-01', NULL, 'Receita Federal', '/uploads/pessoas/pj2-cartao-cnpj.pdf', 'Situação cadastral ativa'),
  (@pessoa_pj_2, 'ALVARA', 'ALV-SP-2026-8841', '2026-01-10', '2027-01-10', 'Prefeitura de São Paulo', '/uploads/pessoas/pj2-alvara.pdf', 'Alvará de funcionamento vigente');

INSERT INTO cad_pessoas_anexos (
  pessoa_id, nome, tipo, url, observacao, tamanho_bytes, mime_type
) VALUES
  (@pessoa_pj_2, 'cartao_cnpj_duas_rodas.pdf', 'DOCUMENTO', '/uploads/pessoas/pj2-cartao-cnpj.pdf', 'Cartão CNPJ', 162400, 'application/pdf'),
  (@pessoa_pj_2, 'lista_frota_locadora.xlsx', 'PLANILHA', '/uploads/pessoas/pj2-frota.xlsx', 'Relação inicial de placas da frota', 94208, 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');

INSERT INTO cad_clientes (pessoa_id, codigo, status, vip, origem_id, observacoes)
VALUES (
  @pessoa_pj_2,
  @next_cod_cliente,
  1,
  1,
  @origem_2,
  'Necessita aprovação prévia por e-mail para serviços acima de R$ 1.500,00.'
);
SET @cliente_pj_2 := LAST_INSERT_ID();

INSERT INTO cad_clientes_financeiro (cliente_id, limite_credito, prazo_pagamento, bloqueado, observacoes)
VALUES (
  @cliente_pj_2,
  40000.00,
  45,
  0,
  'Pagamento via boleto bancário 45 dias após emissão da NF-e.'
);

INSERT INTO cad_clientes_indicacoes (cliente_id, indicador_nome, indicador_telefone, observacao)
VALUES (
  @cliente_pj_2,
  'Busca Orgânica Google Ads',
  NULL,
  'Chegou pela pesquisa de oficina especializada em frotas.'
);

INSERT INTO cad_clientes_lgpd_consentimentos (
  cliente_id, tipo, aceito, data_consentimento, valido_ate, observacoes, canal
) VALUES
  (@cliente_pj_2, 1, 1, NOW(6), DATE_ADD(NOW(6), INTERVAL 2 YEAR), 'Termo assinado na abertura de cadastro PJ', 'PRESENCIAL');


-- =============================================================================
-- CLIENTE PJ 3: VELOZ DISTRIBUIDORA DE FARMÁCIAS E INSUMOS LTDA (Ativo, Padrão)
-- =============================================================================
SET @next_cod_pessoa  := @next_cod_pessoa + 1;
SET @next_cod_cliente := @next_cod_cliente + 1;

INSERT INTO cad_pessoas (codigo, tipo_pessoa, documento, nome, nome_exibicao, ativo, observacoes)
VALUES (
  @next_cod_pessoa,
  'PJ',
  '34567890000133',
  'Veloz Distribuidora de Farmácias e Insumos Ltda',
  'Veloz Farma Entregas',
  1,
  'Rede de farmácias com 6 motos próprias para delivery.'
);
SET @pessoa_pj_3 := LAST_INSERT_ID();

INSERT INTO cad_pessoas_pj (
  pessoa_id, razao_social, nome_fantasia, inscricao_estadual, inscricao_municipal, responsavel, website
)
VALUES (
  @pessoa_pj_3,
  'Veloz Distribuidora de Farmácias e Insumos Ltda',
  'Veloz Farma Entregas',
  '119.832.410.112',
  '3.901.445-8',
  'Carlos Eduardo Pereira',
  'https://velozfarma.com.br'
);

INSERT INTO cad_pessoas_contatos (pessoa_id, tipo, valor, principal, observacao) VALUES
  (@pessoa_pj_3, 'EMAIL',    'compras@velozfarma.com.br', 1, 'Setor de compras e manutenção'),
  (@pessoa_pj_3, 'TELEFONE', '(11) 3112-4455', 1, 'Telefone comercial'),
  (@pessoa_pj_3, 'WHATSAPP', '(11) 96543-2109', 0, 'WhatsApp para agendamento rápido');

INSERT INTO cad_pessoas_enderecos (
  pessoa_id, tipo, cep, logradouro, numero, bairro, cidade, estado, pais, complemento, principal, observacao
) VALUES
  (@pessoa_pj_3, 'COMERCIAL', '03310-000', 'Rua Serra de Bragança', '1145', 'Tatuapé', 'São Paulo', 'SP', 'Brasil', 'Térreo', 1, 'Matriz Zona Leste');

INSERT INTO cad_pessoas_documentos (
  pessoa_id, tipo, numero, data_emissao, data_validade, orgao_expedidor, arquivo_url, observacoes
) VALUES
  (@pessoa_pj_3, 'CNPJ', '34.567.890/0001-33', '2021-11-20', NULL, 'Receita Federal', '/uploads/pessoas/pj3-cartao-cnpj.pdf', 'Cartão CNPJ'),
  (@pessoa_pj_3, 'INSCRICAO_ESTADUAL', '119.832.410.112', '2021-11-25', NULL, 'SEFAZ-SP', '/uploads/pessoas/pj3-ie.pdf', 'Cadastro estadual ativo');

INSERT INTO cad_pessoas_anexos (
  pessoa_id, nome, tipo, url, observacao, tamanho_bytes, mime_type
) VALUES
  (@pessoa_pj_3, 'cartao_cnpj_veloz_farma.pdf', 'DOCUMENTO', '/uploads/pessoas/pj3-cartao-cnpj.pdf', 'Cartão CNPJ', 149504, 'application/pdf');

INSERT INTO cad_clientes (pessoa_id, codigo, status, vip, origem_id, observacoes)
VALUES (
  @pessoa_pj_3,
  @next_cod_cliente,
  1,
  0,
  @origem_3,
  'Manutenções corretivas e troca de óleo quinzenal.'
);
SET @cliente_pj_3 := LAST_INSERT_ID();

INSERT INTO cad_clientes_financeiro (cliente_id, limite_credito, prazo_pagamento, bloqueado, observacoes)
VALUES (
  @cliente_pj_3,
  8000.00,
  15,
  0,
  'Pagamento via PIX ou boleto 15 dias.'
);

INSERT INTO cad_clientes_indicacoes (cliente_id, indicador_nome, indicador_telefone, observacao)
VALUES (
  @cliente_pj_3,
  'Equipe Comercial - Visita Tatuapé',
  '(11) 98888-7766',
  'Prospecção presencial na região.'
);

INSERT INTO cad_clientes_lgpd_consentimentos (
  cliente_id, tipo, aceito, data_consentimento, valido_ate, observacoes, canal
) VALUES
  (@cliente_pj_3, 1, 1, NOW(6), DATE_ADD(NOW(6), INTERVAL 1 YEAR), 'Consentimento via e-mail corporativo', 'EMAIL');

COMMIT;

-- Conferência rápida dos 3 clientes PJ criados
SELECT
  c.id AS cliente_id,
  c.codigo AS cliente_codigo,
  p.id AS pessoa_id,
  p.tipo_pessoa,
  p.documento,
  pj.razao_social,
  pj.nome_fantasia,
  f.limite_credito,
  f.prazo_pagamento
FROM cad_clientes c
JOIN cad_pessoas p ON p.id = c.pessoa_id
JOIN cad_pessoas_pj pj ON pj.pessoa_id = p.id
LEFT JOIN cad_clientes_financeiro f ON f.cliente_id = c.id
WHERE c.id IN (@cliente_pj_1, @cliente_pj_2, @cliente_pj_3);
