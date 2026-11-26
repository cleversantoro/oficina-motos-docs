-- OFICINA MOTOS V2 - DADOS FICTICIOS DE DEMONSTRACAO
-- Baseado EXCLUSIVAMENTE no DDL oficina_db_new_mysql8(2).sql
-- Executar APOS o DDL, em banco novo / ambiente de desenvolvimento.
-- 3 registros em cada uma das 60 tabelas, EXCETO cad_pessoas (6):
-- 3 pessoas fisicas + 3 juridicas para preencher corretamente ambas as extensoes.
-- O DDL original ja insere 7 atividades; este arquivo adiciona outras 3.
-- IDs de seed na faixa 910001..910006; nao executar duas vezes.
-- Anexos e dados bancarios sao FICTICIOS; URLs nao apontam para arquivos reais.
-- Usuarios inativos e tokens expirados/revogados; nao sao credenciais de acesso.
-- Nao desabilitar FOREIGN_KEY_CHECKS: as dependencias sao respeitadas.
USE `oficina_db_new`;
SET NAMES utf8mb4;
START TRANSACTION;

-- cad_pessoas: 6 registros
INSERT INTO `cad_pessoas` (`id`, `codigo`, `tipo_pessoa`, `documento`, `nome`, `nome_exibicao`) VALUES
  (910001, 910001, 'PF', '12345678909', 'Carlos Henrique Almeida', 'Carlos Almeida'),
  (910002, 910002, 'PF', '52998224725', 'Mariana Oliveira Santos', 'Mariana Santos'),
  (910003, 910003, 'PF', '11144477735', 'Rafael Costa Lima', 'Rafael Lima'),
  (910004, 910004, 'PJ', '11222333000181', 'Moto Peças Aurora Ltda', 'Moto Peças Aurora'),
  (910005, 910005, 'PJ', '11444777000161', 'Distribuidora Duas Rodas Ltda', 'Duas Rodas Distribuidora'),
  (910006, 910006, 'PJ', '19131243000197', 'Componentes Estrada Ltda', 'Componentes Estrada');

-- cad_pessoas_pf: 3 registros
INSERT INTO `cad_pessoas_pf` (`pessoa_id`, `rg`, `data_nascimento`, `profissao`) VALUES
  (910001, '12345678-9', '1987-04-12', 'Mecânico'),
  (910002, '23456789-0', '1992-09-03', 'Eletricista de motos'),
  (910003, '34567890-1', '1990-01-24', 'Técnico de injeção eletrônica');

-- cad_pessoas_pj: 3 registros
INSERT INTO `cad_pessoas_pj` (`pessoa_id`, `razao_social`, `nome_fantasia`) VALUES
  (910004, 'Moto Peças Aurora Ltda', 'Moto Peças Aurora'),
  (910005, 'Distribuidora Duas Rodas Ltda', 'Duas Rodas'),
  (910006, 'Componentes Estrada Ltda', 'Estrada Componentes');

-- cad_pessoas_contatos: 3 registros
INSERT INTO `cad_pessoas_contatos` (`pessoa_id`, `tipo`, `valor`, `principal`, `id`) VALUES
  (910001, 'CELULAR', '11987654321', 1, 910001),
  (910004, 'EMAIL', 'vendas@aurora.exemplo.invalid', 1, 910002),
  (910005, 'EMAIL', 'contato@duasrodas.exemplo.invalid', 1, 910003);

-- cad_pessoas_enderecos: 3 registros
INSERT INTO `cad_pessoas_enderecos` (`pessoa_id`, `logradouro`, `numero`, `bairro`, `cidade`, `estado`, `cep`, `principal`, `id`) VALUES
  (910001, 'Rua das Oficinas', '120', 'Centro', 'Santo André', 'SP', '09010000', 1, 910001),
  (910004, 'Avenida das Motos', '450', 'Vila Industrial', 'São Bernardo do Campo', 'SP', '09710000', 1, 910002),
  (910005, 'Rua dos Motores', '78', 'Centro', 'São Caetano do Sul', 'SP', '09510000', 1, 910003);

-- cad_pessoas_documentos: 3 registros
INSERT INTO `cad_pessoas_documentos` (`pessoa_id`, `tipo`, `numero`, `id`) VALUES
  (910001, 'CNH', 'CNH-TESTE-001', 910001),
  (910002, 'CNH', 'CNH-TESTE-002', 910002),
  (910004, 'INSCRICAO_ESTADUAL', 'IE-TESTE-003', 910003);

-- cad_pessoas_anexos: 3 registros
INSERT INTO `cad_pessoas_anexos` (`pessoa_id`, `nome`, `tipo`, `url`, `id`) VALUES
  (910001, 'documento-carlos.pdf', 'DOCUMENTO', 'seed/pessoas/910001/documento.pdf', 910001),
  (910002, 'documento-mariana.pdf', 'DOCUMENTO', 'seed/pessoas/910002/documento.pdf', 910002),
  (910004, 'contrato-fornecedor.pdf', 'CONTRATO', 'seed/pessoas/910004/contrato.pdf', 910003);

-- cad_clientes_origens: 3 registros
INSERT INTO `cad_clientes_origens` (`nome`, `descricao`, `id`) VALUES
  ('Indicação de cliente', 'Recomendação de cliente existente', 910001),
  ('Pesquisa Google', 'Cliente encontrou a oficina na internet', 910002),
  ('Passagem pela oficina', 'Cliente conheceu a oficina presencialmente', 910003);

-- cad_clientes: 3 registros
INSERT INTO `cad_clientes` (`pessoa_id`, `codigo`, `origem_id`, `vip`, `id`) VALUES
  (910001, 910001, 910001, 1, 910001),
  (910002, 910002, 910002, NULL, 910002),
  (910003, 910003, 910003, NULL, 910003);

-- cad_clientes_financeiro: 3 registros
INSERT INTO `cad_clientes_financeiro` (`cliente_id`, `limite_credito`, `prazo_pagamento`, `id`) VALUES
  (910001, 1500, 15, 910001),
  (910002, 800, 10, 910002),
  (910003, 2000, 30, 910003);

-- cad_clientes_indicacoes: 3 registros
INSERT INTO `cad_clientes_indicacoes` (`cliente_id`, `indicador_nome`, `indicador_telefone`, `id`) VALUES
  (910001, 'Pedro Martins', '11988880001', 910001),
  (910002, 'Ana Paula', '11988880002', 910002),
  (910003, 'João Ribeiro', '11988880003', 910003);

-- cad_clientes_lgpd_consentimentos: 3 registros
INSERT INTO `cad_clientes_lgpd_consentimentos` (`cliente_id`, `tipo`, `aceito`, `canal`, `data_consentimento`, `id`) VALUES
  (910001, 1, 1, 'PRESENCIAL', '2026-11-01 10:00:00', 910001),
  (910002, 1, 1, 'WEB', '2026-11-02 10:00:00', 910002),
  (910003, 2, 0, 'PRESENCIAL', '2026-11-03 10:00:00', 910003);

-- cad_fornecedores_segmentos: 3 registros
INSERT INTO `cad_fornecedores_segmentos` (`nome`, `id`) VALUES
  ('Peças de motor', 910001),
  ('Componentes elétricos', 910002),
  ('Pneus e transmissão', 910003);

-- cad_fornecedores: 3 registros
INSERT INTO `cad_fornecedores` (`pessoa_id`, `codigo`, `tipo`, `segmento_principal_id`, `prazo_entrega_medio`, `nota_media`, `id`) VALUES
  (910004, 'FOR-910001', 'DISTRIBUIDOR', 910001, 2, 4.7, 910001),
  (910005, 'FOR-910002', 'ATACADISTA', 910002, 3, 4.5, 910002),
  (910006, 'FOR-910003', 'FABRICANTE', 910003, 5, 4.8, 910003);

-- cad_fornecedores_segmentos_rel: 3 registros
INSERT INTO `cad_fornecedores_segmentos_rel` (`fornecedor_id`, `segmento_id`) VALUES
  (910001, 910001),
  (910002, 910002),
  (910003, 910003);

-- cad_fornecedores_representantes: 3 registros
INSERT INTO `cad_fornecedores_representantes` (`fornecedor_id`, `pessoa_id`, `cargo`, `preferencial`, `id`) VALUES
  (910001, 910001, 'Representante comercial', 1, 910001),
  (910002, 910002, 'Consultora de vendas', 1, 910002),
  (910003, 910003, 'Gerente de contas', 1, 910003);

-- cad_fornecedores_avaliacoes: 3 registros
INSERT INTO `cad_fornecedores_avaliacoes` (`fornecedor_id`, `data_avaliacao`, `nota`, `categoria`, `comentarios`, `id`) VALUES
  (910001, '2026-11-01 11:00:00', 4.8, 'ENTREGA', 'Entrega no prazo', 910001),
  (910002, '2026-11-02 11:00:00', 4.5, 'QUALIDADE', 'Peças bem embaladas', 910002),
  (910003, '2026-11-03 11:00:00', 4.9, 'ATENDIMENTO', 'Atendimento ágil', 910003);

-- cad_fornecedores_bancos: 3 registros
INSERT INTO `cad_fornecedores_bancos` (`fornecedor_id`, `banco`, `agencia`, `conta`, `principal`, `id`) VALUES
  (910001, 'Banco Exemplo A', '0001', '10001', 1, 910001),
  (910002, 'Banco Exemplo B', '0002', '10002', 1, 910002),
  (910003, 'Banco Exemplo C', '0003', '10003', 1, 910003);

-- cad_fornecedores_certificacoes: 3 registros
INSERT INTO `cad_fornecedores_certificacoes` (`fornecedor_id`, `titulo`, `instituicao`, `id`) VALUES
  (910001, 'Controle de qualidade de peças', 'Instituto Técnico Exemplo', 910001),
  (910002, 'Gestão de distribuição', 'Instituto Técnico Exemplo', 910002),
  (910003, 'Qualidade de componentes', 'Instituto Técnico Exemplo', 910003);

-- cad_prestadores: 3 registros
INSERT INTO `cad_prestadores` (`pessoa_id`, `codigo`, `tipo_vinculo`, `valor_hora`, `id`) VALUES
  (910001, 'PRE-910001', 'INTERNO', 85, 910001),
  (910002, 'PRE-910002', 'INTERNO', 95, 910002),
  (910003, 'PRE-910003', 'TERCEIRIZADO', 110, 910003);

-- cad_mecanicos: 3 registros
INSERT INTO `cad_mecanicos` (`prestador_id`, `matricula`, `nivel`, `id`) VALUES
  (910001, 'MEC-910001', 'SENIOR', 910001),
  (910002, 'MEC-910002', 'PLENO', 910002),
  (910003, 'MEC-910003', 'ESPECIALISTA', 910003);

-- cad_atividades_profissionais: 3 registros
INSERT INTO `cad_atividades_profissionais` (`codigo`, `nome`, `descricao`, `id`) VALUES
  ('DIAGNOSTICO_AVANCADO', 'Diagnóstico avançado', 'Diagnóstico de falhas complexas em motocicletas', 910001),
  ('REVISAO_PREVENTIVA', 'Revisão preventiva', 'Revisão programada de motocicletas', 910002),
  ('ALINHAMENTO_RODAS', 'Alinhamento de rodas', 'Verificação e alinhamento de rodas de motocicletas', 910003);

-- cad_prestadores_atividades: 3 registros
INSERT INTO `cad_prestadores_atividades` (`prestador_id`, `atividade_profissional_id`, `principal`, `nivel`) VALUES
  (910001, 910001, 1, 'AVANCADO'),
  (910002, 910002, 1, 'AVANCADO'),
  (910003, 910003, 1, 'ESPECIALISTA');

-- cad_prestadores_disponibilidades: 3 registros
INSERT INTO `cad_prestadores_disponibilidades` (`prestador_id`, `dia_semana`, `hora_inicio`, `hora_fim`, `id`) VALUES
  (910001, 1, '08:00:00', '17:00:00', 910001),
  (910002, 2, '08:00:00', '17:00:00', 910002),
  (910003, 3, '09:00:00', '18:00:00', 910003);

-- cad_prestadores_experiencias: 3 registros
INSERT INTO `cad_prestadores_experiencias` (`prestador_id`, `empresa`, `cargo`, `data_inicio`, `id`) VALUES
  (910001, 'Oficina Moto Centro', 'Mecânico', '2018-01-01', 910001),
  (910002, 'Elétrica Duas Rodas', 'Eletricista', '2019-02-01', 910002),
  (910003, 'Injeção Moto Tech', 'Técnico', '2020-03-01', 910003);

-- cad_prestadores_certificacoes: 3 registros
INSERT INTO `cad_prestadores_certificacoes` (`prestador_id`, `titulo`, `instituicao`, `id`) VALUES
  (910001, 'Manutenção de motores', 'Centro Técnico Exemplo', 910001),
  (910002, 'Elétrica de motocicletas', 'Centro Técnico Exemplo', 910002),
  (910003, 'Diagnóstico de injeção', 'Centro Técnico Exemplo', 910003);

-- cad_veiculos_marcas: 3 registros
INSERT INTO `cad_veiculos_marcas` (`nome`, `id`) VALUES
  ('Honda', 910001),
  ('Yamaha', 910002),
  ('Suzuki', 910003);

-- cad_veiculos_modelos: 3 registros
INSERT INTO `cad_veiculos_modelos` (`marca_id`, `nome`, `cilindrada`, `id`) VALUES
  (910001, 'CG 160 Titan', 160, 910001),
  (910002, 'Fazer FZ25', 250, 910002),
  (910003, 'GSX-S750', 750, 910003);

-- cad_veiculos: 3 registros
INSERT INTO `cad_veiculos` (`cliente_id`, `marca_id`, `modelo_id`, `codigo`, `placa`, `ano_fabricacao`, `ano_modelo`, `cor`, `combustivel`, `quilometragem`, `id`) VALUES
  (910001, 910001, 910001, 'MOTO-910001', 'ABC1D23', 2022, 2023, 'Preta', 'FLEX', 18500, 910001),
  (910002, 910002, 910002, 'MOTO-910002', 'DEF2G34', 2021, 2022, 'Azul', 'GASOLINA', 24500, 910002),
  (910003, 910003, 910003, 'MOTO-910003', 'GHI3J45', 2020, 2020, 'Vermelha', 'GASOLINA', 12900, 910003);

-- est_categorias: 3 registros
INSERT INTO `est_categorias` (`nome`, `id`) VALUES
  ('Filtros', 910001),
  ('Sistema de freios', 910002),
  ('Transmissão', 910003);

-- est_fabricantes: 3 registros
INSERT INTO `est_fabricantes` (`nome`, `id`) VALUES
  ('Fabricante Exemplo de Filtros', 910001),
  ('Fabricante Exemplo de Freios', 910002),
  ('Fabricante Exemplo de Transmissão', 910003);

-- est_localizacoes: 3 registros
INSERT INTO `est_localizacoes` (`codigo`, `nome`, `id`) VALUES
  ('A-01', 'Prateleira A1', 910001),
  ('B-02', 'Prateleira B2', 910002),
  ('C-03', 'Prateleira C3', 910003);

-- est_pecas: 3 registros
INSERT INTO `est_pecas` (`codigo`, `nome`, `categoria_id`, `fabricante_id`, `localizacao_id`, `quantidade_estoque`, `estoque_minimo`, `custo_medio`, `preco_venda`, `id`) VALUES
  ('PEC-910001', 'Filtro de óleo para motocicleta', 910001, 910001, 910001, 30, 5, 18.5, 32.9, 910001),
  ('PEC-910002', 'Pastilha de freio dianteira', 910002, 910002, 910002, 20, 4, 48, 85, 910002),
  ('PEC-910003', 'Kit de transmissão', 910003, 910003, 910003, 12, 3, 120, 210, 910003);

-- est_pecas_fornecedores: 3 registros
INSERT INTO `est_pecas_fornecedores` (`peca_id`, `fornecedor_id`, `custo_atual`, `principal`, `id`) VALUES
  (910001, 910001, 18.5, 1, 910001),
  (910002, 910002, 48, 1, 910002),
  (910003, 910003, 120, 1, 910003);

-- est_pecas_anexos: 3 registros
INSERT INTO `est_pecas_anexos` (`peca_id`, `nome`, `tipo`, `url`, `id`) VALUES
  (910001, 'filtro-oleo.jpg', 'IMAGEM', 'seed/pecas/910001/foto.jpg', 910001),
  (910002, 'pastilha-freio.jpg', 'IMAGEM', 'seed/pecas/910002/foto.jpg', 910002),
  (910003, 'kit-transmissao.jpg', 'IMAGEM', 'seed/pecas/910003/foto.jpg', 910003);

-- est_movimentacoes: 3 registros
INSERT INTO `est_movimentacoes` (`peca_id`, `tipo`, `quantidade`, `custo_unitario`, `observacao`, `id`) VALUES
  (910001, 'ENTRADA', 30, 18.5, 'Estoque inicial de demonstração', 910001),
  (910002, 'ENTRADA', 20, 48, 'Estoque inicial de demonstração', 910002),
  (910003, 'ENTRADA', 12, 120, 'Estoque inicial de demonstração', 910003);

-- est_pecas_historico: 3 registros
INSERT INTO `est_pecas_historico` (`peca_id`, `campo`, `valor_anterior`, `valor_novo`, `id`) VALUES
  (910001, 'preco_venda', '30.00', '32.90', 910001),
  (910002, 'preco_venda', '80.00', '85.00', 910002),
  (910003, 'preco_venda', '200.00', '210.00', 910003);

-- os_ordens: 3 registros
INSERT INTO `os_ordens` (`numero`, `cliente_id`, `veiculo_id`, `descricao_problema`, `diagnostico`, `status`, `data_abertura`, `valor_pecas`, `valor_servicos`, `valor_total`, `id`) VALUES
  (910001, 910001, 910001, 'Troca de óleo e revisão preventiva', 'Revisão periódica indicada', 'CONCLUIDA', '2026-11-05 08:30:00', 32.9, 120, 152.9, 910001),
  (910002, 910002, 910002, 'Ruído no freio dianteiro', 'Pastilhas desgastadas', 'EM_EXECUCAO', '2026-11-06 09:00:00', 85, 95, 180, 910002),
  (910003, 910003, NULL, 'Diagnóstico elétrico sem veículo apresentado', NULL, 'ABERTA', '2026-11-07 10:00:00', 0, 110, 110, 910003);

-- os_itens: 3 registros
INSERT INTO `os_itens` (`ordem_servico_id`, `tipo`, `descricao`, `atividade_profissional_id`, `prestador_id`, `quantidade`, `valor_unitario`, `total`, `status`, `id`) VALUES
  (910001, 'SERVICO', 'Revisão preventiva e troca de óleo', 910002, 910002, 1, 120, 120, 'CONCLUIDO', 910001),
  (910002, 'SERVICO', 'Diagnóstico e revisão de freios', 910001, 910001, 1, 95, 95, 'EM_EXECUCAO', 910002),
  (910003, 'SERVICO', 'Diagnóstico avançado do sistema elétrico', 910003, 910003, 1, 110, 110, 'PENDENTE', 910003);

-- os_anexos: 3 registros
INSERT INTO `os_anexos` (`ordem_servico_id`, `nome`, `tipo`, `url`, `id`) VALUES
  (910001, 'revisao.jpg', 'IMAGEM', 'seed/os/910001/revisao.jpg', 910001),
  (910002, 'freio.jpg', 'IMAGEM', 'seed/os/910002/freio.jpg', 910002),
  (910003, 'diagnostico.pdf', 'DOCUMENTO', 'seed/os/910003/diagnostico.pdf', 910003);

-- os_checklists: 3 registros
INSERT INTO `os_checklists` (`ordem_servico_id`, `item`, `categoria`, `status`, `responsavel_prestador_id`, `id`) VALUES
  (910001, 'Nível do óleo', 'MOTOR', 'OK', 910002, 910001),
  (910002, 'Espessura da pastilha', 'FREIOS', 'ATENCAO', 910001, 910002),
  (910003, 'Teste de bateria', 'ELETRICA', 'PENDENTE', 910003, 910003);

-- os_observacoes: 3 registros
INSERT INTO `os_observacoes` (`ordem_servico_id`, `texto`, `tipo`, `id`) VALUES
  (910001, 'Cliente autorizou revisão completa', 'INTERNA', 910001),
  (910002, 'Aguardando aprovação de troca de pastilha', 'INTERNA', 910002),
  (910003, 'Cliente apresentará veículo posteriormente', 'INTERNA', 910003);

-- os_avaliacoes: 3 registros
INSERT INTO `os_avaliacoes` (`ordem_servico_id`, `cliente_id`, `nota`, `comentario`, `id`) VALUES
  (910001, 910001, 5, 'Atendimento excelente', 910001),
  (910002, 910002, 4, 'Equipe atenciosa', 910002),
  (910003, 910003, 5, 'Bom esclarecimento inicial', 910003);

-- os_ordens_historico: 3 registros
INSERT INTO `os_ordens_historico` (`ordem_servico_id`, `campo`, `valor_antigo`, `valor_novo`, `id`) VALUES
  (910001, 'status', 'ABERTA', 'CONCLUIDA', 910001),
  (910002, 'status', 'ABERTA', 'EM_EXECUCAO', 910002),
  (910003, 'status', NULL, 'ABERTA', 910003);

-- os_pagamentos: 3 registros
INSERT INTO `os_pagamentos` (`ordem_servico_id`, `valor`, `status`, `metodo`, `data_pagamento`, `id`) VALUES
  (910001, 152.9, 'PAGO', 'PIX', '2026-11-05 16:00:00', 910001),
  (910002, 180, 'PENDENTE', 'CARTAO', NULL, 910002),
  (910003, 110, 'PENDENTE', 'DINHEIRO', NULL, 910003);

-- fin_metodos_pagamento: 3 registros
INSERT INTO `fin_metodos_pagamento` (`nome`, `tipo`, `id`, `taxa_percentual`) VALUES
  ('PIX', 'PIX', 910001, NULL),
  ('Cartão de crédito', 'CREDITO', 910002, 2.99),
  ('Dinheiro', 'DINHEIRO', 910003, NULL);

-- fin_contas_pagar: 3 registros
INSERT INTO `fin_contas_pagar` (`fornecedor_id`, `descricao`, `valor_original`, `data_emissao`, `data_vencimento`, `id`) VALUES
  (910001, 'Compra de filtros de óleo', 555, '2026-11-01', '2026-12-01', 910001),
  (910002, 'Compra de pastilhas de freio', 960, '2026-11-02', '2026-12-02', 910002),
  (910003, 'Compra de kits de transmissão', 1440, '2026-11-03', '2026-12-03', 910003);

-- fin_contas_receber: 3 registros
INSERT INTO `fin_contas_receber` (`cliente_id`, `ordem_servico_id`, `descricao`, `valor_original`, `valor_recebido`, `data_vencimento`, `status`, `id`) VALUES
  (910001, 910001, 'Revisão preventiva OS 910001', 152.9, 152.9, '2026-11-05', 'PAGA', 910001),
  (910002, 910002, 'Freios OS 910002', 180, NULL, '2026-11-20', NULL, 910002),
  (910003, 910003, 'Diagnóstico OS 910003', 110, NULL, '2026-11-25', NULL, 910003);

-- fin_pagamentos: 3 registros
INSERT INTO `fin_pagamentos` (`conta_receber_id`, `metodo_pagamento_id`, `valor`, `data_pagamento`, `tipo`, `id`, `conta_pagar_id`) VALUES
  (910001, 910001, 152.9, '2026-11-05 16:00:00', 'RECEBIMENTO', 910001, NULL),
  (NULL, 910003, 100, '2026-11-06 16:00:00', 'PAGAMENTO', 910002, 910001),
  (NULL, 910001, 150, '2026-11-07 16:00:00', 'PAGAMENTO', 910003, 910002);

-- fin_lancamentos: 3 registros
INSERT INTO `fin_lancamentos` (`tipo`, `categoria`, `descricao`, `valor`, `data_competencia`, `origem_tipo`, `origem_id`, `id`) VALUES
  ('ENTRADA', 'SERVICOS', 'Recebimento revisão preventiva', 152.9, '2026-11-05', 'OS', 910001, 910001),
  ('SAIDA', 'ESTOQUE', 'Pagamento parcial de filtros', 100, '2026-11-06', 'CONTA_PAGAR', 910001, 910002),
  ('SAIDA', 'ESTOQUE', 'Pagamento parcial de pastilhas', 150, '2026-11-07', 'CONTA_PAGAR', 910002, 910003);

-- fin_historico: 3 registros
INSERT INTO `fin_historico` (`entidade`, `entidade_id`, `acao`, `dados_novos`, `id`) VALUES
  ('fin_contas_receber', 910001, 'CRIACAO', '{"status":"PAGA"}', 910001),
  ('fin_contas_pagar', 910001, 'CRIACAO', '{"status":"ABERTA"}', 910002),
  ('fin_pagamentos', 910001, 'CRIACAO', '{"tipo":"RECEBIMENTO"}', 910003);

-- fin_anexos: 3 registros
INSERT INTO `fin_anexos` (`conta_pagar_id`, `nome`, `tipo`, `url`, `id`, `conta_receber_id`, `pagamento_id`) VALUES
  (910001, 'nota-filtros.pdf', 'DOCUMENTO', 'seed/financeiro/nota-filtros.pdf', 910001, NULL, NULL),
  (NULL, 'comprovante-revisao.pdf', 'COMPROVANTE', 'seed/financeiro/comprovante-revisao.pdf', 910002, 910001, NULL),
  (NULL, 'comprovante-pagamento.pdf', 'COMPROVANTE', 'seed/financeiro/comprovante-pagamento.pdf', 910003, NULL, 910002);

-- seg_modulos: 3 registros
INSERT INTO `seg_modulos` (`nome`, `descricao`, `rota`, `ordem`, `id`) VALUES
  ('Cadastro', 'Pessoas, clientes e fornecedores', '/cadastro', 1, 910001),
  ('Ordens de Serviço', 'Abertura e execução de OS', '/ordens-servico', 2, 910002),
  ('Estoque', 'Peças e movimentações', '/estoque', 3, 910003);

-- seg_perfis: 3 registros
INSERT INTO `seg_perfis` (`nome`, `descricao`, `nivel`, `id`) VALUES
  ('Administrador', 'Administração do sistema', 100, 910001),
  ('Atendente', 'Atendimento e OS', 50, 910002),
  ('Estoquista', 'Controle de estoque', 40, 910003);

-- seg_permissoes: 3 registros
INSERT INTO `seg_permissoes` (`modulo_id`, `acao`, `descricao`, `id`) VALUES
  (910001, 'LER', 'Consultar cadastros', 910001),
  (910002, 'EDITAR', 'Alterar ordens de serviço', 910002),
  (910003, 'GERENCIAR', 'Gerenciar estoque', 910003);

-- seg_perfis_permissoes: 3 registros
INSERT INTO `seg_perfis_permissoes` (`perfil_id`, `permissao_id`) VALUES
  (910001, 910001),
  (910002, 910002),
  (910003, 910003);

-- seg_usuarios: 3 registros
INSERT INTO `seg_usuarios` (`nome`, `email`, `login`, `senha`, `status`, `id`) VALUES
  ('Admin Demonstração', 'admin@oficina.exemplo.invalid', 'admin_seed_910001', '!CONTA_SEM_SENHA_VALIDADA_SEED_910001!', 0, 910001),
  ('Atendimento Demonstração', 'atendimento@oficina.exemplo.invalid', 'atendimento_seed_910002', '!CONTA_SEM_SENHA_VALIDADA_SEED_910002!', 0, 910002),
  ('Estoque Demonstração', 'estoque@oficina.exemplo.invalid', 'estoque_seed_910003', '!CONTA_SEM_SENHA_VALIDADA_SEED_910003!', 0, 910003);

-- seg_usuarios_perfis: 3 registros
INSERT INTO `seg_usuarios_perfis` (`usuario_id`, `perfil_id`) VALUES
  (910001, 910001),
  (910002, 910002),
  (910003, 910003);

-- seg_refresh_tokens: 3 registros
INSERT INTO `seg_refresh_tokens` (`usuario_id`, `token_hash`, `expira_em`, `revogado_em`, `motivo_revogacao`, `id`) VALUES
  (910001, 'SEED_INUTILIZAVEL_910001', '2020-01-01 00:00:00', '2020-01-01 00:00:00', 'Token fictício para testes', 910001),
  (910002, 'SEED_INUTILIZAVEL_910002', '2020-01-01 00:00:00', '2020-01-01 00:00:00', 'Token fictício para testes', 910002),
  (910003, 'SEED_INUTILIZAVEL_910003', '2020-01-01 00:00:00', '2020-01-01 00:00:00', 'Token fictício para testes', 910003);

-- seg_audit_log: 3 registros
INSERT INTO `seg_audit_log` (`usuario_id`, `login`, `acao`, `modulo`, `descricao`, `id`) VALUES
  (910001, 'admin_seed_910001', 'LOGIN_BLOQUEADO', 'SEGURANCA', 'Conta de demonstração inativa', 910001),
  (910002, 'atendimento_seed_910002', 'CONSULTA', 'CADASTRO', 'Evento fictício de demonstração', 910002),
  (910003, 'estoque_seed_910003', 'CONSULTA', 'ESTOQUE', 'Evento fictício de demonstração', 910003);

COMMIT;

-- Conferencia: execute SELECT COUNT(*) em cada tabela se necessario.
