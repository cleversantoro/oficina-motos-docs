-- ============================================================================
-- OFICINA MOTOS - Ajuste de colunas de auditoria (BaseEntity)
-- Banco: oficina_db_new | MySQL 8.0+
-- Objetivo: Garantir que todas as tabelas cujas entidades herdam BaseEntity
--           possuam as colunas created_at, updated_at e deleted_at.
--
-- Tabelas intencionalmente excluídas (não herdam BaseEntity):
--   - cad_pessoas_pf
--   - cad_pessoas_pj
--   - cad_fornecedores_segmentos_rel
--   - cad_prestadores_atividades
--   - seg_perfis_permissoes
--   - seg_usuarios_perfis
-- ============================================================================

USE `oficina_db_new`;

-- ---------------------------------------------------------------------------
-- CADASTRO: clientes, fornecedores, prestadores e veículos
-- ---------------------------------------------------------------------------
ALTER TABLE cad_clientes_origens
  ADD COLUMN deleted_at DATETIME(6) NULL AFTER updated_at;

ALTER TABLE cad_fornecedores_segmentos
  ADD COLUMN deleted_at DATETIME(6) NULL AFTER updated_at;

ALTER TABLE cad_atividades_profissionais
  ADD COLUMN deleted_at DATETIME(6) NULL AFTER updated_at;

ALTER TABLE cad_prestadores_disponibilidades
  ADD COLUMN updated_at DATETIME(6) NULL ON UPDATE CURRENT_TIMESTAMP(6) AFTER created_at,
  ADD COLUMN deleted_at DATETIME(6) NULL AFTER updated_at;

ALTER TABLE cad_prestadores_experiencias
  ADD COLUMN deleted_at DATETIME(6) NULL AFTER updated_at;

ALTER TABLE cad_prestadores_certificacoes
  ADD COLUMN deleted_at DATETIME(6) NULL AFTER updated_at;

ALTER TABLE cad_veiculos_marcas
  ADD COLUMN updated_at DATETIME(6) NULL ON UPDATE CURRENT_TIMESTAMP(6) AFTER created_at,
  ADD COLUMN deleted_at DATETIME(6) NULL AFTER updated_at;

ALTER TABLE cad_veiculos_modelos
  ADD COLUMN updated_at DATETIME(6) NULL ON UPDATE CURRENT_TIMESTAMP(6) AFTER created_at,
  ADD COLUMN deleted_at DATETIME(6) NULL AFTER updated_at;

-- ---------------------------------------------------------------------------
-- ESTOQUE
-- ---------------------------------------------------------------------------
ALTER TABLE est_categorias
  ADD COLUMN deleted_at DATETIME(6) NULL AFTER updated_at;

ALTER TABLE est_fabricantes
  ADD COLUMN deleted_at DATETIME(6) NULL AFTER updated_at;

ALTER TABLE est_localizacoes
  ADD COLUMN updated_at DATETIME(6) NULL ON UPDATE CURRENT_TIMESTAMP(6) AFTER created_at,
  ADD COLUMN deleted_at DATETIME(6) NULL AFTER updated_at;

ALTER TABLE est_pecas_fornecedores
  ADD COLUMN deleted_at DATETIME(6) NULL AFTER updated_at;

ALTER TABLE est_pecas_anexos
  ADD COLUMN updated_at DATETIME(6) NULL ON UPDATE CURRENT_TIMESTAMP(6) AFTER created_at;

ALTER TABLE est_movimentacoes
  ADD COLUMN updated_at DATETIME(6) NULL ON UPDATE CURRENT_TIMESTAMP(6) AFTER created_at,
  ADD COLUMN deleted_at DATETIME(6) NULL AFTER updated_at;

ALTER TABLE est_pecas_historico
  ADD COLUMN updated_at DATETIME(6) NULL ON UPDATE CURRENT_TIMESTAMP(6) AFTER created_at,
  ADD COLUMN deleted_at DATETIME(6) NULL AFTER updated_at;

-- ---------------------------------------------------------------------------
-- ORDEM DE SERVIÇO
-- ---------------------------------------------------------------------------
ALTER TABLE os_anexos
  ADD COLUMN updated_at DATETIME(6) NULL ON UPDATE CURRENT_TIMESTAMP(6) AFTER created_at;

ALTER TABLE os_checklists
  ADD COLUMN deleted_at DATETIME(6) NULL AFTER updated_at;

ALTER TABLE os_observacoes
  ADD COLUMN updated_at DATETIME(6) NULL ON UPDATE CURRENT_TIMESTAMP(6) AFTER created_at;

ALTER TABLE os_avaliacoes
  ADD COLUMN created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  ADD COLUMN updated_at DATETIME(6) NULL ON UPDATE CURRENT_TIMESTAMP(6),
  ADD COLUMN deleted_at DATETIME(6) NULL;

ALTER TABLE os_ordens_historico
  ADD COLUMN created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  ADD COLUMN updated_at DATETIME(6) NULL ON UPDATE CURRENT_TIMESTAMP(6),
  ADD COLUMN deleted_at DATETIME(6) NULL;

ALTER TABLE os_pagamentos
  ADD COLUMN deleted_at DATETIME(6) NULL AFTER updated_at;

-- ---------------------------------------------------------------------------
-- FINANCEIRO
-- ---------------------------------------------------------------------------
ALTER TABLE fin_metodos_pagamento
  ADD COLUMN deleted_at DATETIME(6) NULL AFTER updated_at;

ALTER TABLE fin_pagamentos
  ADD COLUMN updated_at DATETIME(6) NULL ON UPDATE CURRENT_TIMESTAMP(6) AFTER created_at,
  ADD COLUMN deleted_at DATETIME(6) NULL AFTER updated_at;

ALTER TABLE fin_lancamentos
  ADD COLUMN created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  ADD COLUMN updated_at DATETIME(6) NULL ON UPDATE CURRENT_TIMESTAMP(6),
  ADD COLUMN deleted_at DATETIME(6) NULL;

ALTER TABLE fin_historico
  ADD COLUMN updated_at DATETIME(6) NULL ON UPDATE CURRENT_TIMESTAMP(6) AFTER created_at,
  ADD COLUMN deleted_at DATETIME(6) NULL AFTER updated_at;

ALTER TABLE fin_anexos
  ADD COLUMN updated_at DATETIME(6) NULL ON UPDATE CURRENT_TIMESTAMP(6) AFTER created_at,
  ADD COLUMN deleted_at DATETIME(6) NULL AFTER updated_at;

-- ---------------------------------------------------------------------------
-- SEGURANÇA
-- ---------------------------------------------------------------------------
ALTER TABLE seg_modulos
  ADD COLUMN deleted_at DATETIME(6) NULL AFTER updated_at;

ALTER TABLE seg_permissoes
  ADD COLUMN updated_at DATETIME(6) NULL ON UPDATE CURRENT_TIMESTAMP(6) AFTER created_at,
  ADD COLUMN deleted_at DATETIME(6) NULL AFTER updated_at;

ALTER TABLE seg_refresh_tokens
  ADD COLUMN deleted_at DATETIME(6) NULL AFTER updated_at;

ALTER TABLE seg_audit_log
  ADD COLUMN updated_at DATETIME(6) NULL ON UPDATE CURRENT_TIMESTAMP(6) AFTER created_at,
  ADD COLUMN deleted_at DATETIME(6) NULL AFTER updated_at;

-- ---------------------------------------------------------------------------
-- VERIFICAÇÃO PÓS-EXECUÇÃO (deve retornar 0 linhas)
-- ---------------------------------------------------------------------------
SELECT
  t.table_name,
  MAX(CASE WHEN c.column_name = 'created_at' THEN 1 ELSE 0 END) AS tem_created_at,
  MAX(CASE WHEN c.column_name = 'updated_at' THEN 1 ELSE 0 END) AS tem_updated_at,
  MAX(CASE WHEN c.column_name = 'deleted_at' THEN 1 ELSE 0 END) AS tem_deleted_at
FROM information_schema.tables t
LEFT JOIN information_schema.columns c
  ON c.table_schema = t.table_schema
 AND c.table_name = t.table_name
WHERE t.table_schema = DATABASE()
  AND t.table_type = 'BASE TABLE'
  AND t.table_name NOT IN (
    'cad_pessoas_pf',
    'cad_pessoas_pj',
    'cad_fornecedores_segmentos_rel',
    'cad_prestadores_atividades',
    'seg_perfis_permissoes',
    'seg_usuarios_perfis'
  )
GROUP BY t.table_name
HAVING tem_created_at = 0 OR tem_updated_at = 0 OR tem_deleted_at = 0
ORDER BY t.table_name;
