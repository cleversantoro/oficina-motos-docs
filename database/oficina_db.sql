-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: mysql-server
-- Tempo de geração: 29/11/2026 às 02:34
-- Versão do servidor: 8.0.44
-- Versão do PHP: 8.3.26

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Banco de dados: `oficina_db`
--
CREATE DATABASE IF NOT EXISTS `oficina_db` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE `oficina_db`;

-- --------------------------------------------------------

--
-- Estrutura para tabela `cad_atividades_profissionais`
--

DROP TABLE IF EXISTS `cad_atividades_profissionais`;
CREATE TABLE `cad_atividades_profissionais` (
  `id` bigint UNSIGNED NOT NULL,
  `codigo` varchar(40) NOT NULL,
  `nome` varchar(120) NOT NULL,
  `descricao` varchar(300) DEFAULT NULL,
  `ativo` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `cad_atividades_profissionais`
--

INSERT INTO `cad_atividades_profissionais` (`id`, `codigo`, `nome`, `descricao`, `ativo`, `created_at`, `updated_at`, `deleted_at`) VALUES
(1, 'MEC_GERAL', 'Mecânica geral', 'Manutenção mecânica geral de motocicletas', 1, '2026-11-19 20:00:03.318439', NULL, NULL),
(2, 'ELETRICA', 'Elétrica', 'Diagnóstico e manutenção do sistema elétrico', 1, '2026-11-19 20:00:03.318439', NULL, NULL),
(3, 'INJECAO', 'Injeção eletrônica', 'Diagnóstico e manutenção de injeção eletrônica', 1, '2026-11-19 20:00:03.318439', NULL, NULL),
(4, 'TRANSMISSAO', 'Transmissão', 'Manutenção de embreagem, corrente e transmissão', 1, '2026-11-19 20:00:03.318439', NULL, NULL),
(5, 'FREIOS', 'Freios', 'Manutenção do sistema de freios', 1, '2026-11-19 20:00:03.318439', NULL, NULL),
(6, 'SUSPENSAO', 'Suspensão', 'Manutenção de suspensão dianteira e traseira', 1, '2026-11-19 20:00:03.318439', NULL, NULL),
(7, 'PNEUS', 'Pneus e rodas', 'Montagem, balanceamento e reparos de pneus e rodas', 1, '2026-11-19 20:00:03.318439', NULL, NULL),
(910001, 'DIAGNOSTICO_AVANCADO', 'Diagnóstico avançado', 'Diagnóstico de falhas complexas em motocicletas', 1, '2026-11-20 19:06:34.781979', NULL, NULL),
(910002, 'REVISAO_PREVENTIVA', 'Revisão preventiva', 'Revisão programada de motocicletas', 1, '2026-11-20 19:06:34.781979', NULL, NULL),
(910003, 'ALINHAMENTO_RODAS', 'Alinhamento de rodas', 'Verificação e alinhamento de rodas de motocicletas', 1, '2026-11-20 19:06:34.781979', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `cad_clientes`
--

DROP TABLE IF EXISTS `cad_clientes`;
CREATE TABLE `cad_clientes` (
  `id` bigint UNSIGNED NOT NULL,
  `pessoa_id` bigint UNSIGNED NOT NULL,
  `codigo` bigint UNSIGNED NOT NULL,
  `status` int NOT NULL DEFAULT '1',
  `vip` tinyint(1) NOT NULL DEFAULT '0',
  `origem_id` bigint UNSIGNED DEFAULT NULL,
  `observacoes` varchar(500) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `cad_clientes`
--

INSERT INTO `cad_clientes` (`id`, `pessoa_id`, `codigo`, `status`, `vip`, `origem_id`, `observacoes`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910001, 910001, 1, 1, 910001, NULL, '2026-11-20 19:06:34.776727', '2026-11-20 19:39:52.170712', NULL),
(910002, 910002, 910002, 1, 0, 910002, NULL, '2026-11-20 19:06:34.776727', '2026-11-20 19:39:55.963458', NULL),
(910003, 910003, 910003, 1, 0, 910003, NULL, '2026-11-20 19:06:34.776727', '2026-11-20 19:39:58.184927', NULL),
(910004, 910007, 910004, 1, 1, 910004, 'Cliente corporativo VIP com atendimento prioritário de frota.', '2026-11-28 00:12:37.849268', NULL, NULL),
(910005, 910008, 910005, 1, 1, 910002, 'Necessita aprovação prévia por e-mail para serviços acima de R$ 1.500,00.', '2026-11-28 00:12:37.857340', NULL, NULL),
(910006, 910009, 910006, 1, 0, 910005, 'Manutenções corretivas e troca de óleo quinzenal.', '2026-11-28 00:12:37.864312', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `cad_clientes_financeiro`
--

DROP TABLE IF EXISTS `cad_clientes_financeiro`;
CREATE TABLE `cad_clientes_financeiro` (
  `id` bigint UNSIGNED NOT NULL,
  `cliente_id` bigint UNSIGNED NOT NULL,
  `limite_credito` decimal(18,2) DEFAULT NULL,
  `prazo_pagamento` int DEFAULT NULL,
  `bloqueado` tinyint(1) NOT NULL DEFAULT '0',
  `observacoes` varchar(500) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `cad_clientes_financeiro`
--

INSERT INTO `cad_clientes_financeiro` (`id`, `cliente_id`, `limite_credito`, `prazo_pagamento`, `bloqueado`, `observacoes`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910001, 1500.00, 15, 0, NULL, '2026-11-20 19:06:34.777171', NULL, NULL),
(910002, 910002, 800.00, 10, 0, NULL, '2026-11-20 19:06:34.777171', NULL, NULL),
(910003, 910003, 2000.00, 30, 0, NULL, '2026-11-20 19:06:34.777171', NULL, NULL),
(910004, 910004, 25000.00, 30, 0, 'Faturamento mensal consolidado com vencimento dia 15.', '2026-11-28 00:12:37.850711', NULL, NULL),
(910005, 910005, 40000.00, 45, 0, 'Pagamento via boleto bancário 45 dias após emissão da NF-e.', '2026-11-28 00:12:37.858489', NULL, NULL),
(910006, 910006, 8000.00, 15, 0, 'Pagamento via PIX ou boleto 15 dias.', '2026-11-28 00:12:37.865739', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `cad_clientes_indicacoes`
--

DROP TABLE IF EXISTS `cad_clientes_indicacoes`;
CREATE TABLE `cad_clientes_indicacoes` (
  `id` bigint UNSIGNED NOT NULL,
  `cliente_id` bigint UNSIGNED NOT NULL,
  `indicador_nome` varchar(160) NOT NULL,
  `indicador_telefone` varchar(30) DEFAULT NULL,
  `observacao` varchar(240) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `cad_clientes_indicacoes`
--

INSERT INTO `cad_clientes_indicacoes` (`id`, `cliente_id`, `indicador_nome`, `indicador_telefone`, `observacao`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910001, 'Pedro Martins', '11988880001', NULL, '2026-11-20 19:06:34.777532', NULL, NULL),
(910002, 910002, 'Ana Paula', '11988880002', NULL, '2026-11-20 19:06:34.777532', NULL, NULL),
(910003, 910003, 'João Ribeiro', '11988880003', NULL, '2026-11-20 19:06:34.777532', NULL, NULL),
(910004, 910004, 'Marcelo Tavares (MotoPeças Paulista)', '(11) 99111-2233', 'Indicação de parceiro distribuidor de peças.', '2026-11-28 00:12:37.851397', NULL, NULL),
(910005, 910005, 'Busca Orgânica Google Ads', NULL, 'Chegou pela pesquisa de oficina especializada em frotas.', '2026-11-28 00:12:37.858933', NULL, NULL),
(910006, 910006, 'Equipe Comercial - Visita Tatuapé', '(11) 98888-7766', 'Prospecção presencial na região.', '2026-11-28 00:12:37.866755', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `cad_clientes_lgpd_consentimentos`
--

DROP TABLE IF EXISTS `cad_clientes_lgpd_consentimentos`;
CREATE TABLE `cad_clientes_lgpd_consentimentos` (
  `id` bigint UNSIGNED NOT NULL,
  `cliente_id` bigint UNSIGNED NOT NULL,
  `tipo` int NOT NULL,
  `aceito` tinyint(1) NOT NULL,
  `data_consentimento` datetime(6) DEFAULT NULL,
  `valido_ate` datetime(6) DEFAULT NULL,
  `observacoes` varchar(240) DEFAULT NULL,
  `canal` varchar(80) NOT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `cad_clientes_lgpd_consentimentos`
--

INSERT INTO `cad_clientes_lgpd_consentimentos` (`id`, `cliente_id`, `tipo`, `aceito`, `data_consentimento`, `valido_ate`, `observacoes`, `canal`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910001, 1, 1, '2026-11-01 10:00:00.000000', NULL, NULL, 'PRESENCIAL', '2026-11-20 19:06:34.778170', NULL, NULL),
(910002, 910002, 1, 1, '2026-11-02 10:00:00.000000', NULL, NULL, 'WEB', '2026-11-20 19:06:34.778170', NULL, NULL),
(910003, 910003, 2, 0, '2026-11-03 10:00:00.000000', NULL, NULL, 'PRESENCIAL', '2026-11-20 19:06:34.778170', NULL, NULL),
(910004, 910004, 1, 1, '2026-11-28 00:12:37.851930', '2028-11-28 00:12:37.851930', 'Aceite para comunicações de manutenção e cobrança', 'PORTAL_WEB', '2026-11-28 00:12:37.851930', NULL, NULL),
(910005, 910004, 2, 1, '2026-11-28 00:12:37.851930', '2028-11-28 00:12:37.851930', 'Aceite para envio de avisos via WhatsApp', 'WHATSAPP', '2026-11-28 00:12:37.851930', NULL, NULL),
(910006, 910005, 1, 1, '2026-11-28 00:12:37.859359', '2028-11-28 00:12:37.859359', 'Termo assinado na abertura de cadastro PJ', 'PRESENCIAL', '2026-11-28 00:12:37.859359', NULL, NULL),
(910007, 910006, 1, 1, '2026-11-28 00:12:37.867285', '2027-11-28 00:12:37.867285', 'Consentimento via e-mail corporativo', 'EMAIL', '2026-11-28 00:12:37.867285', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `cad_clientes_origens`
--

DROP TABLE IF EXISTS `cad_clientes_origens`;
CREATE TABLE `cad_clientes_origens` (
  `id` bigint UNSIGNED NOT NULL,
  `nome` varchar(120) NOT NULL,
  `descricao` varchar(240) DEFAULT NULL,
  `ativo` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `cad_clientes_origens`
--

INSERT INTO `cad_clientes_origens` (`id`, `nome`, `descricao`, `ativo`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 'Indicação de cliente', 'Recomendação de cliente existente', 1, '2026-11-20 19:06:34.776390', NULL, NULL),
(910002, 'Pesquisa Google', 'Cliente encontrou a oficina na internet', 1, '2026-11-20 19:06:34.776390', NULL, NULL),
(910003, 'Passagem pela oficina', 'Cliente conheceu a oficina presencialmente', 1, '2026-11-20 19:06:34.776390', NULL, NULL),
(910004, 'Indicação Corporativa', 'Indicação de parceiro comercial ou frotista', 1, '2026-11-28 00:12:37.832720', NULL, NULL),
(910005, 'Prospecção Comercial', 'Contato ativo da equipe comercial da oficina', 1, '2026-11-28 00:12:37.834295', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `cad_fornecedores`
--

DROP TABLE IF EXISTS `cad_fornecedores`;
CREATE TABLE `cad_fornecedores` (
  `id` bigint UNSIGNED NOT NULL,
  `pessoa_id` bigint UNSIGNED NOT NULL,
  `codigo` varchar(40) NOT NULL,
  `tipo` varchar(50) NOT NULL,
  `segmento_principal_id` bigint UNSIGNED DEFAULT NULL,
  `status` varchar(30) NOT NULL DEFAULT 'ATIVO',
  `condicao_pagamento_padrao` varchar(120) DEFAULT NULL,
  `prazo_entrega_medio` int DEFAULT NULL,
  `nota_media` decimal(4,2) DEFAULT NULL,
  `prazo_garantia_padrao` varchar(120) DEFAULT NULL,
  `termos_negociados` varchar(240) DEFAULT NULL,
  `atendimento_personalizado` tinyint(1) NOT NULL DEFAULT '0',
  `retirada_local` tinyint(1) NOT NULL DEFAULT '0',
  `rating_logistica` decimal(4,2) DEFAULT NULL,
  `rating_qualidade` decimal(4,2) DEFAULT NULL,
  `observacoes` varchar(600) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `cad_fornecedores`
--

INSERT INTO `cad_fornecedores` (`id`, `pessoa_id`, `codigo`, `tipo`, `segmento_principal_id`, `status`, `condicao_pagamento_padrao`, `prazo_entrega_medio`, `nota_media`, `prazo_garantia_padrao`, `termos_negociados`, `atendimento_personalizado`, `retirada_local`, `rating_logistica`, `rating_qualidade`, `observacoes`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910004, 'FOR-910001', 'DISTRIBUIDOR', 910001, 'ATIVO', NULL, 2, 4.70, NULL, NULL, 0, 0, NULL, NULL, NULL, '2026-11-20 19:06:34.778923', NULL, NULL),
(910002, 910005, 'FOR-910002', 'ATACADISTA', 910002, 'ATIVO', NULL, 3, 4.50, NULL, NULL, 0, 0, NULL, NULL, NULL, '2026-11-20 19:06:34.778923', NULL, NULL),
(910003, 910006, 'FOR-910003', 'FABRICANTE', 910003, 'ATIVO', NULL, 5, 4.80, NULL, NULL, 0, 0, NULL, NULL, NULL, '2026-11-20 19:06:34.778923', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `cad_fornecedores_avaliacoes`
--

DROP TABLE IF EXISTS `cad_fornecedores_avaliacoes`;
CREATE TABLE `cad_fornecedores_avaliacoes` (
  `id` bigint UNSIGNED NOT NULL,
  `fornecedor_id` bigint UNSIGNED NOT NULL,
  `data_avaliacao` datetime(6) NOT NULL,
  `avaliado_por` varchar(120) DEFAULT NULL,
  `categoria` varchar(60) DEFAULT NULL,
  `nota` decimal(4,2) NOT NULL,
  `comentarios` varchar(400) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `cad_fornecedores_avaliacoes`
--

INSERT INTO `cad_fornecedores_avaliacoes` (`id`, `fornecedor_id`, `data_avaliacao`, `avaliado_por`, `categoria`, `nota`, `comentarios`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910001, '2026-11-01 11:00:00.000000', NULL, 'ENTREGA', 4.80, 'Entrega no prazo', '2026-11-20 19:06:34.780152', NULL, NULL),
(910002, 910002, '2026-11-02 11:00:00.000000', NULL, 'QUALIDADE', 4.50, 'Peças bem embaladas', '2026-11-20 19:06:34.780152', NULL, NULL),
(910003, 910003, '2026-11-03 11:00:00.000000', NULL, 'ATENDIMENTO', 4.90, 'Atendimento ágil', '2026-11-20 19:06:34.780152', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `cad_fornecedores_bancos`
--

DROP TABLE IF EXISTS `cad_fornecedores_bancos`;
CREATE TABLE `cad_fornecedores_bancos` (
  `id` bigint UNSIGNED NOT NULL,
  `fornecedor_id` bigint UNSIGNED NOT NULL,
  `banco` varchar(120) NOT NULL,
  `agencia` varchar(30) DEFAULT NULL,
  `conta` varchar(30) DEFAULT NULL,
  `digito` varchar(5) DEFAULT NULL,
  `tipo_conta` varchar(50) DEFAULT NULL,
  `pix_chave` varchar(160) DEFAULT NULL,
  `observacoes` varchar(240) DEFAULT NULL,
  `principal` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `cad_fornecedores_bancos`
--

INSERT INTO `cad_fornecedores_bancos` (`id`, `fornecedor_id`, `banco`, `agencia`, `conta`, `digito`, `tipo_conta`, `pix_chave`, `observacoes`, `principal`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910001, 'Banco Exemplo A', '0001', '10001', NULL, NULL, NULL, NULL, 1, '2026-11-20 19:06:34.780532', NULL, NULL),
(910002, 910002, 'Banco Exemplo B', '0002', '10002', NULL, NULL, NULL, NULL, 1, '2026-11-20 19:06:34.780532', NULL, NULL),
(910003, 910003, 'Banco Exemplo C', '0003', '10003', NULL, NULL, NULL, NULL, 1, '2026-11-20 19:06:34.780532', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `cad_fornecedores_certificacoes`
--

DROP TABLE IF EXISTS `cad_fornecedores_certificacoes`;
CREATE TABLE `cad_fornecedores_certificacoes` (
  `id` bigint UNSIGNED NOT NULL,
  `fornecedor_id` bigint UNSIGNED NOT NULL,
  `titulo` varchar(160) NOT NULL,
  `instituicao` varchar(160) DEFAULT NULL,
  `data_emissao` date DEFAULT NULL,
  `data_validade` date DEFAULT NULL,
  `codigo_certificacao` varchar(60) DEFAULT NULL,
  `escopo` varchar(200) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `cad_fornecedores_certificacoes`
--

INSERT INTO `cad_fornecedores_certificacoes` (`id`, `fornecedor_id`, `titulo`, `instituicao`, `data_emissao`, `data_validade`, `codigo_certificacao`, `escopo`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910001, 'Controle de qualidade de peças', 'Instituto Técnico Exemplo', NULL, NULL, NULL, NULL, '2026-11-20 19:06:34.780882', NULL, NULL),
(910002, 910002, 'Gestão de distribuição', 'Instituto Técnico Exemplo', NULL, NULL, NULL, NULL, '2026-11-20 19:06:34.780882', NULL, NULL),
(910003, 910003, 'Qualidade de componentes', 'Instituto Técnico Exemplo', NULL, NULL, NULL, NULL, '2026-11-20 19:06:34.780882', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `cad_fornecedores_representantes`
--

DROP TABLE IF EXISTS `cad_fornecedores_representantes`;
CREATE TABLE `cad_fornecedores_representantes` (
  `id` bigint UNSIGNED NOT NULL,
  `fornecedor_id` bigint UNSIGNED NOT NULL,
  `pessoa_id` bigint UNSIGNED NOT NULL,
  `cargo` varchar(120) DEFAULT NULL,
  `principal` tinyint(1) NOT NULL DEFAULT '0',
  `preferencial` tinyint(1) NOT NULL DEFAULT '0',
  `observacoes` varchar(240) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `cad_fornecedores_representantes`
--

INSERT INTO `cad_fornecedores_representantes` (`id`, `fornecedor_id`, `pessoa_id`, `cargo`, `principal`, `preferencial`, `observacoes`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910001, 910001, 'Representante comercial', 0, 1, NULL, '2026-11-20 19:06:34.779786', NULL, NULL),
(910002, 910002, 910002, 'Consultora de vendas', 0, 1, NULL, '2026-11-20 19:06:34.779786', NULL, NULL),
(910003, 910003, 910003, 'Gerente de contas', 0, 1, NULL, '2026-11-20 19:06:34.779786', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `cad_fornecedores_segmentos`
--

DROP TABLE IF EXISTS `cad_fornecedores_segmentos`;
CREATE TABLE `cad_fornecedores_segmentos` (
  `id` bigint UNSIGNED NOT NULL,
  `nome` varchar(120) NOT NULL,
  `descricao` varchar(240) DEFAULT NULL,
  `ativo` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `cad_fornecedores_segmentos`
--

INSERT INTO `cad_fornecedores_segmentos` (`id`, `nome`, `descricao`, `ativo`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 'Peças de motor', NULL, 1, '2026-11-20 19:06:34.778579', NULL, NULL),
(910002, 'Componentes elétricos', NULL, 1, '2026-11-20 19:06:34.778579', NULL, NULL),
(910003, 'Pneus e transmissão', NULL, 1, '2026-11-20 19:06:34.778579', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `cad_fornecedores_segmentos_rel`
--

DROP TABLE IF EXISTS `cad_fornecedores_segmentos_rel`;
CREATE TABLE `cad_fornecedores_segmentos_rel` (
  `fornecedor_id` bigint UNSIGNED NOT NULL,
  `segmento_id` bigint UNSIGNED NOT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `cad_fornecedores_segmentos_rel`
--

INSERT INTO `cad_fornecedores_segmentos_rel` (`fornecedor_id`, `segmento_id`, `created_at`) VALUES
(910001, 910001, '2026-11-20 19:06:34.779385'),
(910002, 910002, '2026-11-20 19:06:34.779385'),
(910003, 910003, '2026-11-20 19:06:34.779385');

-- --------------------------------------------------------

--
-- Estrutura para tabela `cad_mecanicos`
--

DROP TABLE IF EXISTS `cad_mecanicos`;
CREATE TABLE `cad_mecanicos` (
  `id` bigint UNSIGNED NOT NULL,
  `prestador_id` bigint UNSIGNED NOT NULL,
  `matricula` varchar(40) DEFAULT NULL,
  `nivel` varchar(40) DEFAULT NULL,
  `data_admissao` date DEFAULT NULL,
  `observacoes` varchar(500) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `cad_mecanicos`
--

INSERT INTO `cad_mecanicos` (`id`, `prestador_id`, `matricula`, `nivel`, `data_admissao`, `observacoes`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910001, 'MEC-910001', 'SENIOR', NULL, NULL, '2026-11-20 19:06:34.781628', NULL, NULL),
(910002, 910002, 'MEC-910002', 'PLENO', NULL, NULL, '2026-11-20 19:06:34.781628', NULL, NULL),
(910003, 910003, 'MEC-910003', 'ESPECIALISTA', NULL, NULL, '2026-11-20 19:06:34.781628', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `cad_pessoas`
--

DROP TABLE IF EXISTS `cad_pessoas`;
CREATE TABLE `cad_pessoas` (
  `id` bigint UNSIGNED NOT NULL,
  `codigo` bigint UNSIGNED NOT NULL,
  `tipo_pessoa` enum('PF','PJ') NOT NULL,
  `documento` varchar(20) NOT NULL,
  `nome` varchar(180) NOT NULL,
  `nome_exibicao` varchar(180) NOT NULL,
  `ativo` tinyint(1) NOT NULL DEFAULT '1',
  `observacoes` varchar(600) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `cad_pessoas`
--

INSERT INTO `cad_pessoas` (`id`, `codigo`, `tipo_pessoa`, `documento`, `nome`, `nome_exibicao`, `ativo`, `observacoes`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910001, 'PF', '12345678909', 'Carlos Henrique Almeida', 'Carlos Almeida', 1, NULL, '2026-11-20 19:06:34.772622', NULL, NULL),
(910002, 910002, 'PF', '52998224725', 'Mariana Oliveira Santos', 'Mariana Santos', 1, NULL, '2026-11-20 19:06:34.772622', NULL, NULL),
(910003, 910003, 'PF', '11144477735', 'Rafael Costa Lima', 'Rafael Lima', 1, NULL, '2026-11-20 19:06:34.772622', NULL, NULL),
(910004, 910004, 'PJ', '11222333000181', 'Moto Peças Aurora Ltda', 'Moto Peças Aurora', 1, NULL, '2026-11-20 19:06:34.772622', NULL, NULL),
(910005, 910005, 'PJ', '11444777000161', 'Distribuidora Duas Rodas Ltda', 'Duas Rodas Distribuidora', 1, NULL, '2026-11-20 19:06:34.772622', NULL, NULL),
(910006, 910006, 'PJ', '19131243000197', 'Componentes Estrada Ltda', 'Componentes Estrada', 1, NULL, '2026-11-20 19:06:34.772622', NULL, NULL),
(910007, 910007, 'PJ', '12345678000195', 'Rápido Moto Express Logística Ltda', 'Rápido Moto Express', 1, 'Frotista de entregas urbanas com 18 motocicletas em manutenção preventiva mensal.', '2026-11-28 00:12:37.843562', NULL, NULL),
(910008, 910008, 'PJ', '23456789000160', 'Duas Rodas Locações e Mobilidade S.A.', 'Duas Rodas Locadora', 1, 'Locadora de motos para entregadores e turismo; revisões periódicas a cada 3.000 km.', '2026-11-28 00:12:37.853368', NULL, NULL),
(910009, 910009, 'PJ', '34567890000133', 'Veloz Distribuidora de Farmácias e Insumos Ltda', 'Veloz Farma Entregas', 1, 'Rede de farmácias com 6 motos próprias para delivery.', '2026-11-28 00:12:37.860841', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `cad_pessoas_anexos`
--

DROP TABLE IF EXISTS `cad_pessoas_anexos`;
CREATE TABLE `cad_pessoas_anexos` (
  `id` bigint UNSIGNED NOT NULL,
  `pessoa_id` bigint UNSIGNED NOT NULL,
  `nome` varchar(200) NOT NULL,
  `tipo` varchar(100) NOT NULL,
  `url` varchar(500) NOT NULL,
  `observacao` varchar(240) DEFAULT NULL,
  `tamanho_bytes` bigint UNSIGNED DEFAULT NULL,
  `mime_type` varchar(120) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `cad_pessoas_anexos`
--

INSERT INTO `cad_pessoas_anexos` (`id`, `pessoa_id`, `nome`, `tipo`, `url`, `observacao`, `tamanho_bytes`, `mime_type`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910001, 'documento-carlos.pdf', 'DOCUMENTO', 'seed/pessoas/910001/documento.pdf', NULL, NULL, NULL, '2026-11-20 19:06:34.776038', NULL, NULL),
(910002, 910002, 'documento-mariana.pdf', 'DOCUMENTO', 'seed/pessoas/910002/documento.pdf', NULL, NULL, NULL, '2026-11-20 19:06:34.776038', NULL, NULL),
(910003, 910004, 'contrato-fornecedor.pdf', 'CONTRATO', 'seed/pessoas/910004/contrato.pdf', NULL, NULL, NULL, '2026-11-20 19:06:34.776038', NULL, NULL),
(910004, 910007, 'cartao_cnpj_rapido_express.pdf', 'DOCUMENTO', '/uploads/pessoas/pj1-cartao-cnpj.pdf', 'Comprovante de inscrição CNPJ', 184320, 'application/pdf', '2026-11-28 00:12:37.848699', NULL, NULL),
(910005, 910007, 'contrato_frota_2026.pdf', 'CONTRATO', '/uploads/pessoas/pj1-contrato-frota.pdf', 'Acordo de manutenção preventiva', 512000, 'application/pdf', '2026-11-28 00:12:37.848699', NULL, NULL),
(910006, 910008, 'cartao_cnpj_duas_rodas.pdf', 'DOCUMENTO', '/uploads/pessoas/pj2-cartao-cnpj.pdf', 'Cartão CNPJ', 162400, 'application/pdf', '2026-11-28 00:12:37.856796', NULL, NULL),
(910007, 910008, 'lista_frota_locadora.xlsx', 'PLANILHA', '/uploads/pessoas/pj2-frota.xlsx', 'Relação inicial de placas da frota', 94208, 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet', '2026-11-28 00:12:37.856796', NULL, NULL),
(910008, 910009, 'cartao_cnpj_veloz_farma.pdf', 'DOCUMENTO', '/uploads/pessoas/pj3-cartao-cnpj.pdf', 'Cartão CNPJ', 149504, 'application/pdf', '2026-11-28 00:12:37.863766', NULL, NULL),
(910009, 910001, 'os-910003.pdf', 'PDF', '/uploads/pessoas/910001/001267c6-4695-4791-9c54-0af8778a84de.pdf', NULL, 54094, 'application/pdf', '2026-11-28 00:56:16.691016', '2026-11-28 00:59:15.356984', '2026-11-28 00:59:15.356984'),
(910010, 910001, 'os-910001.pdf', 'PDF', '/uploads/pessoas/910001/522d9415-1f0a-4acb-9c5d-6731977eef8b.pdf', NULL, 52050, 'application/pdf', '2026-11-28 00:59:30.277567', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `cad_pessoas_contatos`
--

DROP TABLE IF EXISTS `cad_pessoas_contatos`;
CREATE TABLE `cad_pessoas_contatos` (
  `id` bigint UNSIGNED NOT NULL,
  `pessoa_id` bigint UNSIGNED NOT NULL,
  `tipo` varchar(40) NOT NULL,
  `valor` varchar(180) NOT NULL,
  `principal` tinyint(1) NOT NULL DEFAULT '0',
  `observacao` varchar(240) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `cad_pessoas_contatos`
--

INSERT INTO `cad_pessoas_contatos` (`id`, `pessoa_id`, `tipo`, `valor`, `principal`, `observacao`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910001, 'CELULAR', '11987654321', 1, NULL, '2026-11-20 19:06:34.774869', NULL, NULL),
(910002, 910004, 'EMAIL', 'vendas@aurora.exemplo.invalid', 1, NULL, '2026-11-20 19:06:34.774869', NULL, NULL),
(910003, 910005, 'EMAIL', 'contato@duasrodas.exemplo.invalid', 1, NULL, '2026-11-20 19:06:34.774869', NULL, NULL),
(910004, 910007, 'EMAIL', 'frota@rapidomotoexpress.com.br', 1, 'E-mail principal de manutenção e OS', '2026-11-28 00:12:37.845425', NULL, NULL),
(910005, 910007, 'EMAIL', 'financeiro@rapidomotoexpress.com.br', 0, 'Envio de notas fiscais e boletos', '2026-11-28 00:12:37.845425', NULL, NULL),
(910006, 910007, 'TELEFONE', '(11) 3456-7890', 1, 'Central de operações', '2026-11-28 00:12:37.845425', NULL, NULL),
(910007, 910007, 'CELULAR', '(11) 98765-4321', 0, 'WhatsApp do gestor de frota (Ricardo)', '2026-11-28 00:12:37.845425', NULL, NULL),
(910008, 910008, 'EMAIL', 'manutencao@duasrodaslocacoes.com.br', 1, 'Abertura e aprovação de orçamentos', '2026-11-28 00:12:37.855029', NULL, NULL),
(910009, 910008, 'TELEFONE', '(11) 2987-6543', 1, 'Recepção matriz', '2026-11-28 00:12:37.855029', NULL, NULL),
(910010, 910008, 'CELULAR', '(11) 97654-3210', 0, 'Contato direto Fernanda (operações)', '2026-11-28 00:12:37.855029', NULL, NULL),
(910011, 910009, 'EMAIL', 'compras@velozfarma.com.br', 1, 'Setor de compras e manutenção', '2026-11-28 00:12:37.862077', NULL, NULL),
(910012, 910009, 'TELEFONE', '(11) 3112-4455', 1, 'Telefone comercial', '2026-11-28 00:12:37.862077', NULL, NULL),
(910013, 910009, 'WHATSAPP', '(11) 96543-2109', 0, 'WhatsApp para agendamento rápido', '2026-11-28 00:12:37.862077', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `cad_pessoas_documentos`
--

DROP TABLE IF EXISTS `cad_pessoas_documentos`;
CREATE TABLE `cad_pessoas_documentos` (
  `id` bigint UNSIGNED NOT NULL,
  `pessoa_id` bigint UNSIGNED NOT NULL,
  `tipo` varchar(50) NOT NULL,
  `numero` varchar(80) NOT NULL,
  `data_emissao` date DEFAULT NULL,
  `data_validade` date DEFAULT NULL,
  `orgao_expedidor` varchar(100) DEFAULT NULL,
  `arquivo_url` varchar(500) DEFAULT NULL,
  `observacoes` varchar(240) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `cad_pessoas_documentos`
--

INSERT INTO `cad_pessoas_documentos` (`id`, `pessoa_id`, `tipo`, `numero`, `data_emissao`, `data_validade`, `orgao_expedidor`, `arquivo_url`, `observacoes`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910001, 'CNH', 'CNH-TESTE-001', NULL, NULL, NULL, NULL, NULL, '2026-11-20 19:06:34.775680', NULL, NULL),
(910002, 910002, 'CNH', 'CNH-TESTE-002', NULL, NULL, NULL, NULL, NULL, '2026-11-20 19:06:34.775680', NULL, NULL),
(910003, 910004, 'INSCRICAO_ESTADUAL', 'IE-TESTE-003', NULL, NULL, NULL, NULL, NULL, '2026-11-20 19:06:34.775680', NULL, NULL),
(910004, 910007, 'CNPJ', '12.345.678/0001-95', '2019-03-15', NULL, 'Receita Federal', '/uploads/pessoas/pj1-cartao-cnpj.pdf', 'Cartão CNPJ atualizado', '2026-11-28 00:12:37.848156', NULL, NULL),
(910005, 910007, 'CONTRATO_SOCIAL', 'JUCESP-35231984210', '2023-06-10', NULL, 'JUCESP', '/uploads/pessoas/pj1-contrato-social.pdf', '3ª Alteração Contratual', '2026-11-28 00:12:37.848156', NULL, NULL),
(910006, 910008, 'CNPJ', '23.456.789/0001-60', '2020-08-01', NULL, 'Receita Federal', '/uploads/pessoas/pj2-cartao-cnpj.pdf', 'Situação cadastral ativa', '2026-11-28 00:12:37.856110', NULL, NULL),
(910007, 910008, 'ALVARA', 'ALV-SP-2026-8841', '2026-01-10', '2027-01-10', 'Prefeitura de São Paulo', '/uploads/pessoas/pj2-alvara.pdf', 'Alvará de funcionamento vigente', '2026-11-28 00:12:37.856110', NULL, NULL),
(910008, 910009, 'CNPJ', '34.567.890/0001-33', '2021-11-20', NULL, 'Receita Federal', '/uploads/pessoas/pj3-cartao-cnpj.pdf', 'Cartão CNPJ', '2026-11-28 00:12:37.863164', NULL, NULL),
(910009, 910009, 'INSCRICAO_ESTADUAL', '119.832.410.112', '2021-11-25', NULL, 'SEFAZ-SP', '/uploads/pessoas/pj3-ie.pdf', 'Cadastro estadual ativo', '2026-11-28 00:12:37.863164', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `cad_pessoas_enderecos`
--

DROP TABLE IF EXISTS `cad_pessoas_enderecos`;
CREATE TABLE `cad_pessoas_enderecos` (
  `id` bigint UNSIGNED NOT NULL,
  `pessoa_id` bigint UNSIGNED NOT NULL,
  `tipo` varchar(40) NOT NULL DEFAULT 'PRINCIPAL',
  `cep` varchar(12) DEFAULT NULL,
  `logradouro` varchar(200) NOT NULL,
  `numero` varchar(20) NOT NULL,
  `bairro` varchar(120) NOT NULL,
  `cidade` varchar(120) NOT NULL,
  `estado` varchar(60) NOT NULL,
  `pais` varchar(80) NOT NULL DEFAULT 'Brasil',
  `complemento` varchar(160) DEFAULT NULL,
  `principal` tinyint(1) NOT NULL DEFAULT '0',
  `observacao` varchar(240) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `cad_pessoas_enderecos`
--

INSERT INTO `cad_pessoas_enderecos` (`id`, `pessoa_id`, `tipo`, `cep`, `logradouro`, `numero`, `bairro`, `cidade`, `estado`, `pais`, `complemento`, `principal`, `observacao`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910001, 'PRINCIPAL', '09010000', 'Rua das Oficinas', '120', 'Centro', 'Santo André', 'SP', 'Brasil', NULL, 1, NULL, '2026-11-20 19:06:34.775225', NULL, NULL),
(910002, 910004, 'PRINCIPAL', '09710000', 'Avenida das Motos', '450', 'Vila Industrial', 'São Bernardo do Campo', 'SP', 'Brasil', NULL, 1, NULL, '2026-11-20 19:06:34.775225', NULL, NULL),
(910003, 910005, 'PRINCIPAL', '09510000', 'Rua dos Motores', '78', 'Centro', 'São Caetano do Sul', 'SP', 'Brasil', NULL, 1, NULL, '2026-11-20 19:06:34.775225', NULL, NULL),
(910004, 910007, 'COMERCIAL', '01310-100', 'Av. Paulista', '1578', 'Bela Vista', 'São Paulo', 'SP', 'Brasil', 'Conj. 402', 1, 'Sede administrativa', '2026-11-28 00:12:37.845802', NULL, NULL),
(910005, 910007, 'ENTREGA', '04012-090', 'Rua Domingos de Morais', '820', 'Vila Mariana', 'São Paulo', 'SP', 'Brasil', 'Galpão B', 0, 'Base operacional da frota', '2026-11-28 00:12:37.845802', NULL, NULL),
(910006, 910008, 'COMERCIAL', '05424-010', 'Av. Brigadeiro Faria Lima', '2391', 'Jardim Paulistano', 'São Paulo', 'SP', 'Brasil', 'Loja 03', 1, 'Loja principal de retirada', '2026-11-28 00:12:37.855556', NULL, NULL),
(910007, 910008, 'COBRANCA', '05424-010', 'Av. Brigadeiro Faria Lima', '2391', 'Jardim Paulistano', 'São Paulo', 'SP', 'Brasil', 'Sala 1102', 0, 'Departamento financeiro', '2026-11-28 00:12:37.855556', NULL, NULL),
(910008, 910009, 'COMERCIAL', '03310-000', 'Rua Serra de Bragança', '1145', 'Tatuapé', 'São Paulo', 'SP', 'Brasil', 'Térreo', 1, 'Matriz Zona Leste', '2026-11-28 00:12:37.862598', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `cad_pessoas_pf`
--

DROP TABLE IF EXISTS `cad_pessoas_pf`;
CREATE TABLE `cad_pessoas_pf` (
  `pessoa_id` bigint UNSIGNED NOT NULL,
  `rg` varchar(30) DEFAULT NULL,
  `data_nascimento` date DEFAULT NULL,
  `genero` varchar(30) DEFAULT NULL,
  `estado_civil` varchar(30) DEFAULT NULL,
  `profissao` varchar(120) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `cad_pessoas_pf`
--

INSERT INTO `cad_pessoas_pf` (`pessoa_id`, `rg`, `data_nascimento`, `genero`, `estado_civil`, `profissao`, `created_at`, `updated_at`) VALUES
(910001, '12345678-9', '1987-04-12', NULL, NULL, 'Mecânico', '2026-11-20 19:06:34.773958', NULL),
(910002, '23456789-0', '1992-09-03', NULL, NULL, 'Eletricista de motos', '2026-11-20 19:06:34.773958', NULL),
(910003, '34567890-1', '1990-01-24', NULL, NULL, 'Técnico de injeção eletrônica', '2026-11-20 19:06:34.773958', NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `cad_pessoas_pj`
--

DROP TABLE IF EXISTS `cad_pessoas_pj`;
CREATE TABLE `cad_pessoas_pj` (
  `pessoa_id` bigint UNSIGNED NOT NULL,
  `razao_social` varchar(200) NOT NULL,
  `nome_fantasia` varchar(200) DEFAULT NULL,
  `inscricao_estadual` varchar(50) DEFAULT NULL,
  `inscricao_municipal` varchar(50) DEFAULT NULL,
  `responsavel` varchar(160) DEFAULT NULL,
  `website` varchar(200) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `cad_pessoas_pj`
--

INSERT INTO `cad_pessoas_pj` (`pessoa_id`, `razao_social`, `nome_fantasia`, `inscricao_estadual`, `inscricao_municipal`, `responsavel`, `website`, `created_at`, `updated_at`) VALUES
(910004, 'Moto Peças Aurora Ltda', 'Moto Peças Aurora', NULL, NULL, NULL, NULL, '2026-11-20 19:06:34.774520', NULL),
(910005, 'Distribuidora Duas Rodas Ltda', 'Duas Rodas', NULL, NULL, NULL, NULL, '2026-11-20 19:06:34.774520', NULL),
(910006, 'Componentes Estrada Ltda', 'Estrada Componentes', NULL, NULL, NULL, NULL, '2026-11-20 19:06:34.774520', NULL),
(910007, 'Rápido Moto Express Logística Ltda', 'Rápido Moto Express', '110.042.490.114', '4.512.890-1', 'Ricardo Almeida Souza', 'https://rapidomotoexpress.com.br', '2026-11-28 00:12:37.845119', NULL),
(910008, 'Duas Rodas Locações e Mobilidade S.A.', 'Duas Rodas Locadora', '148.920.331.119', '6.789.120-4', 'Fernanda Costa Mendes', 'https://duasrodaslocacoes.com.br', '2026-11-28 00:12:37.854463', NULL),
(910009, 'Veloz Distribuidora de Farmácias e Insumos Ltda', 'Veloz Farma Entregas', '119.832.410.112', '3.901.445-8', 'Carlos Eduardo Pereira', 'https://velozfarma.com.br', '2026-11-28 00:12:37.861634', NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `cad_prestadores`
--

DROP TABLE IF EXISTS `cad_prestadores`;
CREATE TABLE `cad_prestadores` (
  `id` bigint UNSIGNED NOT NULL,
  `pessoa_id` bigint UNSIGNED NOT NULL,
  `codigo` varchar(40) NOT NULL,
  `tipo_vinculo` int NOT NULL DEFAULT '1',
  `status` int NOT NULL DEFAULT '1',
  `data_inicio` date DEFAULT NULL,
  `data_fim` date DEFAULT NULL,
  `valor_hora` decimal(18,2) DEFAULT NULL,
  `observacoes` varchar(500) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `cad_prestadores`
--

INSERT INTO `cad_prestadores` (`id`, `pessoa_id`, `codigo`, `tipo_vinculo`, `status`, `data_inicio`, `data_fim`, `valor_hora`, `observacoes`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910001, 'PRE-910001', 1, 1, NULL, NULL, 85.00, NULL, '2026-11-20 19:06:34.781246', '2026-11-20 23:07:37.792499', NULL),
(910002, 910002, 'PRE-910002', 1, 1, NULL, NULL, 95.00, NULL, '2026-11-20 19:06:34.781246', '2026-11-20 23:07:41.911889', NULL),
(910003, 910003, 'PRE-910003', 2, 1, NULL, NULL, 110.00, NULL, '2026-11-20 19:06:34.781246', '2026-11-20 23:07:44.162000', NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `cad_prestadores_atividades`
--

DROP TABLE IF EXISTS `cad_prestadores_atividades`;
CREATE TABLE `cad_prestadores_atividades` (
  `prestador_id` bigint UNSIGNED NOT NULL,
  `atividade_profissional_id` bigint UNSIGNED NOT NULL,
  `nivel` varchar(40) DEFAULT NULL,
  `principal` tinyint(1) NOT NULL DEFAULT '0',
  `ativo` tinyint(1) NOT NULL DEFAULT '1',
  `prestador_principal_id` bigint UNSIGNED GENERATED ALWAYS AS ((case when (`principal` = 1) then `prestador_id` else NULL end)) STORED,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `cad_prestadores_atividades`
--

INSERT INTO `cad_prestadores_atividades` (`prestador_id`, `atividade_profissional_id`, `nivel`, `principal`, `ativo`, `created_at`) VALUES
(910001, 910001, 'AVANCADO', 1, 1, '2026-11-20 19:06:34.782363'),
(910002, 910002, 'AVANCADO', 1, 1, '2026-11-20 19:06:34.782363'),
(910003, 910003, 'ESPECIALISTA', 1, 1, '2026-11-20 19:06:34.782363');

-- --------------------------------------------------------

--
-- Estrutura para tabela `cad_prestadores_certificacoes`
--

DROP TABLE IF EXISTS `cad_prestadores_certificacoes`;
CREATE TABLE `cad_prestadores_certificacoes` (
  `id` bigint UNSIGNED NOT NULL,
  `prestador_id` bigint UNSIGNED NOT NULL,
  `titulo` varchar(160) NOT NULL,
  `instituicao` varchar(160) DEFAULT NULL,
  `data_emissao` date DEFAULT NULL,
  `data_validade` date DEFAULT NULL,
  `codigo_certificacao` varchar(60) DEFAULT NULL,
  `arquivo_url` varchar(500) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `cad_prestadores_certificacoes`
--

INSERT INTO `cad_prestadores_certificacoes` (`id`, `prestador_id`, `titulo`, `instituicao`, `data_emissao`, `data_validade`, `codigo_certificacao`, `arquivo_url`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910001, 'Manutenção de motores', 'Centro Técnico Exemplo', NULL, NULL, NULL, NULL, '2026-11-20 19:06:34.783807', NULL, NULL),
(910002, 910002, 'Elétrica de motocicletas', 'Centro Técnico Exemplo', NULL, NULL, NULL, NULL, '2026-11-20 19:06:34.783807', NULL, NULL),
(910003, 910003, 'Diagnóstico de injeção', 'Centro Técnico Exemplo', NULL, NULL, NULL, NULL, '2026-11-20 19:06:34.783807', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `cad_prestadores_disponibilidades`
--

DROP TABLE IF EXISTS `cad_prestadores_disponibilidades`;
CREATE TABLE `cad_prestadores_disponibilidades` (
  `id` bigint UNSIGNED NOT NULL,
  `prestador_id` bigint UNSIGNED NOT NULL,
  `dia_semana` tinyint UNSIGNED NOT NULL,
  `hora_inicio` time NOT NULL,
  `hora_fim` time NOT NULL,
  `ativo` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ;

--
-- Despejando dados para a tabela `cad_prestadores_disponibilidades`
--

INSERT INTO `cad_prestadores_disponibilidades` (`id`, `prestador_id`, `dia_semana`, `hora_inicio`, `hora_fim`, `ativo`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910001, 1, '08:00:00', '17:00:00', 1, '2026-11-20 19:06:34.782829', NULL, NULL),
(910002, 910002, 2, '08:00:00', '17:00:00', 1, '2026-11-20 19:06:34.782829', NULL, NULL),
(910003, 910003, 3, '09:00:00', '18:00:00', 1, '2026-11-20 19:06:34.782829', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `cad_prestadores_experiencias`
--

DROP TABLE IF EXISTS `cad_prestadores_experiencias`;
CREATE TABLE `cad_prestadores_experiencias` (
  `id` bigint UNSIGNED NOT NULL,
  `prestador_id` bigint UNSIGNED NOT NULL,
  `empresa` varchar(160) NOT NULL,
  `cargo` varchar(120) DEFAULT NULL,
  `descricao` varchar(500) DEFAULT NULL,
  `data_inicio` date DEFAULT NULL,
  `data_fim` date DEFAULT NULL,
  `atual` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `cad_prestadores_experiencias`
--

INSERT INTO `cad_prestadores_experiencias` (`id`, `prestador_id`, `empresa`, `cargo`, `descricao`, `data_inicio`, `data_fim`, `atual`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910001, 'Oficina Moto Centro', 'Mecânico', NULL, '2018-01-01', NULL, 0, '2026-11-20 19:06:34.783298', NULL, NULL),
(910002, 910002, 'Elétrica Duas Rodas', 'Eletricista', NULL, '2019-02-01', NULL, 0, '2026-11-20 19:06:34.783298', NULL, NULL),
(910003, 910003, 'Injeção Moto Tech', 'Técnico', NULL, '2020-03-01', NULL, 0, '2026-11-20 19:06:34.783298', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `cad_veiculos`
--

DROP TABLE IF EXISTS `cad_veiculos`;
CREATE TABLE `cad_veiculos` (
  `id` bigint UNSIGNED NOT NULL,
  `cliente_id` bigint UNSIGNED NOT NULL,
  `marca_id` bigint UNSIGNED DEFAULT NULL,
  `modelo_id` bigint UNSIGNED DEFAULT NULL,
  `codigo` varchar(40) DEFAULT NULL,
  `placa` varchar(10) DEFAULT NULL,
  `renavam` varchar(20) DEFAULT NULL,
  `chassi` varchar(40) DEFAULT NULL,
  `ano_fabricacao` smallint DEFAULT NULL,
  `ano_modelo` smallint DEFAULT NULL,
  `cor` varchar(40) DEFAULT NULL,
  `combustivel` varchar(30) DEFAULT NULL,
  `quilometragem` int DEFAULT NULL,
  `observacoes` varchar(500) DEFAULT NULL,
  `ativo` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `cad_veiculos`
--

INSERT INTO `cad_veiculos` (`id`, `cliente_id`, `marca_id`, `modelo_id`, `codigo`, `placa`, `renavam`, `chassi`, `ano_fabricacao`, `ano_modelo`, `cor`, `combustivel`, `quilometragem`, `observacoes`, `ativo`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910001, 910001, 910001, 'MOTO-910001', 'ABC1D23', NULL, NULL, 2022, 2023, 'Preta', 'FLEX', 18500, NULL, 1, '2026-11-20 19:06:34.784922', NULL, NULL),
(910002, 910002, 910002, 910002, 'MOTO-910002', 'DEF2G34', NULL, NULL, 2021, 2022, 'Azul', 'GASOLINA', 24500, NULL, 1, '2026-11-20 19:06:34.784922', NULL, NULL),
(910003, 910003, 910003, 910003, 'MOTO-910003', 'GHI3J45', NULL, NULL, 2020, 2020, 'Vermelha', 'GASOLINA', 12900, NULL, 1, '2026-11-20 19:06:34.784922', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `cad_veiculos_marcas`
--

DROP TABLE IF EXISTS `cad_veiculos_marcas`;
CREATE TABLE `cad_veiculos_marcas` (
  `id` bigint UNSIGNED NOT NULL,
  `nome` varchar(100) NOT NULL,
  `ativo` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `cad_veiculos_marcas`
--

INSERT INTO `cad_veiculos_marcas` (`id`, `nome`, `ativo`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 'Honda', 1, '2026-11-20 19:06:34.784215', NULL, NULL),
(910002, 'Yamaha', 1, '2026-11-20 19:06:34.784215', NULL, NULL),
(910003, 'Suzuki', 1, '2026-11-20 19:06:34.784215', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `cad_veiculos_modelos`
--

DROP TABLE IF EXISTS `cad_veiculos_modelos`;
CREATE TABLE `cad_veiculos_modelos` (
  `id` bigint UNSIGNED NOT NULL,
  `marca_id` bigint UNSIGNED NOT NULL,
  `nome` varchar(120) NOT NULL,
  `cilindrada` int DEFAULT NULL,
  `ativo` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `cad_veiculos_modelos`
--

INSERT INTO `cad_veiculos_modelos` (`id`, `marca_id`, `nome`, `cilindrada`, `ativo`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910001, 'CG 160 Titan', 160, 1, '2026-11-20 19:06:34.784552', NULL, NULL),
(910002, 910002, 'Fazer FZ25', 250, 1, '2026-11-20 19:06:34.784552', NULL, NULL),
(910003, 910003, 'GSX-S750', 750, 1, '2026-11-20 19:06:34.784552', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `est_categorias`
--

DROP TABLE IF EXISTS `est_categorias`;
CREATE TABLE `est_categorias` (
  `id` bigint UNSIGNED NOT NULL,
  `nome` varchar(120) NOT NULL,
  `descricao` varchar(240) DEFAULT NULL,
  `categoria_pai_id` bigint UNSIGNED DEFAULT NULL,
  `ativo` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `est_categorias`
--

INSERT INTO `est_categorias` (`id`, `nome`, `descricao`, `categoria_pai_id`, `ativo`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 'Filtros', NULL, NULL, 1, '2026-11-20 19:06:34.785420', NULL, NULL),
(910002, 'Sistema de freios', NULL, NULL, 1, '2026-11-20 19:06:34.785420', NULL, NULL),
(910003, 'Transmissão', NULL, NULL, 1, '2026-11-20 19:06:34.785420', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `est_fabricantes`
--

DROP TABLE IF EXISTS `est_fabricantes`;
CREATE TABLE `est_fabricantes` (
  `id` bigint UNSIGNED NOT NULL,
  `nome` varchar(160) NOT NULL,
  `documento` varchar(30) DEFAULT NULL,
  `website` varchar(200) DEFAULT NULL,
  `ativo` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `est_fabricantes`
--

INSERT INTO `est_fabricantes` (`id`, `nome`, `documento`, `website`, `ativo`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 'Fabricante Exemplo de Filtros', NULL, NULL, 1, '2026-11-20 19:06:34.785986', NULL, NULL),
(910002, 'Fabricante Exemplo de Freios', NULL, NULL, 1, '2026-11-20 19:06:34.785986', NULL, NULL),
(910003, 'Fabricante Exemplo de Transmissão', NULL, NULL, 1, '2026-11-20 19:06:34.785986', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `est_localizacoes`
--

DROP TABLE IF EXISTS `est_localizacoes`;
CREATE TABLE `est_localizacoes` (
  `id` bigint UNSIGNED NOT NULL,
  `codigo` varchar(40) NOT NULL,
  `nome` varchar(120) NOT NULL,
  `descricao` varchar(240) DEFAULT NULL,
  `ativo` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `est_localizacoes`
--

INSERT INTO `est_localizacoes` (`id`, `codigo`, `nome`, `descricao`, `ativo`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 'A-01', 'Prateleira A1', NULL, 1, '2026-11-20 19:06:34.786618', NULL, NULL),
(910002, 'B-02', 'Prateleira B2', NULL, 1, '2026-11-20 19:06:34.786618', NULL, NULL),
(910003, 'C-03', 'Prateleira C3', NULL, 1, '2026-11-20 19:06:34.786618', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `est_movimentacoes`
--

DROP TABLE IF EXISTS `est_movimentacoes`;
CREATE TABLE `est_movimentacoes` (
  `id` bigint UNSIGNED NOT NULL,
  `peca_id` bigint UNSIGNED NOT NULL,
  `tipo` varchar(30) NOT NULL,
  `quantidade` decimal(18,3) NOT NULL,
  `custo_unitario` decimal(18,2) DEFAULT NULL,
  `origem_tipo` varchar(40) DEFAULT NULL,
  `origem_id` bigint UNSIGNED DEFAULT NULL,
  `observacao` varchar(300) DEFAULT NULL,
  `usuario_id` bigint UNSIGNED DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `est_movimentacoes`
--

INSERT INTO `est_movimentacoes` (`id`, `peca_id`, `tipo`, `quantidade`, `custo_unitario`, `origem_tipo`, `origem_id`, `observacao`, `usuario_id`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910001, 'ENTRADA', 30.000, 18.50, NULL, NULL, 'Estoque inicial de demonstração', 1, '2026-11-20 19:06:34.788362', NULL, NULL),
(910002, 910002, 'ENTRADA', 20.000, 48.00, NULL, NULL, 'Estoque inicial de demonstração', 1, '2026-11-20 19:06:34.788362', NULL, NULL),
(910003, 910003, 'ENTRADA', 12.000, 120.00, NULL, NULL, 'Estoque inicial de demonstração', 1, '2026-11-20 19:06:34.788362', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `est_pecas`
--

DROP TABLE IF EXISTS `est_pecas`;
CREATE TABLE `est_pecas` (
  `id` bigint UNSIGNED NOT NULL,
  `codigo` varchar(60) NOT NULL,
  `codigo_barras` varchar(80) DEFAULT NULL,
  `nome` varchar(180) NOT NULL,
  `descricao` varchar(500) DEFAULT NULL,
  `categoria_id` bigint UNSIGNED DEFAULT NULL,
  `fabricante_id` bigint UNSIGNED DEFAULT NULL,
  `localizacao_id` bigint UNSIGNED DEFAULT NULL,
  `unidade` varchar(20) NOT NULL DEFAULT 'UN',
  `quantidade_estoque` decimal(18,3) NOT NULL DEFAULT '0.000',
  `estoque_minimo` decimal(18,3) NOT NULL DEFAULT '0.000',
  `estoque_maximo` decimal(18,3) DEFAULT NULL,
  `custo_medio` decimal(18,2) NOT NULL DEFAULT '0.00',
  `preco_venda` decimal(18,2) NOT NULL DEFAULT '0.00',
  `ativo` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `est_pecas`
--

INSERT INTO `est_pecas` (`id`, `codigo`, `codigo_barras`, `nome`, `descricao`, `categoria_id`, `fabricante_id`, `localizacao_id`, `unidade`, `quantidade_estoque`, `estoque_minimo`, `estoque_maximo`, `custo_medio`, `preco_venda`, `ativo`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 'PEC-910001', NULL, 'Filtro de óleo para motocicleta', NULL, 910001, 910001, 910001, 'UN', 30.000, 5.000, NULL, 18.50, 32.90, 1, '2026-11-20 19:06:34.787062', NULL, NULL),
(910002, 'PEC-910002', NULL, 'Pastilha de freio dianteira', NULL, 910002, 910002, 910002, 'UN', 20.000, 4.000, NULL, 48.00, 85.00, 1, '2026-11-20 19:06:34.787062', NULL, NULL),
(910003, 'PEC-910003', NULL, 'Kit de transmissão', NULL, 910003, 910003, 910003, 'UN', 12.000, 3.000, NULL, 120.00, 210.00, 1, '2026-11-20 19:06:34.787062', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `est_pecas_anexos`
--

DROP TABLE IF EXISTS `est_pecas_anexos`;
CREATE TABLE `est_pecas_anexos` (
  `id` bigint UNSIGNED NOT NULL,
  `peca_id` bigint UNSIGNED NOT NULL,
  `nome` varchar(200) NOT NULL,
  `tipo` varchar(100) NOT NULL,
  `url` varchar(500) NOT NULL,
  `observacao` varchar(240) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `est_pecas_anexos`
--

INSERT INTO `est_pecas_anexos` (`id`, `peca_id`, `nome`, `tipo`, `url`, `observacao`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910001, 'filtro-oleo.jpg', 'IMAGEM', 'seed/pecas/910001/foto.jpg', NULL, '2026-11-20 19:06:34.788005', NULL, NULL),
(910002, 910002, 'pastilha-freio.jpg', 'IMAGEM', 'seed/pecas/910002/foto.jpg', NULL, '2026-11-20 19:06:34.788005', NULL, NULL),
(910003, 910003, 'kit-transmissao.jpg', 'IMAGEM', 'seed/pecas/910003/foto.jpg', NULL, '2026-11-20 19:06:34.788005', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `est_pecas_fornecedores`
--

DROP TABLE IF EXISTS `est_pecas_fornecedores`;
CREATE TABLE `est_pecas_fornecedores` (
  `id` bigint UNSIGNED NOT NULL,
  `peca_id` bigint UNSIGNED NOT NULL,
  `fornecedor_id` bigint UNSIGNED NOT NULL,
  `codigo_fornecedor` varchar(80) DEFAULT NULL,
  `custo_atual` decimal(18,2) DEFAULT NULL,
  `prazo_entrega_dias` int DEFAULT NULL,
  `principal` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `est_pecas_fornecedores`
--

INSERT INTO `est_pecas_fornecedores` (`id`, `peca_id`, `fornecedor_id`, `codigo_fornecedor`, `custo_atual`, `prazo_entrega_dias`, `principal`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910001, 910001, NULL, 18.50, NULL, 1, '2026-11-20 19:06:34.787628', NULL, NULL),
(910002, 910002, 910002, NULL, 48.00, NULL, 1, '2026-11-20 19:06:34.787628', NULL, NULL),
(910003, 910003, 910003, NULL, 120.00, NULL, 1, '2026-11-20 19:06:34.787628', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `est_pecas_historico`
--

DROP TABLE IF EXISTS `est_pecas_historico`;
CREATE TABLE `est_pecas_historico` (
  `id` bigint UNSIGNED NOT NULL,
  `peca_id` bigint UNSIGNED NOT NULL,
  `campo` varchar(80) NOT NULL,
  `valor_anterior` varchar(500) DEFAULT NULL,
  `valor_novo` varchar(500) DEFAULT NULL,
  `usuario_id` bigint UNSIGNED DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `est_pecas_historico`
--

INSERT INTO `est_pecas_historico` (`id`, `peca_id`, `campo`, `valor_anterior`, `valor_novo`, `usuario_id`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910001, 'preco_venda', '30.00', '32.90', NULL, '2026-11-20 19:06:34.788737', NULL, NULL),
(910002, 910002, 'preco_venda', '80.00', '85.00', NULL, '2026-11-20 19:06:34.788737', NULL, NULL),
(910003, 910003, 'preco_venda', '200.00', '210.00', NULL, '2026-11-20 19:06:34.788737', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `fin_anexos`
--

DROP TABLE IF EXISTS `fin_anexos`;
CREATE TABLE `fin_anexos` (
  `id` bigint UNSIGNED NOT NULL,
  `pagamento_id` bigint UNSIGNED DEFAULT NULL,
  `conta_pagar_id` bigint UNSIGNED DEFAULT NULL,
  `conta_receber_id` bigint UNSIGNED DEFAULT NULL,
  `nome` varchar(200) NOT NULL,
  `tipo` varchar(100) NOT NULL,
  `url` varchar(500) NOT NULL,
  `observacao` varchar(240) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ;

--
-- Despejando dados para a tabela `fin_anexos`
--

INSERT INTO `fin_anexos` (`id`, `pagamento_id`, `conta_pagar_id`, `conta_receber_id`, `nome`, `tipo`, `url`, `observacao`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, NULL, 910001, NULL, 'nota-filtros.pdf', 'DOCUMENTO', 'seed/financeiro/nota-filtros.pdf', NULL, '2026-11-20 19:06:34.796707', NULL, NULL),
(910002, NULL, NULL, 910001, 'comprovante-revisao.pdf', 'COMPROVANTE', 'seed/financeiro/comprovante-revisao.pdf', NULL, '2026-11-20 19:06:34.796707', NULL, NULL),
(910003, 910002, NULL, NULL, 'comprovante-pagamento.pdf', 'COMPROVANTE', 'seed/financeiro/comprovante-pagamento.pdf', NULL, '2026-11-20 19:06:34.796707', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `fin_contas_pagar`
--

DROP TABLE IF EXISTS `fin_contas_pagar`;
CREATE TABLE `fin_contas_pagar` (
  `id` bigint UNSIGNED NOT NULL,
  `fornecedor_id` bigint UNSIGNED DEFAULT NULL,
  `descricao` varchar(240) NOT NULL,
  `documento` varchar(80) DEFAULT NULL,
  `valor_original` decimal(18,2) NOT NULL,
  `valor_pago` decimal(18,2) NOT NULL DEFAULT '0.00',
  `data_emissao` date DEFAULT NULL,
  `data_vencimento` date NOT NULL,
  `status` varchar(30) NOT NULL DEFAULT 'ABERTA',
  `observacoes` varchar(500) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `fin_contas_pagar`
--

INSERT INTO `fin_contas_pagar` (`id`, `fornecedor_id`, `descricao`, `documento`, `valor_original`, `valor_pago`, `data_emissao`, `data_vencimento`, `status`, `observacoes`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910001, 'Compra de filtros de óleo', NULL, 555.00, 0.00, '2026-11-01', '2026-12-01', 'ABERTA', NULL, '2026-11-20 19:06:34.793246', NULL, NULL),
(910002, 910002, 'Compra de pastilhas de freio', NULL, 960.00, 0.00, '2026-11-02', '2026-12-02', 'ABERTA', NULL, '2026-11-20 19:06:34.793246', NULL, NULL),
(910003, 910003, 'Compra de kits de transmissão', NULL, 1440.00, 0.00, '2026-11-03', '2026-12-03', 'ABERTA', NULL, '2026-11-20 19:06:34.793246', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `fin_contas_receber`
--

DROP TABLE IF EXISTS `fin_contas_receber`;
CREATE TABLE `fin_contas_receber` (
  `id` bigint UNSIGNED NOT NULL,
  `cliente_id` bigint UNSIGNED DEFAULT NULL,
  `ordem_servico_id` bigint UNSIGNED DEFAULT NULL,
  `descricao` varchar(240) NOT NULL,
  `valor_original` decimal(18,2) NOT NULL,
  `valor_recebido` decimal(18,2) NOT NULL DEFAULT '0.00',
  `data_emissao` date DEFAULT NULL,
  `data_vencimento` date NOT NULL,
  `status` varchar(30) NOT NULL DEFAULT 'ABERTA',
  `observacoes` varchar(500) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `fin_contas_receber`
--

INSERT INTO `fin_contas_receber` (`id`, `cliente_id`, `ordem_servico_id`, `descricao`, `valor_original`, `valor_recebido`, `data_emissao`, `data_vencimento`, `status`, `observacoes`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910001, 910001, 'Revisão preventiva OS 910001', 152.90, 152.90, NULL, '2026-11-05', 'PAGA', NULL, '2026-11-20 19:06:34.793862', NULL, NULL),
(910002, 910002, 910002, 'Freios OS 910002', 180.00, 0.00, NULL, '2026-11-20', 'ABERTA', NULL, '2026-11-20 19:06:34.793862', NULL, NULL),
(910003, 910003, 910003, 'Diagnóstico OS 910003', 110.00, 0.00, NULL, '2026-11-25', 'ABERTA', NULL, '2026-11-20 19:06:34.793862', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `fin_historico`
--

DROP TABLE IF EXISTS `fin_historico`;
CREATE TABLE `fin_historico` (
  `id` bigint UNSIGNED NOT NULL,
  `usuario_id` bigint UNSIGNED DEFAULT NULL,
  `entidade` varchar(80) NOT NULL,
  `entidade_id` bigint UNSIGNED NOT NULL,
  `acao` varchar(40) NOT NULL,
  `dados_anteriores` json DEFAULT NULL,
  `dados_novos` json DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `fin_historico`
--

INSERT INTO `fin_historico` (`id`, `usuario_id`, `entidade`, `entidade_id`, `acao`, `dados_anteriores`, `dados_novos`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 1, 'fin_contas_receber', 910001, 'CRIACAO', NULL, '{\"status\": \"PAGA\"}', '2026-11-20 19:06:34.796135', NULL, NULL),
(910002, 1, 'fin_contas_pagar', 910001, 'CRIACAO', NULL, '{\"status\": \"ABERTA\"}', '2026-11-20 19:06:34.796135', NULL, NULL),
(910003, 1, 'fin_pagamentos', 910001, 'CRIACAO', NULL, '{\"tipo\": \"RECEBIMENTO\"}', '2026-11-20 19:06:34.796135', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `fin_lancamentos`
--

DROP TABLE IF EXISTS `fin_lancamentos`;
CREATE TABLE `fin_lancamentos` (
  `id` bigint UNSIGNED NOT NULL,
  `origem_id` bigint UNSIGNED DEFAULT NULL,
  `origem_tipo` varchar(40) DEFAULT NULL,
  `tipo` varchar(20) NOT NULL,
  `categoria` varchar(100) DEFAULT NULL,
  `descricao` varchar(240) NOT NULL,
  `valor` decimal(18,2) NOT NULL,
  `data_competencia` date NOT NULL,
  `data_lancamento` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `observacoes` varchar(500) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `fin_lancamentos`
--

INSERT INTO `fin_lancamentos` (`id`, `origem_id`, `origem_tipo`, `tipo`, `categoria`, `descricao`, `valor`, `data_competencia`, `data_lancamento`, `observacoes`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910001, 'OS', 'ENTRADA', 'SERVICOS', 'Recebimento revisão preventiva', 152.90, '2026-11-05', '2026-11-20 19:06:34.795374', NULL, '2026-11-26 23:40:45.770000', NULL, NULL),
(910002, 910001, 'CONTA_PAGAR', 'SAIDA', 'ESTOQUE', 'Pagamento parcial de filtros', 100.00, '2026-11-06', '2026-11-20 19:06:34.795374', NULL, '2026-11-26 23:40:45.770000', NULL, NULL),
(910003, 910002, 'CONTA_PAGAR', 'SAIDA', 'ESTOQUE', 'Pagamento parcial de pastilhas', 150.00, '2026-11-07', '2026-11-20 19:06:34.795374', NULL, '2026-11-26 23:40:45.770000', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `fin_metodos_pagamento`
--

DROP TABLE IF EXISTS `fin_metodos_pagamento`;
CREATE TABLE `fin_metodos_pagamento` (
  `id` bigint UNSIGNED NOT NULL,
  `nome` varchar(100) NOT NULL,
  `tipo` varchar(40) NOT NULL,
  `ativo` tinyint(1) NOT NULL DEFAULT '1',
  `taxa_percentual` decimal(8,4) NOT NULL DEFAULT '0.0000',
  `taxa_fixa` decimal(18,2) NOT NULL DEFAULT '0.00',
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `fin_metodos_pagamento`
--

INSERT INTO `fin_metodos_pagamento` (`id`, `nome`, `tipo`, `ativo`, `taxa_percentual`, `taxa_fixa`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 'PIX', 'PIX', 1, 0.0000, 0.00, '2026-11-20 19:06:34.792904', NULL, NULL),
(910002, 'Cartão de crédito', 'CREDITO', 1, 2.9900, 0.00, '2026-11-20 19:06:34.792904', NULL, NULL),
(910003, 'Dinheiro', 'DINHEIRO', 1, 0.0000, 0.00, '2026-11-20 19:06:34.792904', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `fin_pagamentos`
--

DROP TABLE IF EXISTS `fin_pagamentos`;
CREATE TABLE `fin_pagamentos` (
  `id` bigint UNSIGNED NOT NULL,
  `conta_pagar_id` bigint UNSIGNED DEFAULT NULL,
  `conta_receber_id` bigint UNSIGNED DEFAULT NULL,
  `metodo_pagamento_id` bigint UNSIGNED DEFAULT NULL,
  `valor` decimal(18,2) NOT NULL,
  `data_pagamento` datetime(6) NOT NULL,
  `tipo` varchar(20) NOT NULL,
  `status` varchar(30) NOT NULL DEFAULT 'CONFIRMADO',
  `referencia_externa` varchar(120) DEFAULT NULL,
  `observacao` varchar(300) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ;

--
-- Despejando dados para a tabela `fin_pagamentos`
--

INSERT INTO `fin_pagamentos` (`id`, `conta_pagar_id`, `conta_receber_id`, `metodo_pagamento_id`, `valor`, `data_pagamento`, `tipo`, `status`, `referencia_externa`, `observacao`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, NULL, 910001, 910001, 152.90, '2026-11-05 16:00:00.000000', 'RECEBIMENTO', 'CONFIRMADO', NULL, NULL, '2026-11-20 19:06:34.794615', NULL, NULL),
(910002, 910001, NULL, 910003, 100.00, '2026-11-06 16:00:00.000000', 'PAGAMENTO', 'CONFIRMADO', NULL, NULL, '2026-11-20 19:06:34.794615', NULL, NULL),
(910003, 910002, NULL, 910001, 150.00, '2026-11-07 16:00:00.000000', 'PAGAMENTO', 'CONFIRMADO', NULL, NULL, '2026-11-20 19:06:34.794615', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `os_anexos`
--

DROP TABLE IF EXISTS `os_anexos`;
CREATE TABLE `os_anexos` (
  `id` bigint UNSIGNED NOT NULL,
  `ordem_servico_id` bigint UNSIGNED NOT NULL,
  `nome` varchar(200) NOT NULL,
  `tipo` int NOT NULL DEFAULT '1',
  `url` varchar(500) NOT NULL,
  `observacao` varchar(240) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `os_anexos`
--

INSERT INTO `os_anexos` (`id`, `ordem_servico_id`, `nome`, `tipo`, `url`, `observacao`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910001, 'revisao.jpg', 1, 'seed/os/910001/revisao.jpg', NULL, '2026-11-20 19:06:34.790185', NULL, NULL),
(910002, 910002, 'freio.jpg', 1, 'seed/os/910002/freio.jpg', NULL, '2026-11-20 19:06:34.790185', NULL, NULL),
(910003, 910003, 'diagnostico.pdf', 2, 'seed/os/910003/diagnostico.pdf', NULL, '2026-11-20 19:06:34.790185', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `os_avaliacoes`
--

DROP TABLE IF EXISTS `os_avaliacoes`;
CREATE TABLE `os_avaliacoes` (
  `id` bigint UNSIGNED NOT NULL,
  `ordem_servico_id` bigint UNSIGNED NOT NULL,
  `cliente_id` bigint UNSIGNED NOT NULL,
  `nota` tinyint UNSIGNED NOT NULL,
  `comentario` varchar(1000) DEFAULT NULL,
  `data_avaliacao` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ;

--
-- Despejando dados para a tabela `os_avaliacoes`
--

INSERT INTO `os_avaliacoes` (`id`, `ordem_servico_id`, `cliente_id`, `nota`, `comentario`, `data_avaliacao`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910001, 910001, 5, 'Atendimento excelente', '2026-11-20 19:06:34.791706', '2026-11-26 23:40:45.541669', NULL, NULL),
(910002, 910002, 910002, 4, 'Equipe atenciosa', '2026-11-20 19:06:34.791706', '2026-11-26 23:40:45.541669', NULL, NULL),
(910003, 910003, 910003, 5, 'Bom esclarecimento inicial', '2026-11-20 19:06:34.791706', '2026-11-26 23:40:45.541669', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `os_checklists`
--

DROP TABLE IF EXISTS `os_checklists`;
CREATE TABLE `os_checklists` (
  `id` bigint UNSIGNED NOT NULL,
  `ordem_servico_id` bigint UNSIGNED NOT NULL,
  `responsavel_prestador_id` bigint UNSIGNED DEFAULT NULL,
  `item` varchar(200) NOT NULL,
  `categoria` varchar(80) DEFAULT NULL,
  `status` varchar(30) NOT NULL DEFAULT 'PENDENTE',
  `observacao` varchar(300) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `os_checklists`
--

INSERT INTO `os_checklists` (`id`, `ordem_servico_id`, `responsavel_prestador_id`, `item`, `categoria`, `status`, `observacao`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910001, 910002, 'Nível do óleo', 'MOTOR', 'OK', NULL, '2026-11-20 19:06:34.790824', NULL, NULL),
(910002, 910002, 910001, 'Espessura da pastilha', 'FREIOS', 'ATENCAO', NULL, '2026-11-20 19:06:34.790824', NULL, NULL),
(910003, 910003, 910003, 'Teste de bateria', 'ELETRICA', 'PENDENTE', NULL, '2026-11-20 19:06:34.790824', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `os_itens`
--

DROP TABLE IF EXISTS `os_itens`;
CREATE TABLE `os_itens` (
  `id` bigint UNSIGNED NOT NULL,
  `ordem_servico_id` bigint UNSIGNED NOT NULL,
  `peca_id` bigint UNSIGNED DEFAULT NULL,
  `atividade_profissional_id` bigint UNSIGNED DEFAULT NULL,
  `prestador_id` bigint UNSIGNED DEFAULT NULL,
  `status` int NOT NULL DEFAULT '1',
  `tipo` int NOT NULL DEFAULT '1',
  `descricao` varchar(500) NOT NULL,
  `quantidade` decimal(18,3) NOT NULL DEFAULT '1.000',
  `valor_unitario` decimal(18,2) NOT NULL DEFAULT '0.00',
  `desconto` decimal(18,2) NOT NULL DEFAULT '0.00',
  `total` decimal(18,2) NOT NULL DEFAULT '0.00',
  `observacoes` varchar(500) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `os_itens`
--

INSERT INTO `os_itens` (`id`, `ordem_servico_id`, `peca_id`, `atividade_profissional_id`, `prestador_id`, `status`, `tipo`, `descricao`, `quantidade`, `valor_unitario`, `desconto`, `total`, `observacoes`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910001, 910001, 910002, 910002, 4, 1, 'Revisão preventiva e troca de óleo', 1.000, 120.00, 0.00, 120.00, NULL, '2026-11-20 19:06:34.789675', '2026-11-21 00:50:53.024013', NULL),
(910002, 910002, 910002, 910001, 910001, 2, 1, 'Diagnóstico e revisão de freios', 1.000, 95.00, 0.00, 95.00, NULL, '2026-11-20 19:06:34.789675', '2026-11-21 00:50:55.925744', NULL),
(910003, 910003, 910003, 910003, 910003, 6, 1, 'Diagnóstico avançado do sistema elétrico', 1.000, 110.00, 0.00, 110.00, NULL, '2026-11-20 19:06:34.789675', '2026-11-21 00:51:00.205433', NULL),
(910004, 910003, 910001, NULL, NULL, 6, 1, 'PEC-910001 - null', 1.000, 25.00, 0.00, 0.00, NULL, '2026-11-28 00:02:05.643553', NULL, NULL),
(910005, 910003, NULL, NULL, NULL, 6, 1, 'Troca farol', 1.000, 50.00, 0.00, 0.00, NULL, '2026-11-28 00:02:39.025994', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `os_observacoes`
--

DROP TABLE IF EXISTS `os_observacoes`;
CREATE TABLE `os_observacoes` (
  `id` bigint UNSIGNED NOT NULL,
  `ordem_servico_id` bigint UNSIGNED NOT NULL,
  `usuario_id` bigint UNSIGNED DEFAULT NULL,
  `texto` varchar(1000) NOT NULL,
  `tipo` int NOT NULL DEFAULT '1',
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `os_observacoes`
--

INSERT INTO `os_observacoes` (`id`, `ordem_servico_id`, `usuario_id`, `texto`, `tipo`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910001, 1, 'Cliente autorizou revisão completa', 1, '2026-11-20 19:06:34.791292', NULL, NULL),
(910002, 910002, 1, 'Aguardando aprovação de troca de pastilha', 1, '2026-11-20 19:06:34.791292', NULL, NULL),
(910003, 910003, 1, 'Cliente apresentará veículo posteriormente', 1, '2026-11-20 19:06:34.791292', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `os_ordens`
--

DROP TABLE IF EXISTS `os_ordens`;
CREATE TABLE `os_ordens` (
  `id` bigint UNSIGNED NOT NULL,
  `numero` bigint UNSIGNED NOT NULL,
  `cliente_id` bigint UNSIGNED NOT NULL,
  `veiculo_id` bigint UNSIGNED DEFAULT NULL,
  `descricao_problema` varchar(1000) NOT NULL,
  `diagnostico` text,
  `status` int NOT NULL DEFAULT '1',
  `prioridade` int NOT NULL DEFAULT '1',
  `data_abertura` datetime(6) NOT NULL,
  `previsao_entrega` datetime(6) DEFAULT NULL,
  `data_conclusao` datetime(6) DEFAULT NULL,
  `valor_pecas` decimal(18,2) NOT NULL DEFAULT '0.00',
  `valor_servicos` decimal(18,2) NOT NULL DEFAULT '0.00',
  `desconto` decimal(18,2) NOT NULL DEFAULT '0.00',
  `valor_total` decimal(18,2) NOT NULL DEFAULT '0.00',
  `observacoes` varchar(1000) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `os_ordens`
--

INSERT INTO `os_ordens` (`id`, `numero`, `cliente_id`, `veiculo_id`, `descricao_problema`, `diagnostico`, `status`, `prioridade`, `data_abertura`, `previsao_entrega`, `data_conclusao`, `valor_pecas`, `valor_servicos`, `desconto`, `valor_total`, `observacoes`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910001, 910001, 910001, 'Troca de óleo e revisão preventiva', 'Revisão periódica indicada', 4, 1, '2026-11-05 08:30:00.000000', NULL, NULL, 32.90, 120.00, 0.00, 152.90, NULL, '2026-11-20 19:06:34.789148', '2026-11-21 00:26:45.746182', NULL),
(910002, 910002, 910002, 910002, 'Ruído no freio dianteiro', 'Pastilhas desgastadas', 2, 1, '2026-11-06 09:00:00.000000', NULL, NULL, 85.00, 95.00, 0.00, 180.00, NULL, '2026-11-20 19:06:34.789148', '2026-11-21 00:26:49.606091', NULL),
(910003, 910003, 910003, 910003, 'Diagnóstico elétrico sem veículo apresentado', 'teste', 1, 1, '2026-11-07 10:00:00.000000', NULL, NULL, 0.00, 110.00, 0.00, 110.00, NULL, '2026-11-20 19:06:34.789148', '2026-11-21 00:40:11.925632', NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `os_ordens_historico`
--

DROP TABLE IF EXISTS `os_ordens_historico`;
CREATE TABLE `os_ordens_historico` (
  `id` bigint UNSIGNED NOT NULL,
  `ordem_servico_id` bigint UNSIGNED NOT NULL,
  `usuario_id` bigint UNSIGNED DEFAULT NULL,
  `data_alteracao` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `campo` varchar(120) DEFAULT NULL,
  `valor_antigo` varchar(500) DEFAULT NULL,
  `valor_novo` varchar(500) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `os_ordens_historico`
--

INSERT INTO `os_ordens_historico` (`id`, `ordem_servico_id`, `usuario_id`, `data_alteracao`, `campo`, `valor_antigo`, `valor_novo`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910001, 1, '2026-11-20 19:06:34.792149', 'status', 'ABERTA', 'CONCLUIDA', '2026-11-26 23:40:45.590687', NULL, NULL),
(910002, 910002, 1, '2026-11-20 19:06:34.792149', 'status', 'ABERTA', 'EM_EXECUCAO', '2026-11-26 23:40:45.590687', NULL, NULL),
(910003, 910003, 1, '2026-11-20 19:06:34.792149', 'status', NULL, 'ABERTA', '2026-11-26 23:40:45.590687', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `os_pagamentos`
--

DROP TABLE IF EXISTS `os_pagamentos`;
CREATE TABLE `os_pagamentos` (
  `id` bigint UNSIGNED NOT NULL,
  `ordem_servico_id` bigint UNSIGNED NOT NULL,
  `valor` decimal(18,2) NOT NULL,
  `status` int NOT NULL DEFAULT '1',
  `data_pagamento` datetime(6) DEFAULT NULL,
  `metodo` varchar(120) DEFAULT NULL,
  `observacao` varchar(240) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `os_pagamentos`
--

INSERT INTO `os_pagamentos` (`id`, `ordem_servico_id`, `valor`, `status`, `data_pagamento`, `metodo`, `observacao`, `created_at`, `updated_at`, `deleted_at`) VALUES
(910001, 910001, 152.90, 2, '2026-11-05 16:00:00.000000', 'PIX', NULL, '2026-11-20 19:06:34.792549', '2026-11-26 22:22:12.608558', NULL),
(910002, 910002, 180.00, 1, NULL, 'CARTAO', NULL, '2026-11-20 19:06:34.792549', '2026-11-26 22:22:17.817862', NULL),
(910003, 910003, 110.00, 1, NULL, 'DINHEIRO', NULL, '2026-11-20 19:06:34.792549', '2026-11-26 22:22:20.589558', NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `seg_audit_log`
--

DROP TABLE IF EXISTS `seg_audit_log`;
CREATE TABLE `seg_audit_log` (
  `id` bigint UNSIGNED NOT NULL,
  `usuario_id` bigint UNSIGNED DEFAULT NULL,
  `login` varchar(80) DEFAULT NULL,
  `acao` varchar(30) NOT NULL,
  `modulo` varchar(80) DEFAULT NULL,
  `tabela` varchar(80) DEFAULT NULL,
  `registro_id` varchar(40) DEFAULT NULL,
  `descricao` varchar(500) DEFAULT NULL,
  `dados_antes` json DEFAULT NULL,
  `dados_depois` json DEFAULT NULL,
  `ip` varchar(45) DEFAULT NULL,
  `user_agent` varchar(500) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `seg_audit_log`
--

INSERT INTO `seg_audit_log` (`id`, `usuario_id`, `login`, `acao`, `modulo`, `tabela`, `registro_id`, `descricao`, `dados_antes`, `dados_depois`, `ip`, `user_agent`, `created_at`, `updated_at`, `deleted_at`) VALUES
(1, 1, 'clever.admin', 'LOGIN', 'Segurança', NULL, NULL, 'Login realizado com sucesso', NULL, NULL, '192.168.1.100', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)', '2026-04-20 08:00:00.000000', NULL, NULL),
(2, 1, 'clever.admin', 'CREATE', 'Segurança', 'seg_usuarios', '2', 'Usuário carlos.gerente criado', NULL, '{\"Login\": \"carlos.gerente\", \"Perfil\": \"Gerente\"}', '192.168.1.100', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)', '2026-04-20 08:05:00.000000', NULL, NULL),
(3, 1, 'clever.admin', 'CREATE', 'Segurança', 'seg_usuarios', '3', 'Usuário ana.recep criado', NULL, '{\"Login\": \"ana.recep\", \"Perfil\": \"Recepcionista\"}', '192.168.1.100', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)', '2026-04-20 08:06:00.000000', NULL, NULL),
(4, 1, 'clever.admin', 'CREATE', 'Segurança', 'seg_usuarios', '4', 'Usuário roberto.fin criado', NULL, '{\"Login\": \"roberto.fin\", \"Perfil\": \"Financeiro\"}', '192.168.1.100', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)', '2026-04-20 08:07:00.000000', NULL, NULL),
(5, 1, 'clever.admin', 'CREATE', 'Segurança', 'seg_usuarios', '5', 'Usuário joao.mec criado', NULL, '{\"Login\": \"joao.mec\", \"Perfil\": \"Mecanico\"}', '192.168.1.100', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)', '2026-04-20 08:08:00.000000', NULL, NULL),
(6, 1, 'clever.admin', 'CREATE', 'Segurança', 'seg_usuarios', '6', 'Usuário consulta.view criado', NULL, '{\"Login\": \"consulta.view\", \"Perfil\": \"Consulta\"}', '192.168.1.100', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)', '2026-04-20 08:09:00.000000', NULL, NULL),
(7, 2, 'carlos.gerente', 'LOGIN', 'Segurança', NULL, NULL, 'Login realizado com sucesso', NULL, NULL, '192.168.1.101', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)', '2026-04-20 09:00:00.000000', NULL, NULL),
(8, 2, 'carlos.gerente', 'VIEW', 'Clientes', 'cad_clientes', NULL, 'Listagem de clientes consultada', NULL, NULL, '192.168.1.101', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)', '2026-04-20 09:05:00.000000', NULL, NULL),
(9, NULL, NULL, 'LOGIN_FAIL', 'Segurança', NULL, NULL, 'Tentativa de login falha para o usuário \"inexistente\"', NULL, NULL, '10.0.0.55', 'Mozilla/5.0 (Linux; Android 11)', '2026-04-20 09:10:00.000000', NULL, NULL),
(10, 3, 'ana.recep', 'LOGIN', 'Segurança', NULL, NULL, 'Login realizado com sucesso', NULL, NULL, '192.168.1.102', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)', '2026-04-20 10:00:00.000000', NULL, NULL),
(11, 3, 'ana.recep', 'CREATE', 'Clientes', 'cad_clientes', '43', 'Novo cliente cadastrado: Fábio Henrique', NULL, '{\"Nome\": \"Fábio Henrique\", \"Documento\": \"11122233344\"}', '192.168.1.102', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)', '2026-04-20 10:15:00.000000', NULL, NULL),
(12, 4, 'roberto.fin', 'LOGIN', 'Segurança', NULL, NULL, 'Login realizado com sucesso', NULL, NULL, '192.168.1.103', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)', '2026-04-20 11:00:00.000000', NULL, NULL),
(13, 4, 'roberto.fin', 'EXPORT', 'Financeiro', 'fin_lancamentos', NULL, 'Exportação de lançamentos financeiros — abr/2026', NULL, NULL, '192.168.1.103', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)', '2026-04-20 11:30:00.000000', NULL, NULL),
(14, 5, 'joao.mec', 'LOGIN', 'Segurança', NULL, NULL, 'Login realizado com sucesso', NULL, NULL, '192.168.1.104', 'Mozilla/5.0 (Android 12; Mobile)', '2026-04-20 08:30:00.000000', NULL, NULL),
(15, 5, 'joao.mec', 'UPDATE', 'Ordens de Serviço', 'os_ordens', '101', 'OS #101 atualizada: status alterado para Em Execução', '{\"Status\": \"Aguardando\"}', '{\"Status\": \"Em Execução\"}', '192.168.1.104', 'Mozilla/5.0 (Android 12; Mobile)', '2026-04-20 08:45:00.000000', NULL, NULL),
(16, 1, 'clever.admin', 'LOGOUT', 'Segurança', NULL, NULL, 'Sessão encerrada', NULL, NULL, '192.168.1.100', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)', '2026-04-20 18:00:00.000000', NULL, NULL),
(17, NULL, 'admin@oficinamotos.com', 'LOGIN_FAIL', 'Segurança', NULL, NULL, 'Tentativa de login com credencial inexistente: \'admin@oficinamotos.com\'', NULL, NULL, '::1', 'curl/8.13.0', '2026-11-19 22:57:38.676333', NULL, NULL),
(18, NULL, 'admin@oficina.com', 'LOGIN_FAIL', 'Segurança', NULL, NULL, 'Tentativa de login com credencial inexistente: \'admin@oficina.com\'', NULL, NULL, '::1', 'bruno-runtime/4.3.0', '2026-11-19 23:51:21.582307', NULL, NULL),
(19, NULL, 'admin@oficina.com', 'LOGIN_FAIL', 'Segurança', NULL, NULL, 'Tentativa de login com credencial inexistente: \'admin@oficina.com\'', NULL, NULL, '::1', 'bruno-runtime/4.3.0', '2026-11-19 23:51:30.399320', NULL, NULL),
(20, NULL, 'clever@oficina.com', 'LOGIN_FAIL', 'Segurança', NULL, NULL, 'Tentativa de login com credencial inexistente: \'clever@oficina.com\'', NULL, NULL, '::1', 'bruno-runtime/4.3.0', '2026-11-19 23:51:46.048774', NULL, NULL),
(21, 1, 'clever.admin', 'LOGIN', 'Segurança', NULL, NULL, 'Login realizado com sucesso', NULL, NULL, '::1', 'bruno-runtime/4.3.0', '2026-11-20 00:16:55.784764', NULL, NULL),
(22, 1, 'clever.admin', 'LOGIN', 'Segurança', NULL, NULL, 'Login realizado com sucesso', NULL, NULL, '::1', 'bruno-runtime/4.3.0', '2026-11-20 00:24:22.203745', NULL, NULL),
(23, 1, 'clever.admin', 'LOGIN', 'Segurança', NULL, NULL, 'Login realizado com sucesso', NULL, NULL, '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-11-27 03:21:13.859195', NULL, NULL),
(24, 1, 'clever.admin', 'LOGIN', 'Segurança', NULL, NULL, 'Login realizado com sucesso', NULL, NULL, '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-11-27 03:28:55.119664', NULL, NULL),
(25, 1, 'clever.admin', 'LOGIN', 'Segurança', NULL, NULL, 'Login realizado com sucesso', NULL, NULL, '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-11-27 03:51:32.154893', NULL, NULL),
(26, 1, 'clever.admin', 'LOGIN', 'Segurança', NULL, NULL, 'Login realizado com sucesso', NULL, NULL, '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-11-27 04:01:10.570705', NULL, NULL),
(27, 1, 'clever.admin', 'LOGIN', 'Segurança', NULL, NULL, 'Login realizado com sucesso', NULL, NULL, '::1', 'bruno-runtime/4.3.0', '2026-11-27 14:08:26.833428', NULL, NULL),
(28, 1, 'clever.admin', 'LOGIN', 'Segurança', NULL, NULL, 'Login realizado com sucesso', NULL, NULL, '::1', 'bruno-runtime/4.3.0', '2026-11-27 19:11:05.675245', NULL, NULL),
(29, 1, 'clever.admin', 'LOGIN', 'Segurança', NULL, NULL, 'Login realizado com sucesso', NULL, NULL, '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-11-27 22:21:36.109984', NULL, NULL),
(30, 1, 'clever.admin', 'LOGIN', 'Segurança', NULL, NULL, 'Login realizado com sucesso', NULL, NULL, '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-11-27 22:40:03.650858', NULL, NULL),
(31, 1, 'clever.admin', 'LOGIN', 'Segurança', NULL, NULL, 'Login realizado com sucesso', NULL, NULL, '::1', 'bruno-runtime/4.3.0', '2026-11-27 22:47:09.320868', NULL, NULL),
(32, 1, 'clever.admin', 'LOGIN', 'Segurança', NULL, NULL, 'Login realizado com sucesso', NULL, NULL, '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-11-27 23:29:49.895657', NULL, NULL),
(33, 1, 'clever.admin', 'LOGIN', 'Segurança', NULL, NULL, 'Login realizado com sucesso', NULL, NULL, '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-11-27 23:53:31.657291', NULL, NULL),
(34, 1, 'clever.admin', 'LOGIN', 'Segurança', NULL, NULL, 'Login realizado com sucesso', NULL, NULL, '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-11-28 00:58:30.003142', NULL, NULL),
(35, 1, 'clever.admin', 'LOGIN', 'Segurança', NULL, NULL, 'Login realizado com sucesso', NULL, NULL, '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', '2026-11-29 00:18:59.435219', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `seg_modulos`
--

DROP TABLE IF EXISTS `seg_modulos`;
CREATE TABLE `seg_modulos` (
  `id` bigint UNSIGNED NOT NULL,
  `nome` varchar(80) NOT NULL,
  `descricao` varchar(240) DEFAULT NULL,
  `icone` varchar(100) DEFAULT NULL,
  `rota` varchar(200) DEFAULT NULL,
  `modulo_pai_id` bigint UNSIGNED DEFAULT NULL,
  `ordem` int NOT NULL DEFAULT '0',
  `ativo` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `seg_modulos`
--

INSERT INTO `seg_modulos` (`id`, `nome`, `descricao`, `icone`, `rota`, `modulo_pai_id`, `ordem`, `ativo`, `created_at`, `updated_at`, `deleted_at`) VALUES
(1, 'Dashboard', 'Painel principal com indicadores e resumos', 'pi-home', '/dashboard', NULL, 1, 1, '2026-04-20 00:00:00.000000', NULL, NULL),
(2, 'Clientes', 'Cadastro e gestão de clientes PF e PJ', 'pi-users', '/clientes', NULL, 2, 1, '2026-04-20 00:00:00.000000', NULL, NULL),
(3, 'Mecânicos', 'Cadastro e gestão de mecânicos', 'pi-wrench', '/mecanicos', NULL, 3, 1, '2026-04-20 00:00:00.000000', NULL, NULL),
(4, 'Veículos', 'Cadastro e histórico de veículos', 'pi-car', '/veiculos', NULL, 4, 1, '2026-04-20 00:00:00.000000', NULL, NULL),
(5, 'Ordens de Serviço', 'Abertura, execução e encerramento de OS', 'pi-clipboard-list', '/ordens', NULL, 5, 1, '2026-04-20 00:00:00.000000', NULL, NULL),
(6, 'Estoque', 'Gestão de peças, movimentações e localização', 'pi-box', '/estoque', NULL, 6, 1, '2026-04-20 00:00:00.000000', NULL, NULL),
(7, 'Financeiro', 'Contas a pagar/receber, lançamentos e pagamentos', 'pi-dollar', '/financeiro', NULL, 7, 1, '2026-04-20 00:00:00.000000', NULL, NULL),
(8, 'Relatórios', 'Geração e exportação de relatórios gerenciais', 'pi-chart-bar', '/relatorios', NULL, 8, 1, '2026-04-20 00:00:00.000000', NULL, NULL),
(9, 'Configurações', 'Parâmetros gerais do sistema', 'pi-cog', '/configuracoes', NULL, 9, 1, '2026-04-20 00:00:00.000000', NULL, NULL),
(10, 'Segurança', 'Gestão de usuários, perfis e permissões de acesso', 'pi-shield', '/seguranca', NULL, 10, 1, '2026-04-20 00:00:00.000000', NULL, NULL),
(11, 'Fornecedores', 'Cadastro e gestão de fornecedores', 'pi-truck', '/fornecedores', NULL, 11, 1, '2026-04-20 00:00:00.000000', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `seg_perfis`
--

DROP TABLE IF EXISTS `seg_perfis`;
CREATE TABLE `seg_perfis` (
  `id` bigint UNSIGNED NOT NULL,
  `nome` varchar(80) NOT NULL,
  `descricao` varchar(240) DEFAULT NULL,
  `nivel` int NOT NULL DEFAULT '0',
  `status` int NOT NULL DEFAULT '1',
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `seg_perfis`
--

INSERT INTO `seg_perfis` (`id`, `nome`, `descricao`, `nivel`, `status`, `created_at`, `updated_at`, `deleted_at`) VALUES
(1, 'Administrador', 'Acesso total ao sistema, incluindo configurações e segurança', 1, 1, '2026-04-20 00:00:00.000000', NULL, NULL),
(2, 'Gerente', 'Gestão operacional e financeira completa, sem acesso a configurações de segurança', 2, 1, '2026-04-20 00:00:00.000000', NULL, NULL),
(3, 'Recepcionista', 'Atendimento ao cliente: cadastro, veículos e abertura de OS', 3, 1, '2026-04-20 00:00:00.000000', NULL, NULL),
(4, 'Financeiro', 'Gestão financeira, contas, lançamentos e relatórios', 4, 1, '2026-04-20 00:00:00.000000', NULL, NULL),
(5, 'Mecânico', 'Execução de ordens de serviço e consulta de estoque', 5, 1, '2026-04-20 00:00:00.000000', NULL, NULL),
(6, 'Consulta', 'Acesso somente leitura a todos os módulos operacionais', 6, 1, '2026-04-20 00:00:00.000000', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `seg_perfis_permissoes`
--

DROP TABLE IF EXISTS `seg_perfis_permissoes`;
CREATE TABLE `seg_perfis_permissoes` (
  `perfil_id` bigint UNSIGNED NOT NULL,
  `permissao_id` bigint UNSIGNED NOT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `seg_perfis_permissoes`
--

INSERT INTO `seg_perfis_permissoes` (`perfil_id`, `permissao_id`, `created_at`) VALUES
(1, 1, '2026-04-20 00:00:00.000000'),
(1, 2, '2026-04-20 00:00:00.000000'),
(1, 3, '2026-04-20 00:00:00.000000'),
(1, 4, '2026-04-20 00:00:00.000000'),
(1, 5, '2026-04-20 00:00:00.000000'),
(1, 6, '2026-04-20 00:00:00.000000'),
(1, 7, '2026-04-20 00:00:00.000000'),
(1, 8, '2026-04-20 00:00:00.000000'),
(1, 9, '2026-04-20 00:00:00.000000'),
(1, 10, '2026-04-20 00:00:00.000000'),
(1, 11, '2026-04-20 00:00:00.000000'),
(1, 12, '2026-04-20 00:00:00.000000'),
(1, 13, '2026-04-20 00:00:00.000000'),
(1, 14, '2026-04-20 00:00:00.000000'),
(1, 15, '2026-04-20 00:00:00.000000'),
(1, 16, '2026-04-20 00:00:00.000000'),
(1, 17, '2026-04-20 00:00:00.000000'),
(1, 18, '2026-04-20 00:00:00.000000'),
(1, 19, '2026-04-20 00:00:00.000000'),
(1, 20, '2026-04-20 00:00:00.000000'),
(1, 21, '2026-04-20 00:00:00.000000'),
(1, 22, '2026-04-20 00:00:00.000000'),
(1, 23, '2026-04-20 00:00:00.000000'),
(1, 24, '2026-04-20 00:00:00.000000'),
(1, 25, '2026-04-20 00:00:00.000000'),
(1, 26, '2026-04-20 00:00:00.000000'),
(1, 27, '2026-04-20 00:00:00.000000'),
(1, 28, '2026-04-20 00:00:00.000000'),
(1, 29, '2026-04-20 00:00:00.000000'),
(1, 30, '2026-04-20 00:00:00.000000'),
(1, 31, '2026-04-20 00:00:00.000000'),
(1, 32, '2026-04-20 00:00:00.000000'),
(1, 33, '2026-04-20 00:00:00.000000'),
(1, 34, '2026-04-20 00:00:00.000000'),
(1, 35, '2026-04-20 00:00:00.000000'),
(1, 36, '2026-04-20 00:00:00.000000'),
(1, 37, '2026-04-20 00:00:00.000000'),
(1, 38, '2026-04-20 00:00:00.000000'),
(1, 39, '2026-04-20 00:00:00.000000'),
(1, 40, '2026-04-20 00:00:00.000000'),
(1, 41, '2026-04-20 00:00:00.000000'),
(1, 42, '2026-04-20 00:00:00.000000'),
(1, 43, '2026-04-20 00:00:00.000000'),
(1, 44, '2026-04-20 00:00:00.000000'),
(1, 45, '2026-04-20 00:00:00.000000'),
(1, 46, '2026-04-20 00:00:00.000000'),
(2, 1, '2026-04-20 00:00:00.000000'),
(2, 2, '2026-04-20 00:00:00.000000'),
(2, 3, '2026-04-20 00:00:00.000000'),
(2, 4, '2026-04-20 00:00:00.000000'),
(2, 5, '2026-04-20 00:00:00.000000'),
(2, 6, '2026-04-20 00:00:00.000000'),
(2, 7, '2026-04-20 00:00:00.000000'),
(2, 8, '2026-04-20 00:00:00.000000'),
(2, 9, '2026-04-20 00:00:00.000000'),
(2, 10, '2026-04-20 00:00:00.000000'),
(2, 11, '2026-04-20 00:00:00.000000'),
(2, 12, '2026-04-20 00:00:00.000000'),
(2, 13, '2026-04-20 00:00:00.000000'),
(2, 14, '2026-04-20 00:00:00.000000'),
(2, 15, '2026-04-20 00:00:00.000000'),
(2, 16, '2026-04-20 00:00:00.000000'),
(2, 17, '2026-04-20 00:00:00.000000'),
(2, 18, '2026-04-20 00:00:00.000000'),
(2, 19, '2026-04-20 00:00:00.000000'),
(2, 20, '2026-04-20 00:00:00.000000'),
(2, 21, '2026-04-20 00:00:00.000000'),
(2, 22, '2026-04-20 00:00:00.000000'),
(2, 23, '2026-04-20 00:00:00.000000'),
(2, 24, '2026-04-20 00:00:00.000000'),
(2, 25, '2026-04-20 00:00:00.000000'),
(2, 26, '2026-04-20 00:00:00.000000'),
(2, 27, '2026-04-20 00:00:00.000000'),
(2, 28, '2026-04-20 00:00:00.000000'),
(2, 29, '2026-04-20 00:00:00.000000'),
(2, 30, '2026-04-20 00:00:00.000000'),
(2, 31, '2026-04-20 00:00:00.000000'),
(2, 32, '2026-04-20 00:00:00.000000'),
(2, 33, '2026-04-20 00:00:00.000000'),
(2, 34, '2026-04-20 00:00:00.000000'),
(2, 35, '2026-04-20 00:00:00.000000'),
(2, 36, '2026-04-20 00:00:00.000000'),
(2, 38, '2026-04-20 00:00:00.000000'),
(2, 42, '2026-04-20 00:00:00.000000'),
(2, 43, '2026-04-20 00:00:00.000000'),
(2, 44, '2026-04-20 00:00:00.000000'),
(2, 45, '2026-04-20 00:00:00.000000'),
(2, 46, '2026-04-20 00:00:00.000000'),
(3, 1, '2026-04-20 00:00:00.000000'),
(3, 2, '2026-04-20 00:00:00.000000'),
(3, 3, '2026-04-20 00:00:00.000000'),
(3, 4, '2026-04-20 00:00:00.000000'),
(3, 7, '2026-04-20 00:00:00.000000'),
(3, 12, '2026-04-20 00:00:00.000000'),
(3, 13, '2026-04-20 00:00:00.000000'),
(3, 14, '2026-04-20 00:00:00.000000'),
(3, 17, '2026-04-20 00:00:00.000000'),
(3, 18, '2026-04-20 00:00:00.000000'),
(3, 19, '2026-04-20 00:00:00.000000'),
(3, 42, '2026-04-20 00:00:00.000000'),
(4, 1, '2026-04-20 00:00:00.000000'),
(4, 2, '2026-04-20 00:00:00.000000'),
(4, 17, '2026-04-20 00:00:00.000000'),
(4, 28, '2026-04-20 00:00:00.000000'),
(4, 29, '2026-04-20 00:00:00.000000'),
(4, 30, '2026-04-20 00:00:00.000000'),
(4, 31, '2026-04-20 00:00:00.000000'),
(4, 32, '2026-04-20 00:00:00.000000'),
(4, 33, '2026-04-20 00:00:00.000000'),
(4, 34, '2026-04-20 00:00:00.000000'),
(4, 35, '2026-04-20 00:00:00.000000'),
(5, 1, '2026-04-20 00:00:00.000000'),
(5, 2, '2026-04-20 00:00:00.000000'),
(5, 12, '2026-04-20 00:00:00.000000'),
(5, 17, '2026-04-20 00:00:00.000000'),
(5, 19, '2026-04-20 00:00:00.000000'),
(5, 22, '2026-04-20 00:00:00.000000'),
(5, 23, '2026-04-20 00:00:00.000000'),
(5, 25, '2026-04-20 00:00:00.000000'),
(6, 1, '2026-04-20 00:00:00.000000'),
(6, 2, '2026-04-20 00:00:00.000000'),
(6, 7, '2026-04-20 00:00:00.000000'),
(6, 12, '2026-04-20 00:00:00.000000'),
(6, 17, '2026-04-20 00:00:00.000000'),
(6, 23, '2026-04-20 00:00:00.000000'),
(6, 28, '2026-04-20 00:00:00.000000'),
(6, 34, '2026-04-20 00:00:00.000000'),
(6, 42, '2026-04-20 00:00:00.000000');

-- --------------------------------------------------------

--
-- Estrutura para tabela `seg_permissoes`
--

DROP TABLE IF EXISTS `seg_permissoes`;
CREATE TABLE `seg_permissoes` (
  `id` bigint UNSIGNED NOT NULL,
  `modulo_id` bigint UNSIGNED NOT NULL,
  `acao` varchar(30) NOT NULL,
  `descricao` varchar(200) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `seg_permissoes`
--

INSERT INTO `seg_permissoes` (`id`, `modulo_id`, `acao`, `descricao`, `created_at`, `updated_at`, `deleted_at`) VALUES
(1, 1, 'visualizar', 'Visualizar painel de indicadores', '2026-04-20 00:00:00.000000', NULL, NULL),
(2, 2, 'visualizar', 'Consultar lista e detalhes de clientes', '2026-04-20 00:00:00.000000', NULL, NULL),
(3, 2, 'criar', 'Cadastrar novos clientes', '2026-04-20 00:00:00.000000', NULL, NULL),
(4, 2, 'editar', 'Alterar dados de clientes', '2026-04-20 00:00:00.000000', NULL, NULL),
(5, 2, 'excluir', 'Remover clientes do sistema', '2026-04-20 00:00:00.000000', NULL, NULL),
(6, 2, 'exportar', 'Exportar listagem de clientes', '2026-04-20 00:00:00.000000', NULL, NULL),
(7, 3, 'visualizar', 'Consultar lista e perfis de mecânicos', '2026-04-20 00:00:00.000000', NULL, NULL),
(8, 3, 'criar', 'Cadastrar novos mecânicos', '2026-04-20 00:00:00.000000', NULL, NULL),
(9, 3, 'editar', 'Alterar dados de mecânicos', '2026-04-20 00:00:00.000000', NULL, NULL),
(10, 3, 'excluir', 'Remover mecânicos do sistema', '2026-04-20 00:00:00.000000', NULL, NULL),
(11, 3, 'exportar', 'Exportar listagem de mecânicos', '2026-04-20 00:00:00.000000', NULL, NULL),
(12, 4, 'visualizar', 'Consultar veículos e histórico', '2026-04-20 00:00:00.000000', NULL, NULL),
(13, 4, 'criar', 'Cadastrar novos veículos', '2026-04-20 00:00:00.000000', NULL, NULL),
(14, 4, 'editar', 'Alterar dados de veículos', '2026-04-20 00:00:00.000000', NULL, NULL),
(15, 4, 'excluir', 'Remover veículos do sistema', '2026-04-20 00:00:00.000000', NULL, NULL),
(16, 4, 'exportar', 'Exportar listagem de veículos', '2026-04-20 00:00:00.000000', NULL, NULL),
(17, 5, 'visualizar', 'Consultar ordens de serviço', '2026-04-20 00:00:00.000000', NULL, NULL),
(18, 5, 'criar', 'Abrir novas ordens de serviço', '2026-04-20 00:00:00.000000', NULL, NULL),
(19, 5, 'editar', 'Atualizar ordens de serviço', '2026-04-20 00:00:00.000000', NULL, NULL),
(20, 5, 'excluir', 'Cancelar/remover ordens de serviço', '2026-04-20 00:00:00.000000', NULL, NULL),
(21, 5, 'exportar', 'Exportar ordens de serviço', '2026-04-20 00:00:00.000000', NULL, NULL),
(22, 5, 'aprovar', 'Aprovar orçamentos e liberar execução de OS', '2026-04-20 00:00:00.000000', NULL, NULL),
(23, 6, 'visualizar', 'Consultar peças e movimentações de estoque', '2026-04-20 00:00:00.000000', NULL, NULL),
(24, 6, 'criar', 'Adicionar peças e entradas de estoque', '2026-04-20 00:00:00.000000', NULL, NULL),
(25, 6, 'editar', 'Ajustar dados de peças e localizações', '2026-04-20 00:00:00.000000', NULL, NULL),
(26, 6, 'excluir', 'Remover peças do estoque', '2026-04-20 00:00:00.000000', NULL, NULL),
(27, 6, 'exportar', 'Exportar relatório de estoque', '2026-04-20 00:00:00.000000', NULL, NULL),
(28, 7, 'visualizar', 'Consultar lançamentos, contas e pagamentos', '2026-04-20 00:00:00.000000', NULL, NULL),
(29, 7, 'criar', 'Registrar lançamentos e contas', '2026-04-20 00:00:00.000000', NULL, NULL),
(30, 7, 'editar', 'Alterar lançamentos e contas', '2026-04-20 00:00:00.000000', NULL, NULL),
(31, 7, 'excluir', 'Remover lançamentos e contas', '2026-04-20 00:00:00.000000', NULL, NULL),
(32, 7, 'exportar', 'Exportar extratos e relatórios financeiros', '2026-04-20 00:00:00.000000', NULL, NULL),
(33, 7, 'aprovar', 'Aprovar lançamentos e baixas financeiras', '2026-04-20 00:00:00.000000', NULL, NULL),
(34, 8, 'visualizar', 'Visualizar relatórios gerenciais', '2026-04-20 00:00:00.000000', NULL, NULL),
(35, 8, 'exportar', 'Exportar relatórios em PDF/Excel', '2026-04-20 00:00:00.000000', NULL, NULL),
(36, 9, 'visualizar', 'Visualizar parâmetros do sistema', '2026-04-20 00:00:00.000000', NULL, NULL),
(37, 9, 'editar', 'Alterar parâmetros e configurações do sistema', '2026-04-20 00:00:00.000000', NULL, NULL),
(38, 10, 'visualizar', 'Consultar usuários, perfis e permissões', '2026-04-20 00:00:00.000000', NULL, NULL),
(39, 10, 'criar', 'Criar usuários e perfis de acesso', '2026-04-20 00:00:00.000000', NULL, NULL),
(40, 10, 'editar', 'Editar usuários, perfis e permissões', '2026-04-20 00:00:00.000000', NULL, NULL),
(41, 10, 'excluir', 'Remover usuários e perfis de acesso', '2026-04-20 00:00:00.000000', NULL, NULL),
(42, 11, 'visualizar', 'Consultar lista e detalhes de fornecedores', '2026-04-20 00:00:00.000000', NULL, NULL),
(43, 11, 'criar', 'Cadastrar novos fornecedores', '2026-04-20 00:00:00.000000', NULL, NULL),
(44, 11, 'editar', 'Alterar dados de fornecedores', '2026-04-20 00:00:00.000000', NULL, NULL),
(45, 11, 'excluir', 'Remover fornecedores do sistema', '2026-04-20 00:00:00.000000', NULL, NULL),
(46, 11, 'exportar', 'Exportar listagem de fornecedores', '2026-04-20 00:00:00.000000', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `seg_refresh_tokens`
--

DROP TABLE IF EXISTS `seg_refresh_tokens`;
CREATE TABLE `seg_refresh_tokens` (
  `id` bigint UNSIGNED NOT NULL,
  `usuario_id` bigint UNSIGNED NOT NULL,
  `token_hash` varchar(255) NOT NULL,
  `expira_em` datetime(6) NOT NULL,
  `revogado_em` datetime(6) DEFAULT NULL,
  `motivo_revogacao` varchar(160) DEFAULT NULL,
  `ip_criacao` varchar(45) DEFAULT NULL,
  `user_agent_criacao` varchar(500) DEFAULT NULL,
  `ultimo_uso_em` datetime(6) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `seg_refresh_tokens`
--

INSERT INTO `seg_refresh_tokens` (`id`, `usuario_id`, `token_hash`, `expira_em`, `revogado_em`, `motivo_revogacao`, `ip_criacao`, `user_agent_criacao`, `ultimo_uso_em`, `created_at`, `updated_at`, `deleted_at`) VALUES
(1, 1, 'B991A5C25EFAC0A3F8FFD5D611CF3092D57381EA31CF536B91976280616A084B', '2026-11-27 00:16:56.002681', '2026-11-20 00:24:22.235349', 'Substituído por novo login', '::1', 'bruno-runtime/4.3.0', NULL, '2026-11-20 00:16:56.041439', '2026-11-20 00:24:22.235593', NULL),
(2, 1, 'C75DECC72E2E694483F711611BCF062B0BBC46E243F957EDC1CCE6BE8119F484', '2026-11-27 00:24:22.227800', NULL, NULL, '::1', 'bruno-runtime/4.3.0', NULL, '2026-11-20 00:24:22.253948', NULL, NULL),
(3, 1, '0D52E2AAB627BE6EA37EF6791A89EF9179AEE44A727F97486A4A904280A6DC24', '2026-12-04 03:21:14.051830', '2026-11-27 03:28:55.148200', 'Substituído por novo login', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', NULL, '2026-11-27 03:21:14.096269', '2026-11-27 03:28:55.148408', NULL),
(4, 1, '0858E38CFB11628D6D4ACE24C9049BC26D4C66678525AE7837AE3355BAEDA273', '2026-12-04 03:28:55.140041', '2026-11-27 03:51:32.383224', 'Substituído por novo login', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', NULL, '2026-11-27 03:28:55.168642', '2026-11-27 03:51:32.383409', NULL),
(5, 1, '41EF02FBE259DC576123499871E67ABD10834298BFEF2053B10F9B7EA36993F2', '2026-12-04 03:51:32.315091', '2026-11-27 04:01:10.838893', 'Substituído por novo login', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', NULL, '2026-11-27 03:51:32.415621', '2026-11-27 04:01:10.839037', NULL),
(6, 1, 'E3C67686B931BC0A358BE08E22EE81AE51B652ACF09276C60F111587DBEE8F78', '2026-12-04 04:01:10.760751', '2026-11-27 14:08:27.099982', 'Substituído por novo login', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', NULL, '2026-11-27 04:01:10.866486', '2026-11-27 14:08:27.100139', NULL),
(7, 1, '84A0D32C34D598D20894517ED3077E31C6D369F5E770B52D28134CA43A416655', '2026-12-04 14:08:27.030736', '2026-11-27 19:11:05.919730', 'Substituído por novo login', '::1', 'bruno-runtime/4.3.0', NULL, '2026-11-27 14:08:27.134539', '2026-11-27 19:11:05.919919', NULL),
(8, 1, 'ACA88299AAA4103799776C3922EFC324DF9B4BFAD9E8CFF6ADA9B5BFBA304F49', '2026-12-04 19:11:05.841384', '2026-11-27 22:21:36.348093', 'Substituído por novo login', '::1', 'bruno-runtime/4.3.0', NULL, '2026-11-27 19:11:05.953297', '2026-11-27 22:21:36.348225', NULL),
(9, 1, '6DB886D7020814497609B9A99A4057326B58F60D007BA98E9F9A155EEB0D8555', '2026-12-04 22:21:36.296983', '2026-11-27 22:40:03.832017', 'Substituído por novo login', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', NULL, '2026-11-27 22:21:36.373716', '2026-11-27 22:40:03.832215', NULL),
(10, 1, '23D36E2758CAE12AF9F6F6CE748A75F5BDC21FC5AB1CF9154DA8FF5C51AFDCCD', '2026-12-04 22:40:03.783762', '2026-11-27 22:47:09.354567', 'Substituído por novo login', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', NULL, '2026-11-27 22:40:03.869424', '2026-11-27 22:47:09.354568', NULL),
(11, 1, '2179688920B013E10FFFC111D621B2555A6D570C1859D0E56BD4D15A029E34FD', '2026-12-04 22:47:09.347844', '2026-11-27 23:29:49.934593', 'Substituído por novo login', '::1', 'bruno-runtime/4.3.0', NULL, '2026-11-27 22:47:09.377923', '2026-11-27 23:29:49.934594', NULL),
(12, 1, 'F9D16463C5838276802F8199DAFF4DDD582B9818C112B364FC90148DDE0A3667', '2026-12-04 23:29:49.927082', '2026-11-27 23:53:31.911210', 'Substituído por novo login', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', NULL, '2026-11-27 23:29:49.950657', '2026-11-27 23:53:31.911359', NULL),
(13, 1, '5A3CC2ADC0BA316B3E1F16F46D7E255699298B9F8511F833EEC51416058B4C23', '2026-12-04 23:53:31.847701', '2026-11-28 00:58:30.279189', 'Substituído por novo login', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', NULL, '2026-11-27 23:53:31.952296', '2026-11-28 00:58:30.279323', NULL),
(14, 1, '39AA625AFFC8BDBF316049EF7AD94AD32C3537D685D7E04FBAA5BFD5CF6F7B6B', '2026-12-05 00:58:30.206617', '2026-11-29 00:18:59.685019', 'Substituído por novo login', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', NULL, '2026-11-28 00:58:30.305155', '2026-11-29 00:18:59.685163', NULL),
(15, 1, '9184369D5CADD023736DA17A13BF7F11C176F55C61B0B25107E13747ED7ACABC', '2026-12-06 00:18:59.612179', NULL, NULL, '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', NULL, '2026-11-29 00:18:59.709289', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `seg_usuarios`
--

DROP TABLE IF EXISTS `seg_usuarios`;
CREATE TABLE `seg_usuarios` (
  `id` bigint UNSIGNED NOT NULL,
  `nome` varchar(160) NOT NULL,
  `email` varchar(160) NOT NULL,
  `login` varchar(80) NOT NULL,
  `senha` varchar(255) NOT NULL,
  `telefone` varchar(30) DEFAULT NULL,
  `foto_url` varchar(500) DEFAULT NULL,
  `status` int NOT NULL DEFAULT '1',
  `ultimo_login` datetime(6) DEFAULT NULL,
  `token_reset` varchar(255) DEFAULT NULL,
  `token_reset_expira_em` datetime(6) DEFAULT NULL,
  `tentativas_login` int NOT NULL DEFAULT '0',
  `bloqueado_ate` datetime(6) DEFAULT NULL,
  `criado_por` bigint UNSIGNED DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6),
  `deleted_at` datetime(6) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `seg_usuarios`
--

INSERT INTO `seg_usuarios` (`id`, `nome`, `email`, `login`, `senha`, `telefone`, `foto_url`, `status`, `ultimo_login`, `token_reset`, `token_reset_expira_em`, `tentativas_login`, `bloqueado_ate`, `criado_por`, `created_at`, `updated_at`, `deleted_at`) VALUES
(1, 'Clever Santoro Lopes', 'clever.admin@oficina.com', 'clever.admin', '$2a$12$aFTOofK36ra9wJKNX.UTPeo/tfIhVfrJqbFvY6RoeC2FXoo/qQldq', '(11) 95241-5782', NULL, 1, '2026-11-29 00:18:59.000518', NULL, NULL, 0, NULL, NULL, '2026-04-20 00:00:00.000000', '2026-11-29 00:18:59.000802', NULL),
(2, 'Carlos Alberto Gerente', 'carlos.gerente@oficina.com', 'carlos.gerente', '$2y$12$R7n9lZoMq5wSuVxA3vCdKt4IyBpG2eLhNpRfQ8hXwZ1cP6tY7kH3A', '(11) 98000-1002', NULL, 1, NULL, NULL, NULL, 0, NULL, 1, '2026-04-20 00:00:00.000000', NULL, NULL),
(3, 'Ana Paula Recepcionista', 'ana.recep@oficina.com', 'ana.recep', '$2y$12$U8o0mApNr6xTvWyB4wDeJu5JzCqH3fMiOqSgR9iYxA2dQ7uZ8lI4D', '(11) 97000-1003', NULL, 1, NULL, NULL, NULL, 0, NULL, 1, '2026-04-20 00:00:00.000000', NULL, NULL),
(4, 'Roberto Financeiro', 'roberto.fin@oficina.com', 'roberto.fin', '$2y$12$V9p1nBqOr7yUwXzC5xEfKv6KaDrI4gNjPrThS0jZyB3eR8vA9mJ5E', '(11) 96000-1004', NULL, 1, NULL, NULL, NULL, 0, NULL, 1, '2026-04-20 00:00:00.000000', NULL, NULL),
(5, 'João Mecânico Silva', 'joao.mec@oficina.com', 'joao.mec', '$2y$12$W0q2oCrPs8zVxYaD6yFgLw7LbEsJ5hOkQsUiT1kAzC4fS9wB0nK6F', '(11) 95000-1005', NULL, 1, NULL, NULL, NULL, 0, NULL, 1, '2026-04-20 00:00:00.000000', NULL, NULL),
(6, 'Consulta Sistema', 'consulta@oficina.com', 'consulta.view', '$2y$12$X1r3pDsQt9aWyZbE7zGhMx8McFtK6iPkRtVjU2lBaD5gT0xC1oL7G', '(11) 94000-1006', NULL, 1, NULL, NULL, NULL, 0, NULL, 1, '2026-04-20 00:00:00.000000', NULL, NULL);

-- --------------------------------------------------------

--
-- Estrutura para tabela `seg_usuarios_perfis`
--

DROP TABLE IF EXISTS `seg_usuarios_perfis`;
CREATE TABLE `seg_usuarios_perfis` (
  `usuario_id` bigint UNSIGNED NOT NULL,
  `perfil_id` bigint UNSIGNED NOT NULL,
  `ativo` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Despejando dados para a tabela `seg_usuarios_perfis`
--

INSERT INTO `seg_usuarios_perfis` (`usuario_id`, `perfil_id`, `ativo`, `created_at`) VALUES
(1, 1, 1, '2026-04-20 00:00:00.000000'),
(2, 2, 1, '2026-04-20 00:00:00.000000'),
(3, 3, 1, '2026-04-20 00:00:00.000000'),
(4, 4, 1, '2026-04-20 00:00:00.000000'),
(5, 5, 1, '2026-04-20 00:00:00.000000'),
(6, 6, 1, '2026-04-20 00:00:00.000000');

--
-- Índices para tabelas despejadas
--

--
-- Índices de tabela `cad_atividades_profissionais`
--
ALTER TABLE `cad_atividades_profissionais`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_atividades_codigo` (`codigo`),
  ADD UNIQUE KEY `uq_atividades_nome` (`nome`);

--
-- Índices de tabela `cad_clientes`
--
ALTER TABLE `cad_clientes`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_clientes_pessoa` (`pessoa_id`),
  ADD UNIQUE KEY `uq_clientes_codigo` (`codigo`),
  ADD KEY `ix_clientes_status` (`status`),
  ADD KEY `fk_clientes_origem` (`origem_id`);

--
-- Índices de tabela `cad_clientes_financeiro`
--
ALTER TABLE `cad_clientes_financeiro`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_cliente_financeiro` (`cliente_id`);

--
-- Índices de tabela `cad_clientes_indicacoes`
--
ALTER TABLE `cad_clientes_indicacoes`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ix_cliente_indicacoes_cliente` (`cliente_id`);

--
-- Índices de tabela `cad_clientes_lgpd_consentimentos`
--
ALTER TABLE `cad_clientes_lgpd_consentimentos`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ix_cliente_lgpd_cliente` (`cliente_id`);

--
-- Índices de tabela `cad_clientes_origens`
--
ALTER TABLE `cad_clientes_origens`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_clientes_origens_nome` (`nome`);

--
-- Índices de tabela `cad_fornecedores`
--
ALTER TABLE `cad_fornecedores`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_fornecedores_pessoa` (`pessoa_id`),
  ADD UNIQUE KEY `uq_fornecedores_codigo` (`codigo`),
  ADD KEY `fk_fornecedores_segmento` (`segmento_principal_id`);

--
-- Índices de tabela `cad_fornecedores_avaliacoes`
--
ALTER TABLE `cad_fornecedores_avaliacoes`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ix_fornecedor_avaliacoes` (`fornecedor_id`,`data_avaliacao`);

--
-- Índices de tabela `cad_fornecedores_bancos`
--
ALTER TABLE `cad_fornecedores_bancos`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ix_fornecedor_bancos` (`fornecedor_id`);

--
-- Índices de tabela `cad_fornecedores_certificacoes`
--
ALTER TABLE `cad_fornecedores_certificacoes`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ix_fornecedor_certificacoes` (`fornecedor_id`);

--
-- Índices de tabela `cad_fornecedores_representantes`
--
ALTER TABLE `cad_fornecedores_representantes`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_fornecedor_representante` (`fornecedor_id`,`pessoa_id`),
  ADD KEY `fk_representantes_pessoa` (`pessoa_id`);

--
-- Índices de tabela `cad_fornecedores_segmentos`
--
ALTER TABLE `cad_fornecedores_segmentos`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_fornecedor_segmento_nome` (`nome`);

--
-- Índices de tabela `cad_fornecedores_segmentos_rel`
--
ALTER TABLE `cad_fornecedores_segmentos_rel`
  ADD PRIMARY KEY (`fornecedor_id`,`segmento_id`),
  ADD KEY `fk_fornec_segmentos_rel_segmento` (`segmento_id`);

--
-- Índices de tabela `cad_mecanicos`
--
ALTER TABLE `cad_mecanicos`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_mecanicos_prestador` (`prestador_id`),
  ADD UNIQUE KEY `uq_mecanicos_matricula` (`matricula`);

--
-- Índices de tabela `cad_pessoas`
--
ALTER TABLE `cad_pessoas`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_cad_pessoas_codigo` (`codigo`),
  ADD UNIQUE KEY `uq_cad_pessoas_documento` (`documento`),
  ADD KEY `ix_cad_pessoas_nome` (`nome`),
  ADD KEY `ix_cad_pessoas_tipo_ativo` (`tipo_pessoa`,`ativo`);

--
-- Índices de tabela `cad_pessoas_anexos`
--
ALTER TABLE `cad_pessoas_anexos`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ix_pessoas_anexos_pessoa` (`pessoa_id`);

--
-- Índices de tabela `cad_pessoas_contatos`
--
ALTER TABLE `cad_pessoas_contatos`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ix_pessoas_contatos_pessoa` (`pessoa_id`);

--
-- Índices de tabela `cad_pessoas_documentos`
--
ALTER TABLE `cad_pessoas_documentos`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ix_pessoas_documentos_pessoa` (`pessoa_id`);

--
-- Índices de tabela `cad_pessoas_enderecos`
--
ALTER TABLE `cad_pessoas_enderecos`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ix_pessoas_enderecos_pessoa` (`pessoa_id`),
  ADD KEY `ix_pessoas_enderecos_cep` (`cep`);

--
-- Índices de tabela `cad_pessoas_pf`
--
ALTER TABLE `cad_pessoas_pf`
  ADD PRIMARY KEY (`pessoa_id`);

--
-- Índices de tabela `cad_pessoas_pj`
--
ALTER TABLE `cad_pessoas_pj`
  ADD PRIMARY KEY (`pessoa_id`);

--
-- Índices de tabela `cad_prestadores`
--
ALTER TABLE `cad_prestadores`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_prestadores_pessoa` (`pessoa_id`),
  ADD UNIQUE KEY `uq_prestadores_codigo` (`codigo`);

--
-- Índices de tabela `cad_prestadores_atividades`
--
ALTER TABLE `cad_prestadores_atividades`
  ADD PRIMARY KEY (`prestador_id`,`atividade_profissional_id`),
  ADD UNIQUE KEY `uq_prestador_atividade_principal` (`prestador_principal_id`),
  ADD KEY `fk_prest_ativ_atividade` (`atividade_profissional_id`);

--
-- Índices de tabela `cad_prestadores_certificacoes`
--
ALTER TABLE `cad_prestadores_certificacoes`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ix_prest_cert_prestador` (`prestador_id`);

--
-- Índices de tabela `cad_prestadores_disponibilidades`
--
ALTER TABLE `cad_prestadores_disponibilidades`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ix_prest_disp_prestador` (`prestador_id`);

--
-- Índices de tabela `cad_prestadores_experiencias`
--
ALTER TABLE `cad_prestadores_experiencias`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ix_prest_exp_prestador` (`prestador_id`);

--
-- Índices de tabela `cad_veiculos`
--
ALTER TABLE `cad_veiculos`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_veiculos_placa` (`placa`),
  ADD UNIQUE KEY `uq_veiculos_chassi` (`chassi`),
  ADD KEY `ix_veiculos_cliente` (`cliente_id`),
  ADD KEY `fk_veiculos_marca` (`marca_id`),
  ADD KEY `fk_veiculos_modelo` (`modelo_id`);

--
-- Índices de tabela `cad_veiculos_marcas`
--
ALTER TABLE `cad_veiculos_marcas`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_veiculo_marca_nome` (`nome`);

--
-- Índices de tabela `cad_veiculos_modelos`
--
ALTER TABLE `cad_veiculos_modelos`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_veiculo_modelo` (`marca_id`,`nome`);

--
-- Índices de tabela `est_categorias`
--
ALTER TABLE `est_categorias`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_est_categoria_nome` (`nome`),
  ADD KEY `fk_est_categoria_pai` (`categoria_pai_id`);

--
-- Índices de tabela `est_fabricantes`
--
ALTER TABLE `est_fabricantes`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_est_fabricante_nome` (`nome`);

--
-- Índices de tabela `est_localizacoes`
--
ALTER TABLE `est_localizacoes`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_est_localizacao_codigo` (`codigo`);

--
-- Índices de tabela `est_movimentacoes`
--
ALTER TABLE `est_movimentacoes`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ix_est_mov_peca_data` (`peca_id`,`created_at`),
  ADD KEY `ix_est_mov_origem` (`origem_tipo`,`origem_id`),
  ADD KEY `fk_est_mov_usuario` (`usuario_id`);

--
-- Índices de tabela `est_pecas`
--
ALTER TABLE `est_pecas`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_est_pecas_codigo` (`codigo`),
  ADD UNIQUE KEY `uq_est_pecas_barras` (`codigo_barras`),
  ADD KEY `ix_est_pecas_nome` (`nome`),
  ADD KEY `fk_est_pecas_categoria` (`categoria_id`),
  ADD KEY `fk_est_pecas_fabricante` (`fabricante_id`),
  ADD KEY `fk_est_pecas_localizacao` (`localizacao_id`);

--
-- Índices de tabela `est_pecas_anexos`
--
ALTER TABLE `est_pecas_anexos`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ix_est_pecas_anexos_peca` (`peca_id`);

--
-- Índices de tabela `est_pecas_fornecedores`
--
ALTER TABLE `est_pecas_fornecedores`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_peca_fornecedor` (`peca_id`,`fornecedor_id`),
  ADD KEY `fk_peca_fornec_fornecedor` (`fornecedor_id`);

--
-- Índices de tabela `est_pecas_historico`
--
ALTER TABLE `est_pecas_historico`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ix_est_pecas_hist` (`peca_id`,`created_at`),
  ADD KEY `fk_est_pecas_hist_usuario` (`usuario_id`);

--
-- Índices de tabela `fin_anexos`
--
ALTER TABLE `fin_anexos`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_fin_anexo_pagar` (`conta_pagar_id`),
  ADD KEY `fk_fin_anexo_receber` (`conta_receber_id`),
  ADD KEY `fk_fin_anexo_pagamento` (`pagamento_id`);

--
-- Índices de tabela `fin_contas_pagar`
--
ALTER TABLE `fin_contas_pagar`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ix_fin_pagar_vencimento` (`data_vencimento`),
  ADD KEY `ix_fin_pagar_status` (`status`),
  ADD KEY `fk_fin_pagar_fornecedor` (`fornecedor_id`);

--
-- Índices de tabela `fin_contas_receber`
--
ALTER TABLE `fin_contas_receber`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ix_fin_receber_vencimento` (`data_vencimento`),
  ADD KEY `ix_fin_receber_status` (`status`),
  ADD KEY `fk_fin_receber_cliente` (`cliente_id`),
  ADD KEY `fk_fin_receber_os` (`ordem_servico_id`);

--
-- Índices de tabela `fin_historico`
--
ALTER TABLE `fin_historico`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ix_fin_historico_entidade` (`entidade`,`entidade_id`),
  ADD KEY `ix_fin_historico_data` (`created_at`),
  ADD KEY `fk_fin_historico_usuario` (`usuario_id`);

--
-- Índices de tabela `fin_lancamentos`
--
ALTER TABLE `fin_lancamentos`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ix_fin_lancamentos_competencia` (`data_competencia`),
  ADD KEY `ix_fin_lancamentos_origem` (`origem_tipo`,`origem_id`);

--
-- Índices de tabela `fin_metodos_pagamento`
--
ALTER TABLE `fin_metodos_pagamento`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_fin_metodo_nome` (`nome`);

--
-- Índices de tabela `fin_pagamentos`
--
ALTER TABLE `fin_pagamentos`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ix_fin_pagamento_data` (`data_pagamento`),
  ADD KEY `fk_fin_pag_pagar` (`conta_pagar_id`),
  ADD KEY `fk_fin_pag_receber` (`conta_receber_id`),
  ADD KEY `fk_fin_pag_metodo` (`metodo_pagamento_id`);

--
-- Índices de tabela `os_anexos`
--
ALTER TABLE `os_anexos`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ix_os_anexos_ordem` (`ordem_servico_id`);

--
-- Índices de tabela `os_avaliacoes`
--
ALTER TABLE `os_avaliacoes`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_os_avaliacao` (`ordem_servico_id`),
  ADD KEY `fk_os_avaliacoes_cliente` (`cliente_id`);

--
-- Índices de tabela `os_checklists`
--
ALTER TABLE `os_checklists`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ix_os_checklists_ordem` (`ordem_servico_id`),
  ADD KEY `fk_os_checklists_prestador` (`responsavel_prestador_id`);

--
-- Índices de tabela `os_itens`
--
ALTER TABLE `os_itens`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ix_os_itens_ordem` (`ordem_servico_id`),
  ADD KEY `ix_os_itens_prestador` (`prestador_id`),
  ADD KEY `fk_os_itens_peca` (`peca_id`),
  ADD KEY `fk_os_itens_atividade` (`atividade_profissional_id`);

--
-- Índices de tabela `os_observacoes`
--
ALTER TABLE `os_observacoes`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ix_os_observacoes_ordem` (`ordem_servico_id`),
  ADD KEY `fk_os_observacoes_usuario` (`usuario_id`);

--
-- Índices de tabela `os_ordens`
--
ALTER TABLE `os_ordens`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_os_numero` (`numero`),
  ADD KEY `ix_os_cliente` (`cliente_id`),
  ADD KEY `ix_os_veiculo` (`veiculo_id`),
  ADD KEY `ix_os_status` (`status`),
  ADD KEY `ix_os_abertura` (`data_abertura`);

--
-- Índices de tabela `os_ordens_historico`
--
ALTER TABLE `os_ordens_historico`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ix_os_hist_ordem_data` (`ordem_servico_id`,`data_alteracao`),
  ADD KEY `fk_os_hist_usuario` (`usuario_id`);

--
-- Índices de tabela `os_pagamentos`
--
ALTER TABLE `os_pagamentos`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ix_os_pagamentos_ordem` (`ordem_servico_id`);

--
-- Índices de tabela `seg_audit_log`
--
ALTER TABLE `seg_audit_log`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ix_seg_audit_usuario` (`usuario_id`),
  ADD KEY `ix_seg_audit_tabela_registro` (`tabela`,`registro_id`),
  ADD KEY `ix_seg_audit_data` (`created_at`);

--
-- Índices de tabela `seg_modulos`
--
ALTER TABLE `seg_modulos`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_seg_modulos_nome` (`nome`),
  ADD KEY `fk_seg_modulo_pai` (`modulo_pai_id`);

--
-- Índices de tabela `seg_perfis`
--
ALTER TABLE `seg_perfis`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_seg_perfis_nome` (`nome`);

--
-- Índices de tabela `seg_perfis_permissoes`
--
ALTER TABLE `seg_perfis_permissoes`
  ADD PRIMARY KEY (`perfil_id`,`permissao_id`),
  ADD KEY `fk_seg_perfil_perm_permissao` (`permissao_id`);

--
-- Índices de tabela `seg_permissoes`
--
ALTER TABLE `seg_permissoes`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_seg_permissao` (`modulo_id`,`acao`);

--
-- Índices de tabela `seg_refresh_tokens`
--
ALTER TABLE `seg_refresh_tokens`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_seg_refresh_hash` (`token_hash`),
  ADD KEY `ix_seg_refresh_usuario` (`usuario_id`);

--
-- Índices de tabela `seg_usuarios`
--
ALTER TABLE `seg_usuarios`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_seg_usuario_email` (`email`),
  ADD UNIQUE KEY `uq_seg_usuario_login` (`login`),
  ADD KEY `fk_seg_usuario_criado_por` (`criado_por`);

--
-- Índices de tabela `seg_usuarios_perfis`
--
ALTER TABLE `seg_usuarios_perfis`
  ADD PRIMARY KEY (`usuario_id`,`perfil_id`),
  ADD KEY `fk_seg_usuario_perfil_perfil` (`perfil_id`);

--
-- AUTO_INCREMENT para tabelas despejadas
--

--
-- AUTO_INCREMENT de tabela `cad_atividades_profissionais`
--
ALTER TABLE `cad_atividades_profissionais`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910004;

--
-- AUTO_INCREMENT de tabela `cad_clientes`
--
ALTER TABLE `cad_clientes`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910007;

--
-- AUTO_INCREMENT de tabela `cad_clientes_financeiro`
--
ALTER TABLE `cad_clientes_financeiro`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910007;

--
-- AUTO_INCREMENT de tabela `cad_clientes_indicacoes`
--
ALTER TABLE `cad_clientes_indicacoes`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910007;

--
-- AUTO_INCREMENT de tabela `cad_clientes_lgpd_consentimentos`
--
ALTER TABLE `cad_clientes_lgpd_consentimentos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910008;

--
-- AUTO_INCREMENT de tabela `cad_clientes_origens`
--
ALTER TABLE `cad_clientes_origens`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910006;

--
-- AUTO_INCREMENT de tabela `cad_fornecedores`
--
ALTER TABLE `cad_fornecedores`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910004;

--
-- AUTO_INCREMENT de tabela `cad_fornecedores_avaliacoes`
--
ALTER TABLE `cad_fornecedores_avaliacoes`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910004;

--
-- AUTO_INCREMENT de tabela `cad_fornecedores_bancos`
--
ALTER TABLE `cad_fornecedores_bancos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910004;

--
-- AUTO_INCREMENT de tabela `cad_fornecedores_certificacoes`
--
ALTER TABLE `cad_fornecedores_certificacoes`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910004;

--
-- AUTO_INCREMENT de tabela `cad_fornecedores_representantes`
--
ALTER TABLE `cad_fornecedores_representantes`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910004;

--
-- AUTO_INCREMENT de tabela `cad_fornecedores_segmentos`
--
ALTER TABLE `cad_fornecedores_segmentos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910004;

--
-- AUTO_INCREMENT de tabela `cad_mecanicos`
--
ALTER TABLE `cad_mecanicos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910004;

--
-- AUTO_INCREMENT de tabela `cad_pessoas`
--
ALTER TABLE `cad_pessoas`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910010;

--
-- AUTO_INCREMENT de tabela `cad_pessoas_anexos`
--
ALTER TABLE `cad_pessoas_anexos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910011;

--
-- AUTO_INCREMENT de tabela `cad_pessoas_contatos`
--
ALTER TABLE `cad_pessoas_contatos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910014;

--
-- AUTO_INCREMENT de tabela `cad_pessoas_documentos`
--
ALTER TABLE `cad_pessoas_documentos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910010;

--
-- AUTO_INCREMENT de tabela `cad_pessoas_enderecos`
--
ALTER TABLE `cad_pessoas_enderecos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910009;

--
-- AUTO_INCREMENT de tabela `cad_prestadores`
--
ALTER TABLE `cad_prestadores`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910004;

--
-- AUTO_INCREMENT de tabela `cad_prestadores_certificacoes`
--
ALTER TABLE `cad_prestadores_certificacoes`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910004;

--
-- AUTO_INCREMENT de tabela `cad_prestadores_disponibilidades`
--
ALTER TABLE `cad_prestadores_disponibilidades`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de tabela `cad_prestadores_experiencias`
--
ALTER TABLE `cad_prestadores_experiencias`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910004;

--
-- AUTO_INCREMENT de tabela `cad_veiculos`
--
ALTER TABLE `cad_veiculos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910004;

--
-- AUTO_INCREMENT de tabela `cad_veiculos_marcas`
--
ALTER TABLE `cad_veiculos_marcas`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910004;

--
-- AUTO_INCREMENT de tabela `cad_veiculos_modelos`
--
ALTER TABLE `cad_veiculos_modelos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910004;

--
-- AUTO_INCREMENT de tabela `est_categorias`
--
ALTER TABLE `est_categorias`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910004;

--
-- AUTO_INCREMENT de tabela `est_fabricantes`
--
ALTER TABLE `est_fabricantes`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910004;

--
-- AUTO_INCREMENT de tabela `est_localizacoes`
--
ALTER TABLE `est_localizacoes`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910004;

--
-- AUTO_INCREMENT de tabela `est_movimentacoes`
--
ALTER TABLE `est_movimentacoes`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910004;

--
-- AUTO_INCREMENT de tabela `est_pecas`
--
ALTER TABLE `est_pecas`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910004;

--
-- AUTO_INCREMENT de tabela `est_pecas_anexos`
--
ALTER TABLE `est_pecas_anexos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910004;

--
-- AUTO_INCREMENT de tabela `est_pecas_fornecedores`
--
ALTER TABLE `est_pecas_fornecedores`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910004;

--
-- AUTO_INCREMENT de tabela `est_pecas_historico`
--
ALTER TABLE `est_pecas_historico`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910004;

--
-- AUTO_INCREMENT de tabela `fin_anexos`
--
ALTER TABLE `fin_anexos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de tabela `fin_contas_pagar`
--
ALTER TABLE `fin_contas_pagar`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910004;

--
-- AUTO_INCREMENT de tabela `fin_contas_receber`
--
ALTER TABLE `fin_contas_receber`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910004;

--
-- AUTO_INCREMENT de tabela `fin_historico`
--
ALTER TABLE `fin_historico`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910004;

--
-- AUTO_INCREMENT de tabela `fin_lancamentos`
--
ALTER TABLE `fin_lancamentos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910004;

--
-- AUTO_INCREMENT de tabela `fin_metodos_pagamento`
--
ALTER TABLE `fin_metodos_pagamento`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910004;

--
-- AUTO_INCREMENT de tabela `fin_pagamentos`
--
ALTER TABLE `fin_pagamentos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de tabela `os_anexos`
--
ALTER TABLE `os_anexos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910004;

--
-- AUTO_INCREMENT de tabela `os_avaliacoes`
--
ALTER TABLE `os_avaliacoes`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de tabela `os_checklists`
--
ALTER TABLE `os_checklists`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910004;

--
-- AUTO_INCREMENT de tabela `os_itens`
--
ALTER TABLE `os_itens`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910006;

--
-- AUTO_INCREMENT de tabela `os_observacoes`
--
ALTER TABLE `os_observacoes`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910004;

--
-- AUTO_INCREMENT de tabela `os_ordens`
--
ALTER TABLE `os_ordens`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910004;

--
-- AUTO_INCREMENT de tabela `os_ordens_historico`
--
ALTER TABLE `os_ordens_historico`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910004;

--
-- AUTO_INCREMENT de tabela `os_pagamentos`
--
ALTER TABLE `os_pagamentos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910004;

--
-- AUTO_INCREMENT de tabela `seg_audit_log`
--
ALTER TABLE `seg_audit_log`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=36;

--
-- AUTO_INCREMENT de tabela `seg_modulos`
--
ALTER TABLE `seg_modulos`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910003;

--
-- AUTO_INCREMENT de tabela `seg_perfis`
--
ALTER TABLE `seg_perfis`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT de tabela `seg_permissoes`
--
ALTER TABLE `seg_permissoes`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=47;

--
-- AUTO_INCREMENT de tabela `seg_refresh_tokens`
--
ALTER TABLE `seg_refresh_tokens`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- AUTO_INCREMENT de tabela `seg_usuarios`
--
ALTER TABLE `seg_usuarios`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- Restrições para tabelas despejadas
--

--
-- Restrições para tabelas `cad_clientes`
--
ALTER TABLE `cad_clientes`
  ADD CONSTRAINT `fk_clientes_origem` FOREIGN KEY (`origem_id`) REFERENCES `cad_clientes_origens` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_clientes_pessoa` FOREIGN KEY (`pessoa_id`) REFERENCES `cad_pessoas` (`id`) ON DELETE RESTRICT;

--
-- Restrições para tabelas `cad_clientes_financeiro`
--
ALTER TABLE `cad_clientes_financeiro`
  ADD CONSTRAINT `fk_cliente_financeiro_cliente` FOREIGN KEY (`cliente_id`) REFERENCES `cad_clientes` (`id`) ON DELETE RESTRICT;

--
-- Restrições para tabelas `cad_clientes_indicacoes`
--
ALTER TABLE `cad_clientes_indicacoes`
  ADD CONSTRAINT `fk_cliente_indicacoes_cliente` FOREIGN KEY (`cliente_id`) REFERENCES `cad_clientes` (`id`) ON DELETE RESTRICT;

--
-- Restrições para tabelas `cad_clientes_lgpd_consentimentos`
--
ALTER TABLE `cad_clientes_lgpd_consentimentos`
  ADD CONSTRAINT `fk_cliente_lgpd_cliente` FOREIGN KEY (`cliente_id`) REFERENCES `cad_clientes` (`id`) ON DELETE RESTRICT;

--
-- Restrições para tabelas `cad_fornecedores`
--
ALTER TABLE `cad_fornecedores`
  ADD CONSTRAINT `fk_fornecedores_pessoa` FOREIGN KEY (`pessoa_id`) REFERENCES `cad_pessoas` (`id`) ON DELETE RESTRICT,
  ADD CONSTRAINT `fk_fornecedores_segmento` FOREIGN KEY (`segmento_principal_id`) REFERENCES `cad_fornecedores_segmentos` (`id`) ON DELETE SET NULL;

--
-- Restrições para tabelas `cad_fornecedores_avaliacoes`
--
ALTER TABLE `cad_fornecedores_avaliacoes`
  ADD CONSTRAINT `fk_fornecedor_avaliacoes` FOREIGN KEY (`fornecedor_id`) REFERENCES `cad_fornecedores` (`id`) ON DELETE RESTRICT;

--
-- Restrições para tabelas `cad_fornecedores_bancos`
--
ALTER TABLE `cad_fornecedores_bancos`
  ADD CONSTRAINT `fk_fornecedor_bancos` FOREIGN KEY (`fornecedor_id`) REFERENCES `cad_fornecedores` (`id`) ON DELETE RESTRICT;

--
-- Restrições para tabelas `cad_fornecedores_certificacoes`
--
ALTER TABLE `cad_fornecedores_certificacoes`
  ADD CONSTRAINT `fk_fornecedor_certificacoes` FOREIGN KEY (`fornecedor_id`) REFERENCES `cad_fornecedores` (`id`) ON DELETE RESTRICT;

--
-- Restrições para tabelas `cad_fornecedores_representantes`
--
ALTER TABLE `cad_fornecedores_representantes`
  ADD CONSTRAINT `fk_representantes_fornecedor` FOREIGN KEY (`fornecedor_id`) REFERENCES `cad_fornecedores` (`id`) ON DELETE RESTRICT,
  ADD CONSTRAINT `fk_representantes_pessoa` FOREIGN KEY (`pessoa_id`) REFERENCES `cad_pessoas` (`id`) ON DELETE RESTRICT;

--
-- Restrições para tabelas `cad_fornecedores_segmentos_rel`
--
ALTER TABLE `cad_fornecedores_segmentos_rel`
  ADD CONSTRAINT `fk_fornec_segmentos_rel_fornecedor` FOREIGN KEY (`fornecedor_id`) REFERENCES `cad_fornecedores` (`id`) ON DELETE RESTRICT,
  ADD CONSTRAINT `fk_fornec_segmentos_rel_segmento` FOREIGN KEY (`segmento_id`) REFERENCES `cad_fornecedores_segmentos` (`id`) ON DELETE RESTRICT;

--
-- Restrições para tabelas `cad_mecanicos`
--
ALTER TABLE `cad_mecanicos`
  ADD CONSTRAINT `fk_mecanicos_prestador` FOREIGN KEY (`prestador_id`) REFERENCES `cad_prestadores` (`id`) ON DELETE RESTRICT;

--
-- Restrições para tabelas `cad_pessoas_anexos`
--
ALTER TABLE `cad_pessoas_anexos`
  ADD CONSTRAINT `fk_pessoas_anexos_pessoa` FOREIGN KEY (`pessoa_id`) REFERENCES `cad_pessoas` (`id`) ON DELETE RESTRICT;

--
-- Restrições para tabelas `cad_pessoas_contatos`
--
ALTER TABLE `cad_pessoas_contatos`
  ADD CONSTRAINT `fk_pessoas_contatos_pessoa` FOREIGN KEY (`pessoa_id`) REFERENCES `cad_pessoas` (`id`) ON DELETE RESTRICT;

--
-- Restrições para tabelas `cad_pessoas_documentos`
--
ALTER TABLE `cad_pessoas_documentos`
  ADD CONSTRAINT `fk_pessoas_documentos_pessoa` FOREIGN KEY (`pessoa_id`) REFERENCES `cad_pessoas` (`id`) ON DELETE RESTRICT;

--
-- Restrições para tabelas `cad_pessoas_enderecos`
--
ALTER TABLE `cad_pessoas_enderecos`
  ADD CONSTRAINT `fk_pessoas_enderecos_pessoa` FOREIGN KEY (`pessoa_id`) REFERENCES `cad_pessoas` (`id`) ON DELETE RESTRICT;

--
-- Restrições para tabelas `cad_pessoas_pf`
--
ALTER TABLE `cad_pessoas_pf`
  ADD CONSTRAINT `fk_pessoas_pf_pessoa` FOREIGN KEY (`pessoa_id`) REFERENCES `cad_pessoas` (`id`) ON DELETE RESTRICT;

--
-- Restrições para tabelas `cad_pessoas_pj`
--
ALTER TABLE `cad_pessoas_pj`
  ADD CONSTRAINT `fk_pessoas_pj_pessoa` FOREIGN KEY (`pessoa_id`) REFERENCES `cad_pessoas` (`id`) ON DELETE RESTRICT;

--
-- Restrições para tabelas `cad_prestadores`
--
ALTER TABLE `cad_prestadores`
  ADD CONSTRAINT `fk_prestadores_pessoa` FOREIGN KEY (`pessoa_id`) REFERENCES `cad_pessoas` (`id`) ON DELETE RESTRICT;

--
-- Restrições para tabelas `cad_prestadores_atividades`
--
ALTER TABLE `cad_prestadores_atividades`
  ADD CONSTRAINT `fk_prest_ativ_atividade` FOREIGN KEY (`atividade_profissional_id`) REFERENCES `cad_atividades_profissionais` (`id`) ON DELETE RESTRICT,
  ADD CONSTRAINT `fk_prest_ativ_prestador` FOREIGN KEY (`prestador_id`) REFERENCES `cad_prestadores` (`id`) ON DELETE RESTRICT;

--
-- Restrições para tabelas `cad_prestadores_certificacoes`
--
ALTER TABLE `cad_prestadores_certificacoes`
  ADD CONSTRAINT `fk_prest_cert_prestador` FOREIGN KEY (`prestador_id`) REFERENCES `cad_prestadores` (`id`) ON DELETE RESTRICT;

--
-- Restrições para tabelas `cad_prestadores_disponibilidades`
--
ALTER TABLE `cad_prestadores_disponibilidades`
  ADD CONSTRAINT `fk_prest_disp_prestador` FOREIGN KEY (`prestador_id`) REFERENCES `cad_prestadores` (`id`) ON DELETE RESTRICT;

--
-- Restrições para tabelas `cad_prestadores_experiencias`
--
ALTER TABLE `cad_prestadores_experiencias`
  ADD CONSTRAINT `fk_prest_exp_prestador` FOREIGN KEY (`prestador_id`) REFERENCES `cad_prestadores` (`id`) ON DELETE RESTRICT;

--
-- Restrições para tabelas `cad_veiculos`
--
ALTER TABLE `cad_veiculos`
  ADD CONSTRAINT `fk_veiculos_cliente` FOREIGN KEY (`cliente_id`) REFERENCES `cad_clientes` (`id`) ON DELETE RESTRICT,
  ADD CONSTRAINT `fk_veiculos_marca` FOREIGN KEY (`marca_id`) REFERENCES `cad_veiculos_marcas` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_veiculos_modelo` FOREIGN KEY (`modelo_id`) REFERENCES `cad_veiculos_modelos` (`id`) ON DELETE SET NULL;

--
-- Restrições para tabelas `cad_veiculos_modelos`
--
ALTER TABLE `cad_veiculos_modelos`
  ADD CONSTRAINT `fk_veiculo_modelo_marca` FOREIGN KEY (`marca_id`) REFERENCES `cad_veiculos_marcas` (`id`) ON DELETE RESTRICT;

--
-- Restrições para tabelas `est_categorias`
--
ALTER TABLE `est_categorias`
  ADD CONSTRAINT `fk_est_categoria_pai` FOREIGN KEY (`categoria_pai_id`) REFERENCES `est_categorias` (`id`) ON DELETE SET NULL;

--
-- Restrições para tabelas `est_movimentacoes`
--
ALTER TABLE `est_movimentacoes`
  ADD CONSTRAINT `fk_est_mov_peca` FOREIGN KEY (`peca_id`) REFERENCES `est_pecas` (`id`) ON DELETE RESTRICT,
  ADD CONSTRAINT `fk_est_mov_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `seg_usuarios` (`id`) ON DELETE SET NULL;

--
-- Restrições para tabelas `est_pecas`
--
ALTER TABLE `est_pecas`
  ADD CONSTRAINT `fk_est_pecas_categoria` FOREIGN KEY (`categoria_id`) REFERENCES `est_categorias` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_est_pecas_fabricante` FOREIGN KEY (`fabricante_id`) REFERENCES `est_fabricantes` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_est_pecas_localizacao` FOREIGN KEY (`localizacao_id`) REFERENCES `est_localizacoes` (`id`) ON DELETE SET NULL;

--
-- Restrições para tabelas `est_pecas_anexos`
--
ALTER TABLE `est_pecas_anexos`
  ADD CONSTRAINT `fk_est_pecas_anexos_peca` FOREIGN KEY (`peca_id`) REFERENCES `est_pecas` (`id`) ON DELETE RESTRICT;

--
-- Restrições para tabelas `est_pecas_fornecedores`
--
ALTER TABLE `est_pecas_fornecedores`
  ADD CONSTRAINT `fk_peca_fornec_fornecedor` FOREIGN KEY (`fornecedor_id`) REFERENCES `cad_fornecedores` (`id`) ON DELETE RESTRICT,
  ADD CONSTRAINT `fk_peca_fornec_peca` FOREIGN KEY (`peca_id`) REFERENCES `est_pecas` (`id`) ON DELETE RESTRICT;

--
-- Restrições para tabelas `est_pecas_historico`
--
ALTER TABLE `est_pecas_historico`
  ADD CONSTRAINT `fk_est_pecas_hist_peca` FOREIGN KEY (`peca_id`) REFERENCES `est_pecas` (`id`) ON DELETE RESTRICT,
  ADD CONSTRAINT `fk_est_pecas_hist_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `seg_usuarios` (`id`) ON DELETE SET NULL;

--
-- Restrições para tabelas `fin_anexos`
--
ALTER TABLE `fin_anexos`
  ADD CONSTRAINT `fk_fin_anexo_pagamento` FOREIGN KEY (`pagamento_id`) REFERENCES `fin_pagamentos` (`id`) ON DELETE RESTRICT,
  ADD CONSTRAINT `fk_fin_anexo_pagar` FOREIGN KEY (`conta_pagar_id`) REFERENCES `fin_contas_pagar` (`id`) ON DELETE RESTRICT,
  ADD CONSTRAINT `fk_fin_anexo_receber` FOREIGN KEY (`conta_receber_id`) REFERENCES `fin_contas_receber` (`id`) ON DELETE RESTRICT;

--
-- Restrições para tabelas `fin_contas_pagar`
--
ALTER TABLE `fin_contas_pagar`
  ADD CONSTRAINT `fk_fin_pagar_fornecedor` FOREIGN KEY (`fornecedor_id`) REFERENCES `cad_fornecedores` (`id`) ON DELETE RESTRICT;

--
-- Restrições para tabelas `fin_contas_receber`
--
ALTER TABLE `fin_contas_receber`
  ADD CONSTRAINT `fk_fin_receber_cliente` FOREIGN KEY (`cliente_id`) REFERENCES `cad_clientes` (`id`) ON DELETE RESTRICT,
  ADD CONSTRAINT `fk_fin_receber_os` FOREIGN KEY (`ordem_servico_id`) REFERENCES `os_ordens` (`id`) ON DELETE RESTRICT;

--
-- Restrições para tabelas `fin_historico`
--
ALTER TABLE `fin_historico`
  ADD CONSTRAINT `fk_fin_historico_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `seg_usuarios` (`id`) ON DELETE SET NULL;

--
-- Restrições para tabelas `fin_pagamentos`
--
ALTER TABLE `fin_pagamentos`
  ADD CONSTRAINT `fk_fin_pag_metodo` FOREIGN KEY (`metodo_pagamento_id`) REFERENCES `fin_metodos_pagamento` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_fin_pag_pagar` FOREIGN KEY (`conta_pagar_id`) REFERENCES `fin_contas_pagar` (`id`) ON DELETE RESTRICT,
  ADD CONSTRAINT `fk_fin_pag_receber` FOREIGN KEY (`conta_receber_id`) REFERENCES `fin_contas_receber` (`id`) ON DELETE RESTRICT;

--
-- Restrições para tabelas `os_anexos`
--
ALTER TABLE `os_anexos`
  ADD CONSTRAINT `fk_os_anexos_ordem` FOREIGN KEY (`ordem_servico_id`) REFERENCES `os_ordens` (`id`) ON DELETE RESTRICT;

--
-- Restrições para tabelas `os_avaliacoes`
--
ALTER TABLE `os_avaliacoes`
  ADD CONSTRAINT `fk_os_avaliacoes_cliente` FOREIGN KEY (`cliente_id`) REFERENCES `cad_clientes` (`id`) ON DELETE RESTRICT,
  ADD CONSTRAINT `fk_os_avaliacoes_ordem` FOREIGN KEY (`ordem_servico_id`) REFERENCES `os_ordens` (`id`) ON DELETE RESTRICT;

--
-- Restrições para tabelas `os_checklists`
--
ALTER TABLE `os_checklists`
  ADD CONSTRAINT `fk_os_checklists_ordem` FOREIGN KEY (`ordem_servico_id`) REFERENCES `os_ordens` (`id`) ON DELETE RESTRICT,
  ADD CONSTRAINT `fk_os_checklists_prestador` FOREIGN KEY (`responsavel_prestador_id`) REFERENCES `cad_prestadores` (`id`) ON DELETE SET NULL;

--
-- Restrições para tabelas `os_itens`
--
ALTER TABLE `os_itens`
  ADD CONSTRAINT `fk_os_itens_atividade` FOREIGN KEY (`atividade_profissional_id`) REFERENCES `cad_atividades_profissionais` (`id`) ON DELETE RESTRICT,
  ADD CONSTRAINT `fk_os_itens_ordem` FOREIGN KEY (`ordem_servico_id`) REFERENCES `os_ordens` (`id`) ON DELETE RESTRICT,
  ADD CONSTRAINT `fk_os_itens_peca` FOREIGN KEY (`peca_id`) REFERENCES `est_pecas` (`id`) ON DELETE RESTRICT,
  ADD CONSTRAINT `fk_os_itens_prestador` FOREIGN KEY (`prestador_id`) REFERENCES `cad_prestadores` (`id`) ON DELETE RESTRICT;

--
-- Restrições para tabelas `os_observacoes`
--
ALTER TABLE `os_observacoes`
  ADD CONSTRAINT `fk_os_observacoes_ordem` FOREIGN KEY (`ordem_servico_id`) REFERENCES `os_ordens` (`id`) ON DELETE RESTRICT,
  ADD CONSTRAINT `fk_os_observacoes_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `seg_usuarios` (`id`) ON DELETE SET NULL;

--
-- Restrições para tabelas `os_ordens`
--
ALTER TABLE `os_ordens`
  ADD CONSTRAINT `fk_os_cliente` FOREIGN KEY (`cliente_id`) REFERENCES `cad_clientes` (`id`) ON DELETE RESTRICT,
  ADD CONSTRAINT `fk_os_veiculo` FOREIGN KEY (`veiculo_id`) REFERENCES `cad_veiculos` (`id`) ON DELETE SET NULL;

--
-- Restrições para tabelas `os_ordens_historico`
--
ALTER TABLE `os_ordens_historico`
  ADD CONSTRAINT `fk_os_hist_ordem` FOREIGN KEY (`ordem_servico_id`) REFERENCES `os_ordens` (`id`) ON DELETE RESTRICT,
  ADD CONSTRAINT `fk_os_hist_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `seg_usuarios` (`id`) ON DELETE SET NULL;

--
-- Restrições para tabelas `os_pagamentos`
--
ALTER TABLE `os_pagamentos`
  ADD CONSTRAINT `fk_os_pagamentos_ordem` FOREIGN KEY (`ordem_servico_id`) REFERENCES `os_ordens` (`id`) ON DELETE RESTRICT;

--
-- Restrições para tabelas `seg_audit_log`
--
ALTER TABLE `seg_audit_log`
  ADD CONSTRAINT `fk_seg_audit_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `seg_usuarios` (`id`) ON DELETE SET NULL;

--
-- Restrições para tabelas `seg_modulos`
--
ALTER TABLE `seg_modulos`
  ADD CONSTRAINT `fk_seg_modulo_pai` FOREIGN KEY (`modulo_pai_id`) REFERENCES `seg_modulos` (`id`) ON DELETE SET NULL;

--
-- Restrições para tabelas `seg_perfis_permissoes`
--
ALTER TABLE `seg_perfis_permissoes`
  ADD CONSTRAINT `fk_seg_perfil_perm_perfil` FOREIGN KEY (`perfil_id`) REFERENCES `seg_perfis` (`id`) ON DELETE RESTRICT,
  ADD CONSTRAINT `fk_seg_perfil_perm_permissao` FOREIGN KEY (`permissao_id`) REFERENCES `seg_permissoes` (`id`) ON DELETE RESTRICT;

--
-- Restrições para tabelas `seg_permissoes`
--
ALTER TABLE `seg_permissoes`
  ADD CONSTRAINT `fk_seg_permissao_modulo` FOREIGN KEY (`modulo_id`) REFERENCES `seg_modulos` (`id`) ON DELETE RESTRICT;

--
-- Restrições para tabelas `seg_refresh_tokens`
--
ALTER TABLE `seg_refresh_tokens`
  ADD CONSTRAINT `fk_seg_refresh_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `seg_usuarios` (`id`) ON DELETE RESTRICT;

--
-- Restrições para tabelas `seg_usuarios`
--
ALTER TABLE `seg_usuarios`
  ADD CONSTRAINT `fk_seg_usuario_criado_por` FOREIGN KEY (`criado_por`) REFERENCES `seg_usuarios` (`id`) ON DELETE SET NULL;

--
-- Restrições para tabelas `seg_usuarios_perfis`
--
ALTER TABLE `seg_usuarios_perfis`
  ADD CONSTRAINT `fk_seg_usuario_perfil_perfil` FOREIGN KEY (`perfil_id`) REFERENCES `seg_perfis` (`id`) ON DELETE RESTRICT,
  ADD CONSTRAINT `fk_seg_usuario_perfil_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `seg_usuarios` (`id`) ON DELETE RESTRICT;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
