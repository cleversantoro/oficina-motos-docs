Clever, olhando sua estrutura com uma visão de arquitetura de banco de dados MySQL, eu manteria a ideia de separar os dados comuns dos dados específicos de Pessoa Física (PF) e Pessoa Jurídica (PJ), mas faria algumas alterações importantes.

Sua estrutura atual não está necessariamente errada. Na verdade, ela utiliza um padrão conhecido de modelagem chamado **Table-per-Type (TPT)**, também chamado de especialização ou generalização.

O problema não é exatamente ter três tabelas. O problema está em como as responsabilidades estão distribuídas, na redundância de identificadores e na possibilidade de inconsistências entre elas.

Vou apresentar as alternativas e depois minha recomendação.

# **1. Análise da arquitetura atual**

Atualmente, você tem:

**cad_clientes**

Dados comuns:

- Nome
- NomeExibicao
- Documento
- Tipo
- Status
- Telefone
- Email

  **cad_clientes_pf**

  Pessoa Física
  - CPF
  - RG
  - Nascimento
  - Gênero
  - Estado civil
  - Profissão

  **cad_clientes_pj**

  Pessoa Jurídica
  - CNPJ
  - Razão social
  - Nome fantasia
  - Inscrições
  - Responsável

### **O que eu mudaria?**

| Problema                        | Consequência                                           |
| ------------------------------- | ------------------------------------------------------ |
| Documento e CPF/CNPJ duplicados | Possibilidade de divergência                           |
| Nome e Razão Social separados   | Dificuldade de padronização                            |
| Tipo como INT                   | Código sem semântica clara                             |
| Id nas três tabelas             | Identificadores desnecessários                         |
| Telefone e Email únicos         | Limitação para múltiplos contatos                      |
| Responsável como texto          | Não permite relacionamento com outra pessoa cadastrada |

Outro ponto importante: sua estrutura não apresenta as constraints de chave primária, chave estrangeira e unicidade. Elas são fundamentais para garantir a integridade dos dados.

# **2. Quais são as alternativas de arquitetura?**

Existem três abordagens principais.

| Modelo                            | Funcionamento                                 | Vantagem               | Desvantagem          |
| --------------------------------- | --------------------------------------------- | ---------------------- | -------------------- |
| **Single Table (TPH)**            | Tudo em uma tabela                            | Consultas simples      | Muitas colunas nulas |
| **Table-per-Type (TPT)**          | Uma tabela principal e tabelas especializadas | Boa normalização       | Necessita JOIN       |
| **Table-per-Concrete-Type (TPC)** | Uma tabela PF e outra PJ independentes        | Estrutura independente | Duplica dados comuns |

### **Alternativa A — TPH (uma única tabela)**

Tudo fica em `cad_clientes`, inclusive os dados específicos:

```
CREATE TABLE cad_clientes (
    Id BIGINT NOT NULL AUTO_INCREMENT,
    Codigo BIGINT NOT NULL,
    TipoPessoa TINYINT NOT NULL,

    Nome VARCHAR(180) NOT NULL,
    NomeExibicao VARCHAR(180) NULL,
    Documento VARCHAR(14) NOT NULL,

    DataNascimento DATE NULL,
    RG VARCHAR(20) NULL,
    Genero VARCHAR(30) NULL,
    EstadoCivil VARCHAR(20) NULL,
    Profissao VARCHAR(120) NULL,

    RazaoSocial VARCHAR(180) NULL,
    NomeFantasia VARCHAR(180) NULL,
    InscricaoEstadual VARCHAR(30) NULL,
    InscricaoMunicipal VARCHAR(30) NULL,

    PRIMARY KEY (Id),
    UNIQUE KEY UK_Cliente_Codigo (Codigo),
    UNIQUE KEY UK_Cliente_Documento (Documento)
);
```

Aqui, `TipoPessoa` determina quais colunas serão utilizadas.

**Minha avaliação:** funciona bem para sistemas pequenos, mas não é minha primeira escolha para um sistema que pretende crescer. Você terá várias colunas nulas e uma tabela com responsabilidades demais.

### **Alternativa B — TPT (tabela principal + especializações)**

É a abordagem que você já utiliza, mas com uma modelagem mais bem resolvida.

A tabela principal guarda os dados comuns, enquanto as tabelas especializadas guardam exclusivamente os dados específicos de cada tipo.

A principal mudança é eliminar a duplicidade de informações e utilizar o mesmo identificador como chave primária e estrangeira nas especializações.

### **Alternativa C — TPC (tabelas independentes)**

Você teria:

- `cad_clientes_pf`
- `cad_clientes_pj`

Cada uma contendo todos os dados necessários, inclusive telefone, email, status etc.

**Minha avaliação:** evitaria essa abordagem. Você duplicaria estruturas e dificultaria consultas que envolvem todos os clientes, independentemente do tipo.

# **3. Minha recomendação: TPT aprimorado**

Eu escolheria a alternativa B.

Mas faria algumas mudanças na arquitetura original:

1. Manteria uma tabela central `cad_clientes`.
2. Manteria as especializações PF e PJ.
3. Removeria os campos duplicados `Cpf` e `Cnpj`.
4. Manteria somente um campo `Documento` na tabela principal.
5. Removeria o `Id` independente das tabelas especializadas.
6. Utilizaria `Cliente_Id` como PK e FK simultaneamente.
7. Padronizaria os nomes das colunas.
8. Implementaria índices e constraints de integridade.

A estrutura ficaria assim:

**cad_clientes**

Tabela principal

PK: id

- id
- codigo
- tipo_pessoa
- nome
- nome_exibicao
- documento
- status
- vip
- observacoes
- telefone
- email
- created_at
- updated_at

**cad_clientes_pf**

PK/FK: cliente_id

- rg
- data_nascimento
- genero
- estado_civil
- profissao

1:1 com clientes

**cad_clientes_pj**

PK/FK: cliente_id

- razao_social
- nome_fantasia
- inscricao_estadual
- inscricao_municipal

1:1 com clientes

## **4. Implementação SQL sugerida**

Vou utilizar MySQL 8.0+, InnoDB, `utf8mb4` e nomenclatura `snake_case`.

### **4.1. Tabela principal — cad_clientes**

```
CREATE TABLE cad_clientes (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    codigo BIGINT UNSIGNED NOT NULL,

    tipo_pessoa TINYINT UNSIGNED NOT NULL
        COMMENT '1 = Pessoa Física; 2 = Pessoa Jurídica',

    nome VARCHAR(180) NOT NULL,
    nome_exibicao VARCHAR(180) DEFAULT NULL,

    documento VARCHAR(14) NOT NULL,

    status TINYINT UNSIGNED NOT NULL DEFAULT 1
        COMMENT '0 = Inativo; 1 = Ativo; 2 = Suspenso; 3 = Bloqueado',

    vip BOOLEAN NOT NULL DEFAULT FALSE,

    observacoes VARCHAR(500) DEFAULT NULL,

    origem_cadastro_id INT UNSIGNED DEFAULT NULL,
    origem_id BIGINT UNSIGNED DEFAULT NULL,

    telefone VARCHAR(20) DEFAULT NULL,
    email VARCHAR(160) DEFAULT NULL,

    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at DATETIME(6) DEFAULT NULL
        ON UPDATE CURRENT_TIMESTAMP(6),

    PRIMARY KEY (id),

    UNIQUE KEY uk_clientes_codigo (codigo),
    UNIQUE KEY uk_clientes_documento (documento),

    KEY idx_clientes_nome (nome),
    KEY idx_clientes_status (status),
    KEY idx_clientes_tipo_pessoa (tipo_pessoa),

    CONSTRAINT chk_clientes_tipo_pessoa
        CHECK (tipo_pessoa IN (1, 2)),

    CONSTRAINT chk_clientes_status
        CHECK (status IN (0, 1, 2, 3)

    )

) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;
```

**Observação:** o documento deve ser armazenado somente com números. Por exemplo:

- CPF: `12345678901`
- CNPJ: `12345678000199`

Isso facilita validações, pesquisas e comparações.

### **4.2. Especialização — Pessoa Física**

```
CREATE TABLE cad_clientes_pf (
    cliente_id BIGINT UNSIGNED NOT NULL,

    rg VARCHAR(20) DEFAULT NULL,
    data_nascimento DATE DEFAULT NULL,

    genero VARCHAR(30) DEFAULT NULL,
    estado_civil VARCHAR(20) DEFAULT NULL,
    profissao VARCHAR(120) DEFAULT NULL,

    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at DATETIME(6) DEFAULT NULL
        ON UPDATE CURRENT_TIMESTAMP(6),

    PRIMARY KEY (cliente_id),

    CONSTRAINT fk_clientes_pf_cliente
        FOREIGN KEY (cliente_id)
        REFERENCES cad_clientes (id)
        ON DELETE CASCADE
        ON UPDATE CASCADE

) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;
```

### **4.3. Especialização — Pessoa Jurídica**

```
CREATE TABLE cad_clientes_pj (
    cliente_id BIGINT UNSIGNED NOT NULL,

    razao_social VARCHAR(180) NOT NULL,
    nome_fantasia VARCHAR(180) DEFAULT NULL,

    inscricao_estadual VARCHAR(30) DEFAULT NULL,
    inscricao_municipal VARCHAR(30) DEFAULT NULL,

    responsavel_id BIGINT UNSIGNED DEFAULT NULL,

    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at DATETIME(6) DEFAULT NULL
        ON UPDATE CURRENT_TIMESTAMP(6),

    PRIMARY KEY (cliente_id),

    KEY idx_clientes_pj_razao_social (razao_social),

    CONSTRAINT fk_clientes_pj_cliente
        FOREIGN KEY (cliente_id)
        REFERENCES cad_clientes (id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_clientes_pj_responsavel
        FOREIGN KEY (responsavel_id)
        REFERENCES cad_clientes (id)
        ON DELETE SET NULL
        ON UPDATE CASCADE

) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;
```

Uma observação sobre `responsavel_id`: estou propondo um relacionamento com outro cadastro de cliente, em vez de armazenar o nome do responsável como texto. Assim, você pode relacionar uma empresa a uma pessoa física já cadastrada.

Se o responsável não precisar ser um cliente cadastrado, podemos criar uma estrutura específica de representantes posteriormente.

## **5. Algumas decisões importantes antes de fechar o modelo**

Existem quatro pontos que eu gostaria de chamar sua atenção.

### **5.1. Razão Social e Nome**

Na estrutura que propus, existe uma decisão de domínio que precisamos tomar.

Eu utilizaria:

| Campo           | Pessoa Física       | Pessoa Jurídica |
| --------------- | ------------------- | --------------- |
| `nome`          | Nome completo       | Razão social    |
| `nome_exibicao` | Nome de preferência | Nome fantasia   |
| `documento`     | CPF                 | CNPJ            |

Nesse caso, **não precisamos de&#x20;**`razao_social`**&#x20;na tabela PJ**, pois ela já está representada por `nome` na tabela principal.

Isso elimina mais uma duplicidade.

### **5.2. Integridade entre PF e PJ**

Existe um detalhe importante na implementação TPT.

A chave estrangeira garante que uma especialização tenha um cliente válido, mas não garante sozinha que:

- Um cliente do tipo PF tenha registro em `cad_clientes_pf`.
- Um cliente do tipo PJ tenha registro em `cad_clientes_pj`.
- Um cliente não tenha registros nas duas especializações simultaneamente.

Essa regra deve ser garantida pela camada de aplicação, dentro de uma transação, ou por mecanismos adicionais de banco de dados, como triggers.

Também recomendo validar o tamanho do documento de acordo com o tipo:

- PF: 11 dígitos.
- PJ: 14 dígitos.

### **5.3. Telefone e email**

Hoje você possui apenas um telefone e um email.

Pensando em evolução, eu consideraria futuramente:

- `cad_clientes_contatos`
- `cad_clientes_enderecos`

Assim, um cliente poderá ter vários telefones, emails e endereços, sem precisar adicionar colunas como `telefone_2`, `telefone_3` etc.

### **5.4. Uma decisão arquitetural ainda maior: Cliente ou Pessoa?**

Aqui existe uma questão de DDD que considero muito importante para seu sistema.

Imagine que uma mesma pessoa possa ser:

- Cliente da oficina.
- Fornecedor.
- Mecânico.
- Responsável por uma empresa.

Você cadastraria essa pessoa quatro vezes?

Eu evitaria isso.

Uma arquitetura mais preparada para crescimento seria:

**cad_pessoas**

Identidade e dados comuns de PF/PJ

**cad_pessoas_pf**

Dados específicos PF

**cad_pessoas_pj**

Dados específicos PJ

Relacionamentos com os papéis desempenhados

cad_clientes

cad_fornecedores

cad_mecanicos

Nesse cenário, `cad_clientes` deixaria de ser a tabela que representa a identidade da pessoa e passaria a representar o relacionamento comercial de uma pessoa com a oficina.

Isso é particularmente interessante porque você já possui cadastros de clientes, fornecedores e mecânicos.

# **6. Minha recomendação final**

Eu trabalharia com duas possibilidades:

| Critério                        | TPT com cad_clientes | TPT com cad_pessoas |
| ------------------------------- | -------------------- | ------------------- |
| Simplicidade inicial            | Excelente            | Boa                 |
| Reutilização de cadastros       | Limitada             | Excelente           |
| Evita duplicidade entre módulos | Parcialmente         | Sim                 |
| Crescimento do sistema          | Bom                  | Excelente           |
| Complexidade                    | Menor                | Um pouco maior      |

**Minha escolha seria&#x20;**`cad_pessoas`**&#x20;como entidade central.**

Não faria isso apenas por uma questão de normalização, mas porque uma pessoa pode desempenhar diferentes papéis dentro do negócio.

E uma recomendação: não transforme tudo em uma abstração genérica antes de existir necessidade. A arquitetura precisa resolver problemas reais, não criar complexidade antecipada.

## **7. Quero definir uma coisa antes de avançarmos**

**1. Qual arquitetura você prefere para o cadastro?**

**A — cad_clientes**

Manter a estrutura centralizada em clientes, com PF e PJ especializadas.

**B — cad_pessoas**

Criar uma entidade central de pessoas, reutilizada por clientes, fornecedores e mecânicos.

**2. Como pretende trabalhar com contatos?**

Um telefone e um email por enquanto.

Vários telefones, emails e endereços.

**3. Qual é o horizonte da arquitetura?**

Resolver somente o cadastro atual.

Preparar a estrutura para os próximos módulos do sistema.

Definir arquitetura

Com essas decisões, podemos montar um modelo definitivo, incluindo DER, relacionamentos, cardinalidades, constraints, índices e DDL completo, já pensando na integração com sua API .NET e no crescimento do sistema.

****************************************************************************************

Perfeito. Com essas decisões, eu seguiria com uma arquitetura que considero bastante adequada para o futuro da Oficina Motos: **Pessoa como entidade central, com especializações PF/PJ, papéis de negócio independentes e estruturas próprias para contatos e endereços.**

A ideia é resolver não apenas o problema atual das três tabelas de clientes, mas também evitar que, daqui a alguns meses, você tenha que refazer os cadastros de fornecedores, mecânicos e outros módulos.

Vou tratar isso como uma definição de arquitetura de dados, não apenas como uma alteração de DDL.

# **1. Arquitetura definitiva proposta**

O conceito principal será:

> Uma pessoa é uma entidade única no sistema. Ela pode ser física ou jurídica e pode desempenhar um ou vários papéis dentro da organização.

Por exemplo, imagine uma pessoa física chamada João da Silva:

- É cliente da oficina.
- Também é fornecedor de peças.
- É responsável por uma empresa cadastrada.
- Possui vários telefones, emails e endereços.

Na arquitetura antiga, você poderia acabar cadastrando João várias vezes.

Na nova arquitetura, João terá um único registro em `cad_pessoas`. Os demais módulos apenas estabelecerão relacionamentos com esse cadastro.

## **1.1. Visão geral dos módulos**

## **cad_pessoas**

**Entidade central**

Identidade, documento e informações comuns

**cad_pessoas_pf**

PF

Nascimento, RG, profissão, estado civil

**cad_pessoas_pj**

PJ

Inscrições e responsável legal

**Informações complementares**

**cad_pessoas_contatos**

Telefones, emails e outros contatos

**cad_pessoas_enderecos**

Residencial, comercial e cobrança

**Papéis desempenhados pela pessoa**

**Clientes**

**Fornecedores**

**Mecânicos**

## **1.2. Diagrama de relacionamentos**

Este é o modelo lógico que vamos implementar:

\#chatgpt-mermaid-\_r_2vo\_{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;fill:rgb(237, 237, 237);}@keyframes edge-animation-frame{from{stroke-dashoffset:0;}}@keyframes dash{to{stroke-dashoffset:0;}}#chatgpt-mermaid-\_r_2vo\_ .edge-animation-slow{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 50s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_2vo\_ .edge-animation-fast{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 20s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_2vo\_ .error-icon{fill:rgb(48, 48, 48);}#chatgpt-mermaid-\_r_2vo\_ .error-text{fill:rgb(237, 237, 237);stroke:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_2vo\_ .edge-thickness-normal{stroke-width:1px;}#chatgpt-mermaid-\_r_2vo\_ .edge-thickness-thick{stroke-width:3.5px;}#chatgpt-mermaid-\_r_2vo\_ .edge-pattern-solid{stroke-dasharray:0;}#chatgpt-mermaid-\_r_2vo\_ .edge-thickness-invisible{stroke-width:0;fill:none;}#chatgpt-mermaid-\_r_2vo\_ .edge-pattern-dashed{stroke-dasharray:3;}#chatgpt-mermaid-\_r_2vo\_ .edge-pattern-dotted{stroke-dasharray:2;}#chatgpt-mermaid-\_r_2vo\_ .marker{fill:rgb(175, 175, 175);stroke:rgb(175, 175, 175);}#chatgpt-mermaid-\_r_2vo\_ .marker.cross{stroke:rgb(175, 175, 175);}#chatgpt-mermaid-\_r_2vo\_ svg{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;}#chatgpt-mermaid-\_r_2vo\_ p{margin:0;}#chatgpt-mermaid-\_r_2vo\_ .entityBox{fill:rgb(19, 33, 54);stroke:rgb(31, 78, 148);}#chatgpt-mermaid-\_r_2vo\_ .relationshipLabelBox{fill:rgb(48, 48, 48);opacity:0.7;background-color:rgb(48, 48, 48);}#chatgpt-mermaid-\_r_2vo\_ .relationshipLabelBox rect{opacity:0.5;}#chatgpt-mermaid-\_r_2vo\_ .labelBkg{background-color:rgba(48, 48, 48, 0.5);}#chatgpt-mermaid-\_r_2vo\_ .edgeLabel{background-color:rgb(14, 14, 14);}#chatgpt-mermaid-\_r_2vo\_ .edgeLabel .label rect{fill:rgb(14, 14, 14);}#chatgpt-mermaid-\_r_2vo\_ .edgeLabel .label text{fill:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_2vo\_ .edgeLabel .label{fill:rgb(31, 78, 148);font-size:14px;}#chatgpt-mermaid-\_r_2vo\_ .label{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";color:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_2vo\_ .edge-pattern-dashed{stroke-dasharray:8,8;}#chatgpt-mermaid-\_r_2vo\_ .node rect,#chatgpt-mermaid-\_r_2vo\_ .node circle,#chatgpt-mermaid-\_r_2vo\_ .node ellipse,#chatgpt-mermaid-\_r_2vo\_ .node polygon{fill:rgb(19, 33, 54);stroke:rgb(31, 78, 148);stroke-width:1px;}#chatgpt-mermaid-\_r_2vo\_ .relationshipLine{stroke:rgb(175, 175, 175);stroke-width:1px;fill:none;}#chatgpt-mermaid-\_r_2vo\_ .marker{fill:none!important;stroke:rgb(175, 175, 175)!important;stroke-width:1;}#chatgpt-mermaid-\_r_2vo\_ [data-look=neo].labelBkg{background-color:rgba(48, 48, 48, 0.5);}#chatgpt-mermaid-\_r_2vo\_ .node .neo-node{stroke:rgb(31, 78, 148);}#chatgpt-mermaid-\_r_2vo\_ [data-look="neo"].node rect,#chatgpt-mermaid-\_r_2vo\_ [data-look="neo"].cluster rect,#chatgpt-mermaid-\_r_2vo\_ [data-look="neo"].node polygon{stroke:url(#chatgpt-mermaid-\_r_2vo\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_2vo\_ [data-look="neo"].swimlane.cluster rect{filter:none;}#chatgpt-mermaid-\_r_2vo\_ [data-look="neo"].node path{stroke:url(#chatgpt-mermaid-\_r_2vo\_-gradient);stroke-width:1px;}#chatgpt-mermaid-\_r_2vo\_ [data-look="neo"].node .outer-path{filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_2vo\_ [data-look="neo"].node .neo-line path{stroke:rgb(31, 78, 148);filter:none;}#chatgpt-mermaid-\_r_2vo\_ [data-look="neo"].node circle{stroke:url(#chatgpt-mermaid-\_r_2vo\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_2vo\_ [data-look="neo"].node circle .state-start{fill:#000000;}#chatgpt-mermaid-\_r_2vo\_ [data-look="neo"].icon-shape .icon{fill:url(#chatgpt-mermaid-\_r_2vo\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_2vo\_ [data-look="neo"].icon-shape .icon-neo path{stroke:url(#chatgpt-mermaid-\_r_2vo\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_2vo\_ :root{--mermaid-font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";}CAD_PESSOASbigintidPKtinyinttipo_pessoavarcharnomevarcharnome_exibicaovarchardocumentoUKCAD_PESSOAS_PFbigintpessoa_idPK,FKvarcharrgdatedata_nascimentovarchargenerovarcharestado_civilvarcharprofissaoCAD_PESSOAS_PJbigintpessoa_idPK,FKvarcharinscricao_estadualvarcharinscricao_municipalbigintresponsavel_pessoa_idFKCAD_PESSOAS_CONTATOSbigintidPKbigintpessoa_idFKinttipo_contato_idFKvarcharvalorbooleanprincipalCAD_PESSOAS_ENDERECOSbigintidPKbigintpessoa_idFKinttipo_endereco_idFKvarcharcepvarcharlogradourovarcharcidadevarcharufbooleanprincipalCAD_CLIENTESbigintidPKbigintpessoa_idFKbigintcodigoUKtinyintstatusbooleanvipCAD_FORNECEDORESbigintidPKbigintpessoa_idFKbigintcodigoUKtinyintstatusCAD_MECANICOSbigintidPKbigintpessoa_idFKbigintcodigoUKtinyintstatusCAD_TIPOS_CONTATOCAD_TIPOS_ENDERECOCAD_ORIGENS_CADASTROespecializaespecializapossuipossuidesempenhadesempenhadesempenharesponsavel_porclassificaclassificaorigemorigem

**Importante:** os relacionamentos entre `cad_pessoas` e os papéis são 1:0..1. Uma pessoa pode não ter nenhum desses papéis ou ter vários deles simultaneamente.

# **2. Decisões de modelagem**

Antes do SQL, vale estabelecer algumas regras para não deixar ambiguidades no modelo.

| Elemento            | Decisão                     |
| ------------------- | --------------------------- |
| Identidade          | `cad_pessoas`               |
| Pessoa Física       | `cad_pessoas_pf`            |
| Pessoa Jurídica     | `cad_pessoas_pj`            |
| CPF/CNPJ            | Campo único `documento`     |
| Nome PF             | Nome completo               |
| Nome PJ             | Razão social                |
| Nome de exibição PF | Nome preferencial ou social |
| Nome de exibição PJ | Nome fantasia               |
| Contatos            | Vários registros por pessoa |
| Endereços           | Vários registros por pessoa |
| Cliente             | Papel independente          |
| Fornecedor          | Papel independente          |
| Mecânico            | Papel independente          |

### **Uma decisão importante sobre os documentos**

Não teremos:

- `cad_pessoas_pf.cpf`
- `cad_pessoas_pj.cnpj`
- `cad_pessoas.documento`

Teremos somente:

`cad_pessoas.documento`

A aplicação será responsável por validar CPF ou CNPJ conforme `tipo_pessoa`.

O documento será armazenado sem pontuação.

### **Uma decisão importante sobre os status**

Eu não colocaria o status comercial diretamente em `cad_pessoas`.

Por quê?

Uma pessoa pode estar ativa como fornecedor, mas bloqueada como cliente.

Portanto:

- Status da identidade: `cad_pessoas`.
- Status de cliente: `cad_clientes`.
- Status de fornecedor: `cad_fornecedores`.
- Status de mecânico: `cad_mecanicos`.

Cada papel possui seu próprio ciclo de vida.

# **3. DDL completo — MySQL 8.0+**

A implementação abaixo utiliza:

- InnoDB.
- UTF8MB4.
- Chaves primárias e estrangeiras.
- Índices.
- Constraints.
- Campos de auditoria.
- Identificadores `BIGINT UNSIGNED`.
- Nomenclatura `snake_case`.
- Relacionamentos com exclusão controlada.

Recomendo MySQL 8.0.16 ou superior para que as constraints `CHECK` sejam efetivamente aplicadas.

## **3.1. Tabelas auxiliares**

Vamos começar pelas tabelas de classificação.

Elas evitam espalhar números mágicos pelo sistema e facilitam a inclusão de novos tipos no futuro.

### **Tipos de contato**

```
CREATE TABLE cad_tipos_contato (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    codigo VARCHAR(30) NOT NULL,
    descricao VARCHAR(80) NOT NULL,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,

    PRIMARY KEY (id),
    UNIQUE KEY uk_tipos_contato_codigo (codigo)

) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;


INSERT INTO cad_tipos_contato (codigo, descricao) VALUES
('TELEFONE', 'Telefone'),
('CELULAR', 'Celular'),
('EMAIL', 'Email'),
('WHATSAPP', 'WhatsApp'),
('WEBSITE', 'Website');
```

Uma observação: se um número de celular também possuir WhatsApp, você pode cadastrá-lo como `CELULAR` e marcar `possui_whatsapp = TRUE`. Não é necessário duplicar o número.

### **Tipos de endereço**

```
CREATE TABLE cad_tipos_endereco (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    codigo VARCHAR(30) NOT NULL,
    descricao VARCHAR(80) NOT NULL,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,

    PRIMARY KEY (id),
    UNIQUE KEY uk_tipos_endereco_codigo (codigo)

) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;


INSERT INTO cad_tipos_endereco (codigo, descricao) VALUES
('RESIDENCIAL', 'Residencial'),
('COMERCIAL', 'Comercial'),
('COBRANCA', 'Cobrança'),
('ENTREGA', 'Entrega'),
('OUTRO', 'Outro');
```

### **Origens de cadastro**

A sua estrutura original possuía `OrigemCadastroId`. Vamos preservar essa funcionalidade, mas com integridade referencial.

```
CREATE TABLE cad_origens_cadastro (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    codigo VARCHAR(30) NOT NULL,
    descricao VARCHAR(100) NOT NULL,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,

    PRIMARY KEY (id),
    UNIQUE KEY uk_origens_cadastro_codigo (codigo)

) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;


INSERT INTO cad_origens_cadastro (codigo, descricao) VALUES
('MANUAL', 'Cadastro manual'),
('SITE', 'Website'),
('INDICACAO', 'Indicação'),
('IMPORTACAO', 'Importação'),
('INTEGRACAO', 'Integração');
```

## **3.2. Entidade central — cad_pessoas**

Esta é a tabela mais importante da arquitetura.

Ela representa a identidade da pessoa dentro do sistema.

```
CREATE TABLE cad_pessoas (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,

    tipo_pessoa TINYINT UNSIGNED NOT NULL
        COMMENT '1 = Pessoa Física; 2 = Pessoa Jurídica',

    nome VARCHAR(180) NOT NULL,
    nome_exibicao VARCHAR(180) DEFAULT NULL,

    documento VARCHAR(14) NOT NULL,

    ativo BOOLEAN NOT NULL DEFAULT TRUE,

    observacoes VARCHAR(500) DEFAULT NULL,

    created_at DATETIME(6) NOT NULL
        DEFAULT CURRENT_TIMESTAMP(6),

    updated_at DATETIME(6) DEFAULT NULL
        ON UPDATE CURRENT_TIMESTAMP(6),

    PRIMARY KEY (id),

    UNIQUE KEY uk_pessoas_documento (documento),

    KEY idx_pessoas_nome (nome),
    KEY idx_pessoas_nome_exibicao (nome_exibicao),
    KEY idx_pessoas_tipo (tipo_pessoa),
    KEY idx_pessoas_ativo (ativo),

    CONSTRAINT chk_pessoas_tipo
        CHECK (tipo_pessoa IN (1, 2)),

    CONSTRAINT chk_pessoas_documento
        CHECK (
            (tipo_pessoa = 1 AND CHAR_LENGTH(documento) = 11)
            OR
            (tipo_pessoa = 2 AND CHAR_LENGTH(documento) = 14)
        )

) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;
```

**Por que não temos&#x20;**`codigo`**&#x20;nessa tabela?**

Porque o código comercial pertence ao papel desempenhado pela pessoa.

Uma pessoa pode ter:

- Código de cliente: 1001.
- Código de fornecedor: 5001.
- Código de mecânico: 2001.

São identificadores independentes.

O `id` é a identidade técnica da pessoa. Os códigos são identificadores de negócio de cada módulo.

## **3.3. Especialização — Pessoa Física**

```
CREATE TABLE cad_pessoas_pf (
    pessoa_id BIGINT UNSIGNED NOT NULL,

    rg VARCHAR(20) DEFAULT NULL,

    data_nascimento DATE DEFAULT NULL,

    genero VARCHAR(30) DEFAULT NULL,

    estado_civil VARCHAR(30) DEFAULT NULL,

    profissao VARCHAR(120) DEFAULT NULL,

    created_at DATETIME(6) NOT NULL
        DEFAULT CURRENT_TIMESTAMP(6),

    updated_at DATETIME(6) DEFAULT NULL
        ON UPDATE CURRENT_TIMESTAMP(6),

    PRIMARY KEY (pessoa_id),

    CONSTRAINT fk_pessoas_pf_pessoa
        FOREIGN KEY (pessoa_id)
        REFERENCES cad_pessoas (id)
        ON DELETE CASCADE
        ON UPDATE CASCADE

) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;
```

Observe que `pessoa_id` é simultaneamente:

- Chave primária.
- Chave estrangeira.

Isso garante a relação de um para um entre pessoa e especialização.

Não existe necessidade de criar outro `id`.

## **3.4. Especialização — Pessoa Jurídica**

```
CREATE TABLE cad_pessoas_pj (
    pessoa_id BIGINT UNSIGNED NOT NULL,

    inscricao_estadual VARCHAR(30) DEFAULT NULL,

    inscricao_municipal VARCHAR(30) DEFAULT NULL,

    responsavel_pessoa_id BIGINT UNSIGNED DEFAULT NULL,

    created_at DATETIME(6) NOT NULL
        DEFAULT CURRENT_TIMESTAMP(6),

    updated_at DATETIME(6) DEFAULT NULL
        ON UPDATE CURRENT_TIMESTAMP(6),

    PRIMARY KEY (pessoa_id),

    KEY idx_pessoas_pj_responsavel (responsavel_pessoa_id),

    CONSTRAINT fk_pessoas_pj_pessoa
        FOREIGN KEY (pessoa_id)
        REFERENCES cad_pessoas (id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_pessoas_pj_responsavel
        FOREIGN KEY (responsavel_pessoa_id)
        REFERENCES cad_pessoas (id)
        ON DELETE SET NULL
        ON UPDATE CASCADE,

    CONSTRAINT chk_pessoas_pj_responsavel
        CHECK (
            responsavel_pessoa_id IS NULL
            OR responsavel_pessoa_id <> pessoa_id
        )

) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;
```

Aqui temos uma mudança interessante.

O responsável pela empresa é uma pessoa já cadastrada no sistema.

Assim, não precisamos armazenar novamente:

- Nome do responsável.
- CPF do responsável.
- Telefone do responsável.
- Email do responsável.

Tudo isso pode ser recuperado pelo relacionamento com `cad_pessoas`.

A aplicação deverá garantir que esse responsável seja uma Pessoa Física.

## **3.5. Contatos — cad_pessoas_contatos**

Agora chegamos a uma das mudanças mais importantes.

Em vez de armazenar telefone e email diretamente na tabela principal, teremos uma tabela independente.

Uma pessoa poderá ter quantos contatos forem necessários.

```
CREATE TABLE cad_pessoas_contatos (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,

    pessoa_id BIGINT UNSIGNED NOT NULL,

    tipo_contato_id INT UNSIGNED NOT NULL,

    descricao VARCHAR(80) DEFAULT NULL,

    valor VARCHAR(255) NOT NULL,

    possui_whatsapp BOOLEAN NOT NULL DEFAULT FALSE,

    principal BOOLEAN NOT NULL DEFAULT FALSE,

    ativo BOOLEAN NOT NULL DEFAULT TRUE,

    observacoes VARCHAR(255) DEFAULT NULL,

    pessoa_id_principal BIGINT UNSIGNED
        GENERATED ALWAYS AS (
            CASE
                WHEN principal = TRUE THEN pessoa_id
                ELSE NULL
            END
        ) STORED,

    created_at DATETIME(6) NOT NULL
        DEFAULT CURRENT_TIMESTAMP(6),

    updated_at DATETIME(6) DEFAULT NULL
        ON UPDATE CURRENT_TIMESTAMP(6),

    PRIMARY KEY (id),

    KEY idx_pessoas_contatos_pessoa (pessoa_id),

    KEY idx_pessoas_contatos_tipo (tipo_contato_id),

    UNIQUE KEY uk_contato_principal (
        pessoa_id_principal,
        tipo_contato_id
    ),

    CONSTRAINT fk_pessoas_contatos_pessoa
        FOREIGN KEY (pessoa_id)
        REFERENCES cad_pessoas (id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_pessoas_contatos_tipo
        FOREIGN KEY (tipo_contato_id)
        REFERENCES cad_tipos_contato (id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE

) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;
```

### **Uma solução interessante implementada aqui**

Observe este campo:

```
pessoa_id_principal BIGINT UNSIGNED
GENERATED ALWAYS AS (
    CASE
        WHEN principal = TRUE THEN pessoa_id
        ELSE NULL
    END
) STORED
```

Ele permite utilizar um índice único para garantir que uma pessoa tenha somente um contato principal por tipo.

Exemplo:

| Pessoa | Tipo    | Contato                  | Principal |
| ------ | ------- | ------------------------ | --------- |
| João   | Celular | 11999990000              | Sim       |
| João   | Celular | 11888880000              | Não       |
| João   | Email   | joao\@email.com          | Sim       |
| João   | Email   | joao.trabalho\@email.com | Não       |

É possível ter um celular principal e um email principal, mas não dois celulares principais.

Essa é uma forma de resolver uma limitação do MySQL em relação a índices únicos condicionais.

**Observação:** a constraint não impede que um contato inativo seja marcado como principal. Essa regra deverá ser controlada pela aplicação ou por trigger.

## **3.6. Endereços — cad_pessoas_enderecos**

A mesma filosofia será aplicada aos endereços.

Uma pessoa pode ter:

- Endereço residencial.
- Endereço comercial.
- Endereço de cobrança.
- Endereço de entrega.
- Outros endereços.

```
CREATE TABLE cad_pessoas_enderecos (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,

    pessoa_id BIGINT UNSIGNED NOT NULL,

    tipo_endereco_id INT UNSIGNED NOT NULL,

    descricao VARCHAR(80) DEFAULT NULL,

    cep VARCHAR(8) NOT NULL,

    logradouro VARCHAR(180) NOT NULL,

    numero VARCHAR(20) DEFAULT NULL,

    complemento VARCHAR(120) DEFAULT NULL,

    bairro VARCHAR(100) DEFAULT NULL,

    cidade VARCHAR(120) NOT NULL,

    uf CHAR(2) NOT NULL,

    pais CHAR(2) NOT NULL DEFAULT 'BR',

    ponto_referencia VARCHAR(180) DEFAULT NULL,

    principal BOOLEAN NOT NULL DEFAULT FALSE,

    ativo BOOLEAN NOT NULL DEFAULT TRUE,

    pessoa_id_principal BIGINT UNSIGNED
        GENERATED ALWAYS AS (
            CASE
                WHEN principal = TRUE THEN pessoa_id
                ELSE NULL
            END
        ) STORED,

    created_at DATETIME(6) NOT NULL
        DEFAULT CURRENT_TIMESTAMP(6),

    updated_at DATETIME(6) DEFAULT NULL
        ON UPDATE CURRENT_TIMESTAMP(6),

    PRIMARY KEY (id),

    KEY idx_pessoas_enderecos_pessoa (pessoa_id),

    KEY idx_pessoas_enderecos_tipo (tipo_endereco_id),

    KEY idx_pessoas_enderecos_cep (cep),

    KEY idx_pessoas_enderecos_cidade_uf (cidade, uf),

    UNIQUE KEY uk_endereco_principal (
        pessoa_id_principal,
        tipo_endereco_id
    ),

    CONSTRAINT fk_pessoas_enderecos_pessoa
        FOREIGN KEY (pessoa_id)
        REFERENCES cad_pessoas (id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_pessoas_enderecos_tipo
        FOREIGN KEY (tipo_endereco_id)
        REFERENCES cad_tipos_endereco (id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT chk_pessoas_enderecos_uf
        CHECK (CHAR_LENGTH(uf) = 2),

    CONSTRAINT chk_pessoas_enderecos_cep
        CHECK (CHAR_LENGTH(cep) = 8)

) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;
```

Aqui também temos a garantia de somente um endereço principal por tipo para cada pessoa.

Por exemplo, uma pessoa pode ter um endereço residencial principal e um endereço comercial principal.

# **4. Papéis de negócio**

Agora vamos trabalhar com os módulos que utilizam a entidade central.

Uma decisão importante: as tabelas de clientes, fornecedores e mecânicos não repetirão nome, CPF, CNPJ, telefone ou email.

Elas armazenarão somente informações referentes ao papel desempenhado pela pessoa.

## **4.1. Clientes — cad_clientes**

```
CREATE TABLE cad_clientes (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,

    pessoa_id BIGINT UNSIGNED NOT NULL,

    codigo BIGINT UNSIGNED NOT NULL,

    status TINYINT UNSIGNED NOT NULL DEFAULT 1
        COMMENT '0 = Inativo; 1 = Ativo; 2 = Suspenso; 3 = Bloqueado',

    vip BOOLEAN NOT NULL DEFAULT FALSE,

    observacoes VARCHAR(500) DEFAULT NULL,

    origem_cadastro_id INT UNSIGNED DEFAULT NULL,

    origem_id BIGINT UNSIGNED DEFAULT NULL,

    created_at DATETIME(6) NOT NULL
        DEFAULT CURRENT_TIMESTAMP(6),

    updated_at DATETIME(6) DEFAULT NULL
        ON UPDATE CURRENT_TIMESTAMP(6),

    PRIMARY KEY (id),

    UNIQUE KEY uk_clientes_pessoa (pessoa_id),

    UNIQUE KEY uk_clientes_codigo (codigo),

    KEY idx_clientes_status (status),

    KEY idx_clientes_vip (vip),

    CONSTRAINT fk_clientes_pessoa
        FOREIGN KEY (pessoa_id)
        REFERENCES cad_pessoas (id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_clientes_origem
        FOREIGN KEY (origem_cadastro_id)
        REFERENCES cad_origens_cadastro (id)
        ON DELETE SET NULL
        ON UPDATE CASCADE,

    CONSTRAINT chk_clientes_status
        CHECK (status IN (0, 1, 2, 3))

) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;
```

Observe que mantive `origem_id` como campo livre, porque sua finalidade original não está especificada.

Se ele representa um relacionamento com outra tabela, o ideal é posteriormente substituir esse campo por uma FK com nome explícito.

## **4.2. Fornecedores — cad_fornecedores**

```
CREATE TABLE cad_fornecedores (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,

    pessoa_id BIGINT UNSIGNED NOT NULL,

    codigo BIGINT UNSIGNED NOT NULL,

    status TINYINT UNSIGNED NOT NULL DEFAULT 1
        COMMENT '0 = Inativo; 1 = Ativo; 2 = Suspenso; 3 = Bloqueado',

    observacoes VARCHAR(500) DEFAULT NULL,

    origem_cadastro_id INT UNSIGNED DEFAULT NULL,

    created_at DATETIME(6) NOT NULL
        DEFAULT CURRENT_TIMESTAMP(6),

    updated_at DATETIME(6) DEFAULT NULL
        ON UPDATE CURRENT_TIMESTAMP(6),

    PRIMARY KEY (id),

    UNIQUE KEY uk_fornecedores_pessoa (pessoa_id),

    UNIQUE KEY uk_fornecedores_codigo (codigo),

    KEY idx_fornecedores_status (status),

    CONSTRAINT fk_fornecedores_pessoa
        FOREIGN KEY (pessoa_id)
        REFERENCES cad_pessoas (id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_fornecedores_origem
        FOREIGN KEY (origem_cadastro_id)
        REFERENCES cad_origens_cadastro (id)
        ON DELETE SET NULL
        ON UPDATE CASCADE,

    CONSTRAINT chk_fornecedores_status
        CHECK (status IN (0, 1, 2, 3))

) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;
```

## **4.3. Mecânicos — cad_mecanicos**

No caso dos mecânicos, existe uma particularidade: normalmente o mecânico é uma pessoa física.

Portanto, a aplicação deverá validar essa condição antes de permitir sua inclusão.

```
CREATE TABLE cad_mecanicos (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,

    pessoa_id BIGINT UNSIGNED NOT NULL,

    codigo BIGINT UNSIGNED NOT NULL,

    status TINYINT UNSIGNED NOT NULL DEFAULT 1
        COMMENT '0 = Inativo; 1 = Ativo; 2 = Afastado; 3 = Desligado',

    data_admissao DATE DEFAULT NULL,

    data_desligamento DATE DEFAULT NULL,

    especialidade VARCHAR(120) DEFAULT NULL,

    observacoes VARCHAR(500) DEFAULT NULL,

    created_at DATETIME(6) NOT NULL
        DEFAULT CURRENT_TIMESTAMP(6),

    updated_at DATETIME(6) DEFAULT NULL
        ON UPDATE CURRENT_TIMESTAMP(6),

    PRIMARY KEY (id),

    UNIQUE KEY uk_mecanicos_pessoa (pessoa_id),

    UNIQUE KEY uk_mecanicos_codigo (codigo),

    KEY idx_mecanicos_status (status),

    CONSTRAINT fk_mecanicos_pessoa
        FOREIGN KEY (pessoa_id)
        REFERENCES cad_pessoas (id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT chk_mecanicos_status
        CHECK (status IN (0, 1, 2, 3)),

    CONSTRAINT chk_mecanicos_datas
        CHECK (
            data_desligamento IS NULL
            OR data_admissao IS NULL
            OR data_desligamento >= data_admissao
        )

) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;
```

Observe que agora os dados pessoais do mecânico também ficam centralizados em `cad_pessoas`.

Se futuramente ele também for cliente da oficina, não precisaremos cadastrá-lo novamente.

# **5. Regras de integridade que precisam ser protegidas**

Até aqui temos uma estrutura normalizada, mas existe uma questão que merece atenção.

Uma FK garante que a pessoa exista. Entretanto, ela não garante que a especialização corresponda ao tipo de pessoa.

Por exemplo, sem validação adicional, seria possível inserir uma pessoa jurídica em `cad_pessoas_pf`.

Minha recomendação é dividir essas responsabilidades:

| Regra                                                   | Onde garantir        |
| ------------------------------------------------------- | -------------------- |
| CPF ou CNPJ válido                                      | API .NET             |
| Documento único                                         | MySQL                |
| PF somente com especialização PF                        | API .NET + transação |
| PJ somente com especialização PJ                        | API .NET + transação |
| Mecânico obrigatoriamente PF                            | API .NET             |
| Cliente, fornecedor e mecânico sem duplicidade de papel | MySQL                |
| Somente um contato principal por tipo                   | MySQL                |
| Somente um endereço principal por tipo                  | MySQL                |

As regras mais importantes de consistência devem ser executadas na camada de aplicação, utilizando transações.

Também podemos acrescentar triggers para proteger o banco contra gravações incorretas feitas por outros sistemas ou scripts.

## **5.1. Triggers para impedir especializações incorretas**

```
DELIMITER $$

CREATE TRIGGER trg_pessoas_pf_before_insert
BEFORE INSERT ON cad_pessoas_pf
FOR EACH ROW
BEGIN
    DECLARE v_tipo TINYINT UNSIGNED;

    SELECT tipo_pessoa
      INTO v_tipo
      FROM cad_pessoas
     WHERE id = NEW.pessoa_id;

    IF v_tipo <> 1 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT =
                'A especializacao PF exige uma pessoa fisica.';
    END IF;

    IF EXISTS (
        SELECT 1
          FROM cad_pessoas_pj
         WHERE pessoa_id = NEW.pessoa_id
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT =
                'A pessoa ja possui especializacao PJ.';
    END IF;
END$$


CREATE TRIGGER trg_pessoas_pj_before_insert
BEFORE INSERT ON cad_pessoas_pj
FOR EACH ROW
BEGIN
    DECLARE v_tipo TINYINT UNSIGNED;

    SELECT tipo_pessoa
      INTO v_tipo
      FROM cad_pessoas
     WHERE id = NEW.pessoa_id;

    IF v_tipo <> 2 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT =
                'A especializacao PJ exige uma pessoa juridica.';
    END IF;

    IF EXISTS (
        SELECT 1
          FROM cad_pessoas_pf
         WHERE pessoa_id = NEW.pessoa_id
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT =
                'A pessoa ja possui especializacao PF.';
    END IF;
END$$

DELIMITER ;
```

Essas triggers impedem a inclusão de uma especialização incompatível ou duplicada.

Também recomendo impedir a alteração de `tipo_pessoa` depois que a pessoa já possuir uma especialização. A mudança de PF para PJ não deve ser uma simples atualização de coluna: ela exige um processo de conversão controlado.

Uma ressalva: as triggers acima protegem a inclusão. Se houver necessidade de atualizar ou converter registros, também será necessário tratar as operações de `UPDATE` e exclusão das especializações.

**Minha recomendação:** no sistema .NET, não disponibilize alteração direta do tipo de pessoa. Trate isso como uma operação administrativa específica.

# **6. Exemplos práticos de utilização**

Agora vamos verificar como essa arquitetura funciona no dia a dia.

## **6.1. Cadastrando uma Pessoa Física que também é cliente**

Tudo deve ocorrer dentro de uma única transação.

```
START TRANSACTION;

-- 1. Criar a pessoa
INSERT INTO cad_pessoas (
    tipo_pessoa,
    nome,
    nome_exibicao,
    documento
)
VALUES (
    1,
    'Joao da Silva',
    'Joao',
    '12345678901'
);

SET @pessoa_id = LAST_INSERT_ID();

-- 2. Criar a especializacao PF
INSERT INTO cad_pessoas_pf (
    pessoa_id,
    rg,
    data_nascimento,
    profissao
)
VALUES (
    @pessoa_id,
    '123456789',
    '1990-05-15',
    'Mecanico'
);

-- 3. Criar o papel de cliente
INSERT INTO cad_clientes (
    pessoa_id,
    codigo,
    status,
    vip,
    origem_cadastro_id
)
VALUES (
    @pessoa_id,
    1001,
    1,
    FALSE,
    1
);

-- 4. Cadastrar telefone
INSERT INTO cad_pessoas_contatos (
    pessoa_id,
    tipo_contato_id,
    descricao,
    valor,
    possui_whatsapp,
    principal
)
VALUES (
    @pessoa_id,
    2,
    'Celular pessoal',
    '11999990000',
    TRUE,
    TRUE
);

-- 5. Cadastrar email
INSERT INTO cad_pessoas_contatos (
    pessoa_id,
    tipo_contato_id,
    descricao,
    valor,
    principal
)
VALUES (
    @pessoa_id,
    3,
    'Email pessoal',
    'joao@email.com',
    TRUE
);

COMMIT;
```

Os IDs dos tipos de contato acima correspondem à ordem dos registros inseridos na tabela auxiliar, em um banco recém-criado. Em produção, recomendo buscar os IDs pelo campo `codigo`, em vez de assumir valores numéricos fixos.

## **6.2. Cadastrando uma Pessoa Jurídica**

```
START TRANSACTION;

INSERT INTO cad_pessoas (
    tipo_pessoa,
    nome,
    nome_exibicao,
    documento
)
VALUES (
    2,
    'Oficina Exemplo LTDA',
    'Oficina Exemplo',
    '12345678000199'
);

SET @empresa_id = LAST_INSERT_ID();

INSERT INTO cad_pessoas_pj (
    pessoa_id,
    inscricao_estadual,
    inscricao_municipal,
    responsavel_pessoa_id
)
VALUES (
    @empresa_id,
    '123456789',
    '987654',
    1
);

INSERT INTO cad_clientes (
    pessoa_id,
    codigo,
    status
)
VALUES (
    @empresa_id,
    1002,
    1
);

COMMIT;
```

Nesse exemplo, `responsavel_pessoa_id = 1` pressupõe que já exista uma pessoa cadastrada com esse identificador.

## **6.3. Consultando clientes com seus dados completos**

Uma das grandes vantagens dessa estrutura é poder montar consultas específicas conforme a necessidade.

```
SELECT
    c.id AS cliente_id,
    c.codigo,

    p.id AS pessoa_id,
    p.tipo_pessoa,
    p.nome,
    p.nome_exibicao,
    p.documento,

    c.status,
    c.vip,

    pf.data_nascimento,
    pf.profissao,

    pj.inscricao_estadual,
    pj.inscricao_municipal,

    pj.responsavel_pessoa_id

FROM cad_clientes c

INNER JOIN cad_pessoas p
    ON p.id = c.pessoa_id

LEFT JOIN cad_pessoas_pf pf
    ON pf.pessoa_id = p.id

LEFT JOIN cad_pessoas_pj pj
    ON pj.pessoa_id = p.id

WHERE c.id = 1;
```

O resultado traz os dados comuns e os dados específicos, sem duplicar informações.

## **6.4. Consultando os contatos de uma pessoa**

```
SELECT
    pc.id,
    tc.codigo AS tipo_contato,
    pc.descricao,
    pc.valor,
    pc.possui_whatsapp,
    pc.principal

FROM cad_pessoas_contatos pc

INNER JOIN cad_tipos_contato tc
    ON tc.id = pc.tipo_contato_id

WHERE pc.pessoa_id = 1
  AND pc.ativo = TRUE

ORDER BY
    pc.principal DESC,
    tc.descricao;
```

## **6.5. Consultando os endereços**

```
SELECT
    pe.id,
    te.codigo AS tipo_endereco,
    pe.cep,
    pe.logradouro,
    pe.numero,
    pe.complemento,
    pe.bairro,
    pe.cidade,
    pe.uf,
    pe.principal

FROM cad_pessoas_enderecos pe

INNER JOIN cad_tipos_endereco te
    ON te.id = pe.tipo_endereco_id

WHERE pe.pessoa_id = 1
  AND pe.ativo = TRUE

ORDER BY
    pe.principal DESC,
    te.descricao;
```

# **7. Cuidados importantes para a implementação**

Antes de considerar esse modelo fechado, existem algumas recomendações que eu adotaria.

### **7.1. Não utilizar IDs fixos das tabelas auxiliares**

Nos exemplos anteriores, utilizei IDs numéricos para facilitar a leitura.

Na aplicação real, prefira consultar pelo código:

```
SELECT id
FROM cad_tipos_contato
WHERE codigo = 'CELULAR';
```

Assim, você não fica dependente da sequência de AUTO_INCREMENT.

Também ajustaria os registros iniciais de contatos para utilizar `TELEFONE`, `CELULAR`, `EMAIL` e `WEBSITE`. O WhatsApp será identificado pela coluna `possui_whatsapp`, evitando a duplicação de classificação.

### **7.2. Validação de CPF e CNPJ**

O MySQL consegue garantir tamanho e unicidade, mas não deve ser considerado responsável pela validação completa dos documentos.

Na API .NET, implemente:

- Validação matemática do CPF.
- Validação matemática do CNPJ.
- Remoção de caracteres de formatação.
- Verificação de duplicidade.
- Validação conforme o tipo da pessoa.

Atenção: a validação de CPF/CNPJ não é apenas verificar a quantidade de dígitos.

### **7.3. Exclusão de pessoas**

Observe que utilizei `ON DELETE RESTRICT` nos papéis comerciais.

Isso é intencional.

Não queremos que alguém exclua acidentalmente uma pessoa que possui histórico de ordens de serviço, compras ou movimentações financeiras.

Minha recomendação é trabalhar com exclusão lógica (`ativo = FALSE`) e preservar os registros históricos.

### **7.4. Transações na API .NET**

O cadastro de uma pessoa deve ser uma operação atômica.

Imagine:

1. Inseriu em `cad_pessoas`.
2. Inseriu em `cad_pessoas_pf`.
3. Falhou ao inserir em `cad_clientes`.

O banco não pode ficar com uma pessoa parcialmente cadastrada.

Por isso, a operação inteira deverá utilizar uma transação.

# **8. Como essa arquitetura evolui no futuro?**

A estrutura permite adicionar novos papéis sem modificar a entidade central.

Por exemplo:

**cad_pessoas**

Identidade compartilhada

**Possíveis novos módulos**

- **cad_funcionarios** — funcionários administrativos.
- **cad_parceiros** — parceiros comerciais.
- **cad_transportadoras** — empresas de transporte.
- **cad_seguradoras** — seguradoras.
- **cad_representantes** — representantes comerciais.

Todos compartilham a mesma identidade e os mesmos contatos.

Isso também facilita a integração com os módulos de:

- Ordem de Serviço.
- Estoque.
- Compras.
- Financeiro.
- Fiscal.

Por exemplo, uma ordem de serviço poderá referenciar `cad_clientes.id`, enquanto uma movimentação de compra poderá referenciar `cad_fornecedores.id`. Ambos chegarão à mesma entidade central quando necessário.

# **9. Resumo da arquitetura**

| Tabela                  | Responsabilidade             |
| ----------------------- | ---------------------------- |
| `cad_pessoas`           | Identidade da pessoa         |
| `cad_pessoas_pf`        | Informações específicas PF   |
| `cad_pessoas_pj`        | Informações específicas PJ   |
| `cad_pessoas_contatos`  | Telefones, emails e contatos |
| `cad_pessoas_enderecos` | Endereços                    |
| `cad_tipos_contato`     | Classificação dos contatos   |
| `cad_tipos_endereco`    | Classificação dos endereços  |
| `cad_origens_cadastro`  | Origem dos cadastros         |
| `cad_clientes`          | Papel de cliente             |
| `cad_fornecedores`      | Papel de fornecedor          |
| `cad_mecanicos`         | Papel de mecânico            |

**Minha avaliação como arquitetura:** essa é uma boa base para evoluir o cadastro da Oficina Motos sem criar dependências desnecessárias entre os módulos.

Um último detalhe: a modelagem apresentada é completa para o núcleo de pessoas e os três papéis considerados. Ainda não substitui os modelos específicos de funcionários, representantes ou outros papéis futuros.

## **10. Próxima etapa que recomendo**

Eu seguiria uma sequência de implementação para não misturar decisões de banco, domínio e infraestrutura.

1. **Modelo físico definitivo**

   Revisar o DER, cardinalidades, constraints, índices e regras de integridade.
2. **Modelo de domínio DDD**

   Definir entidades, agregados, Value Objects e relacionamentos entre os módulos.
3. **Implementação .NET / EF Core**

   Criar entidades C#, configurações Fluent API, relacionamentos e migrations.
4. **Serviços de aplicação**

   Implementar cadastro de PF, PJ, contatos, endereços e associação de papéis.
5. **Migração dos dados existentes**

   Migrar `cad_clientes`, `cad_clientes_pf` e `cad_clientes_pj` para a nova estrutura, preservando os IDs e relacionamentos necessários.

**Minha sugestão:** antes de implementar o EF Core, vamos fechar o modelo de domínio DDD. É importante definir se `Pessoa` será um agregado independente e como `Cliente`, `Fornecedor` e `Mecânico` se relacionarão com ele. Essa decisão vai evitar acoplamento entre os módulos e facilitar bastante a evolução do sistema.

*********************************************************************************************************************

Agora sim! Recebi o dump completo do banco `oficina_db`, gerado no MySQL 8.0.44. Vou considerar essa estrutura como a base atual do projeto e a arquitetura de `cad_pessoas` que definimos anteriormente como uma das propostas para a evolução.

Uma primeira observação importante: **o problema não está somente na separação entre pessoa física e jurídica**. O modelo atual também mantém dados de identificação, contatos e endereços repetidos em clientes, fornecedores e mecânicos. Isso cria duplicidade e dificulta reconhecer que uma mesma pessoa pode exercer mais de um papel no sistema.

Também não pretendo simplesmente substituir tabelas e sair alterando as chaves estrangeiras. Temos dados transacionais — ordens de serviço, pagamentos, contas a pagar e receber, movimentações de estoque — que precisam continuar íntegros.

## **1. Inventário do banco atual**

Analisei a estrutura do arquivo, incluindo os `CREATE TABLE`, índices, `AUTO_INCREMENT` e restrições de integridade.

# **64**

Tabelas

# **72**

Chaves estrangeiras

# **64**

Chaves primárias

# **75**

Índices adicionais

Servidor declarado no dump: MySQL 8.0.44 · Engine: InnoDB · Charset: utf8mb4

As tabelas estão organizadas em seis grandes áreas:

| Área    | Responsabilidade                             |
| ------- | -------------------------------------------- |
| `cad_*` | Clientes, fornecedores, mecânicos e veículos |
| `est_*` | Estoque, peças, fabricantes e movimentações  |
| `fin_*` | Contas, pagamentos e lançamentos             |
| `os_*`  | Ordens de serviço e seus componentes         |
| `seg_*` | Usuários, perfis, permissões e auditoria     |

A estrutura tem uma boa separação funcional por módulos. Não considero necessário jogar tudo fora. O que precisamos fazer é melhorar o núcleo de cadastros e corrigir alguns pontos de integridade e modelagem.

## **2. Principais problemas encontrados**

### **2.1. Cadastro de pessoas duplicado**

Este é o problema arquitetural mais importante.

Atualmente temos:

- `cad_clientes`: nome, documento, telefone, e-mail e dados gerais.
- `cad_clientes_pf`: CPF, RG, nascimento e dados pessoais.
- `cad_clientes_pj`: CNPJ, razão social, nome fantasia e inscrições.
- `cad_fornecedores`: razão social, nome fantasia, documento, telefone e e-mail.
- `cad_mecanicos`: nome, sobrenome, nome social, documento e nascimento.

Observe o que acontece: uma pessoa que é cliente e também fornecedor pode acabar cadastrada duas vezes, com seus dados repetidos.

Isso pode provocar divergência de informações, por exemplo:

- O telefone é atualizado no cadastro de cliente, mas não no fornecedor.
- O endereço é atualizado em um cadastro, mas permanece antigo no outro.
- A mesma pessoa aparece duas vezes em relatórios.
- O sistema não consegue identificar naturalmente que os registros representam a mesma pessoa.

**Minha recomendação:** implementar `cad_pessoas` como identidade central, conforme já definimos.

### **2.2. Contatos e endereços repetidos**

Atualmente existem:

- `cad_clientes_contatos`
- `cad_fornecedores_contatos`
- `cad_mecanicos_contatos`
- `cad_clientes_enderecos`
- `cad_fornecedores_enderecos`
- `cad_mecanicos_enderecos`

Essas tabelas têm praticamente a mesma finalidade.

Minha proposta é centralizar:

- `cad_pessoas_contatos`
- `cad_pessoas_enderecos`

Assim, clientes, fornecedores e mecânicos utilizam os mesmos dados de contato e endereço.

Um fornecedor poderá ter diversos contatos, inclusive representantes comerciais. Um mecânico poderá ter telefone pessoal e profissional. Uma pessoa que seja cliente e fornecedor não precisará cadastrar tudo novamente.

### **2.3. Representantes de fornecedores**

A tabela `cad_fornecedores_representantes` possui:

- Nome;
- Cargo;
- E-mail;
- Telefone;
- Celular;
- Preferência de contato;
- Indicador de representante principal.

Minha sugestão é evoluir esse relacionamento para utilizar `cad_pessoas`.

Por exemplo:

- A empresa fornecedora é uma pessoa jurídica.
- O representante comercial é uma pessoa física.
- O vínculo entre os dois fica registrado em uma tabela de relacionamento.

Isso permitirá que um representante seja identificado em outros contextos do sistema, sem duplicar seus dados pessoais.

### **2.4. Documentos pessoais e documentos adicionais**

Temos `cad_clientes_pf`, `cad_clientes_pj`, `cad_clientes_documentos` e `cad_fornecedores_documentos`.

Precisamos separar duas responsabilidades:

1. Documento de identificação principal: CPF ou CNPJ, centralizado em `cad_pessoas`.
2. Documentos complementares: RG, CNH, certificados, documentos fiscais e outros, conforme o contexto.

Eu criaria uma estrutura genérica de documentos da pessoa, preservando as características específicas de documentos comerciais ou profissionais quando necessário.

Não recomendo simplesmente eliminar as tabelas atuais sem antes mapear os tipos de documentos que cada módulo utiliza.

### **2.5. Informações financeiras e comerciais**

Aqui existe uma separação que considero correta e que deve ser preservada.

Por exemplo:

- `cad_clientes_financeiro`: limite de crédito, prazo e bloqueio.
- `cad_fornecedores`: condições comerciais, prazo de entrega, garantia e avaliações.
- `cad_mecanicos`: valor da hora, carga horária, nível e especialidade.

Esses dados não pertencem à pessoa. Pertencem ao papel que ela exerce no sistema.

Portanto, na nova arquitetura:

- A identidade fica em `cad_pessoas`.
- Os dados de cliente ficam em `cad_clientes`.
- Os dados de fornecedor ficam em `cad_fornecedores`.
- Os dados profissionais ficam em `cad_mecanicos`.

Essa separação é importante para evitar que `cad_pessoas` se transforme em uma tabela gigantesca com campos que não fazem sentido para todos os tipos de pessoa.

## **3. Problemas de integridade que merecem atenção**

Além da remodelagem de pessoas, encontrei alguns pontos que eu corrigiria.

Crítico

**Exclusão de ordens de serviço**

A FK `os_ordens.cliente_id` utiliza `ON DELETE CASCADE` para `cad_clientes`.

Isso significa que a exclusão física de um cliente pode apagar suas ordens de serviço e, por consequência, registros relacionados a elas.

Para um sistema de oficina, isso é perigoso. Histórico de serviços, pagamentos e atendimento precisam ser preservados.

**Recomendação:** impedir exclusão física de clientes com histórico. Utilizar inativação e, quando aplicável, `ON DELETE RESTRICT`.

Crítico

**Histórico de estoque**

As tabelas `est_movimentacoes` e `est_pecas_historico` utilizam `ON DELETE CASCADE` em relação a `est_pecas`.

Excluir uma peça pode apagar seu histórico de movimentações e alterações.

**Recomendação:** preservar o histórico e impedir a exclusão física de peças que já participaram de movimentações.

Crítico

**Pagamentos de ordens de serviço**

`os_pagamentos` utiliza `ON DELETE CASCADE` em relação a `os_ordens`.

A exclusão de uma OS pode apagar seus pagamentos.

**Recomendação:** preservar registros financeiros e históricos. A exclusão física deve ser excepcional e controlada.

Atenção

**Veículo com identificador padrão zero**

`os_ordens.veiculo_id` está declarado como `NOT NULL DEFAULT 0`, mas possui FK para `cad_veiculos.Id`.

Se não existir um veículo com ID zero, esse valor não poderá satisfazer a chave estrangeira.

**Recomendação:** remover o valor padrão zero. Se a OS puder existir sem veículo, permitir `NULL`; caso contrário, exigir um veículo válido.

Atenção

**Origem do cadastro duplicada**

`cad_clientes` possui `OrigemCadastroId` e `Origem_Id`.

O primeiro é `INT` e não apresenta FK no dump. O segundo é `BIGINT` e referencia `cad_clientes_origens`.

**Recomendação:** esclarecer a finalidade de ambos e manter somente o relacionamento correto.

Atenção

**Anexos financeiros**

`fin_anexos` permite três referências opcionais: pagamento, conta a pagar e conta a receber.

É necessário garantir que cada anexo esteja vinculado a exatamente um desses registros, caso essa seja a regra de negócio.

Atenção

**Histórico financeiro genérico**

`fin_historico` utiliza `entidade` e `entidade_id`, sem uma FK que garanta a existência do registro relacionado.

É um relacionamento polimórfico. Pode ser válido como estratégia de auditoria, mas perde integridade referencial no banco.

## **4. Melhorias de padronização**

Também identifiquei alguns pontos menores, mas importantes para a evolução do banco.

| Situação atual                          | Minha recomendação                                                         |
| --------------------------------------- | -------------------------------------------------------------------------- |
| Mistura de PascalCase e snake_case      | Padronizar em `snake_case`                                                 |
| `decimal(65,30)` para limite de crédito | Utilizar precisão monetária adequada, como `DECIMAL(18,2)`                 |
| Quilometragem como `varchar(20)`        | Utilizar tipo numérico inteiro, se representar apenas quilômetros inteiros |
| Data de nascimento como `datetime(6)`   | Utilizar `DATE`                                                            |
| Status com valores textuais e inteiros  | Definir estratégia consistente para cada domínio                           |
| `IsDeleted` e `DeletedAt`               | Definir uma única regra de exclusão lógica e mantê-la consistente          |
| Tipos de contato em formatos diferentes | Criar catálogo padronizado de tipos                                        |
| Documentos sem normalização uniforme    | Armazenar documentos normalizados e validar na aplicação                   |

Outro detalhe: o dump utiliza `utf8mb4_0900_ai_ci`, que é uma collation com comparação geralmente insensível a maiúsculas e acentos. Isso pode ser adequado para nomes e pesquisas, mas precisamos avaliar individualmente os campos que exigem comparação exata, especialmente códigos e identificadores.

## **5. Arquitetura que recomendo para a evolução**

Eu manteria os módulos existentes e reformularia o núcleo de cadastros.

**Núcleo de pessoas**

**cad_pessoas**

Identidade, documento principal e dados comuns

**cad_pessoas_pf**

Dados de pessoa física

**cad_pessoas_pj**

Dados de pessoa jurídica

**cad_pessoas_contatos**

**cad_pessoas_enderecos**

**cad_pessoas_documentos**

**cad_pessoas_anexos**

**Papéis exercidos pela pessoa**

**cad_clientes**

**cad_fornecedores**

**cad_mecanicos**

Cada papel referencia uma pessoa por meio de pessoa_id. Uma pessoa pode exercer mais de um papel.

**Módulos que continuam existindo**

**Veículos**

**Ordens de serviço**

**Estoque**

**Financeiro**

Os relacionamentos desses módulos serão ajustados somente onde a mudança for necessária.

Eu também manteria os dados específicos de cada papel. Por exemplo, as avaliações e condições comerciais do fornecedor não devem ser transferidas para `cad_pessoas`.

## **6. Como eu faria a migração**

Minha recomendação é não fazer uma substituição abrupta. O banco atual tem muitos relacionamentos que dependem das tabelas existentes.

Eu dividiria o trabalho assim:

| Etapa | Trabalho                                                        |
| ----- | --------------------------------------------------------------- |
| 1     | Fechar o modelo definitivo de pessoas                           |
| 2     | Criar as novas tabelas e catálogos                              |
| 3     | Migrar clientes, PF e PJ                                        |
| 4     | Migrar fornecedores e seus representantes                       |
| 5     | Migrar mecânicos                                                |
| 6     | Migrar contatos, endereços, documentos e anexos                 |
| 7     | Ajustar veículos, OS e financeiro para os novos relacionamentos |
| 8     | Validar dados, constraints, índices e consultas                 |
| 9     | Atualizar entidades, repositórios e serviços da API             |
| 10    | Desativar as estruturas antigas depois da validação             |

Durante a migração, preservaria os identificadores antigos sempre que possível, criaria um mapeamento de IDs de origem para os novos registros e manteria backup e procedimento de rollback.

**Importante:** o arquivo enviado contém a estrutura SQL, mas não os registros das tabelas. Portanto, ainda não consigo afirmar se existem CPFs/CNPJs duplicados, dados órfãos, inconsistências nos documentos ou problemas nos registros existentes. Para isso, precisaremos de consultas de diagnóstico executadas no banco.

## **7. Antes de gerar o novo modelo definitivo**

Quero confirmar três decisões de negócio para não construir uma arquitetura que depois precise ser refeita.

**1. Usuários do sistema (**`seg_usuarios`**)**

Um usuário que trabalha na oficina também deve estar associado a `cad_pessoas`?

Não. Usuários continuam independentes das pessoas cadastradas.

Sim. O usuário deve poder estar associado a uma pessoa.

Sim. Todo usuário obrigatoriamente deve ter uma pessoa vinculada.

**2. Representantes de fornecedores**

Como deseja tratar os representantes comerciais?

Cada representante será uma pessoa em `cad_pessoas`.

Continuar com os dados diretamente em `cad_fornecedores_representantes`.

**3. Mecânicos**

Devemos considerar que todo mecânico é obrigatoriamente pessoa física?

Sim. Mecânico sempre será PF.

Não. Quero permitir outros tipos de prestadores no futuro.

**Observações adicionais (opcional)**

quanto as mudanças do banco de dados, esse sistema não esta em uso atualmente ele esta em fase de desenvolvimento, quero estruturar o banco para que futuramente seja facil dar manutenção. o sistema esta 80% feito. mas pode sofrer alterações caso a estrutura seja refeita.

Enviar decisões

Com essas respostas, o próximo passo será montar o **modelo de dados definitivo integrado às 64 tabelas**, incluindo o DER completo, os relacionamentos revisados, o DDL MySQL e o plano de migração. A ideia é melhorar a arquitetura sem perder o que já foi construído.

# **Modelo de dados definitivo — Oficina Motos**

Com as suas decisões, podemos fechar uma arquitetura mais consistente para o banco `oficina_db`.

Há um ponto importante no seu cenário: como o sistema ainda está em desenvolvimento e não está em produção, **eu recomendo aproveitar esse momento para corrigir a estrutura de verdade**, em vez de criar uma sequência de remendos sobre o modelo atual.

O fato de o sistema estar aproximadamente 80% concluído não significa que precisamos jogar tudo fora. Vamos preservar os módulos, as funcionalidades e boa parte das tabelas existentes. A mudança principal será organizar melhor as entidades centrais e os relacionamentos.

## **1. Decisões arquiteturais consolidadas**

| Assunto               | Decisão                   | Consequência                                                                      |
| --------------------- | ------------------------- | --------------------------------------------------------------------------------- |
| Usuários do sistema   | Separados das pessoas     | `seg_usuarios` continua independente de `cad_pessoas`                             |
| Representantes        | São pessoas               | Um representante será cadastrado em `cad_pessoas` e relacionado ao fornecedor     |
| Mecânicos             | Modelo flexível           | Um mecânico será um prestador de serviço, que poderá ser PF ou PJ                 |
| Clientes              | Pessoa física ou jurídica | Dados comuns centralizados em `cad_pessoas`; dados específicos em extensões PF/PJ |
| Fornecedores          | Pessoa física ou jurídica | O fornecedor será um papel comercial de uma pessoa                                |
| Contatos e endereços  | Compartilhados            | Uma pessoa terá seus contatos e endereços em estruturas comuns                    |
| Histórico operacional | Preservado                | Exclusões físicas não deverão apagar movimentações, ordens ou pagamentos          |

A decisão de manter usuários separados é perfeitamente válida. Um usuário de acesso é uma identidade de autenticação e autorização; uma pessoa é um cadastro de domínio. Nem todo usuário precisa ser cliente, fornecedor ou mecânico.

## **2. Arquitetura conceitual proposta**

A principal mudança será introduzir uma entidade central chamada `cad_pessoas`.

Ela será responsável pelos dados de identificação compartilhados por clientes, fornecedores e prestadores de serviço.

**Núcleo de pessoas e papéis**

**cad_pessoas**

Identificação, nome, documento, tipo de pessoa e situação cadastral

**cad_pessoas_pf**

Nascimento, gênero, estado civil, profissão

**cad_pessoas_pj**

Razão social, nome fantasia, inscrições

Uma pessoa pode exercer um ou mais papéis

**cad_clientes**

Relacionamento comercial

**cad_fornecedores**

Fornecimento

**cad_prestadores**

Serviços profissionais

**cad_mecanicos**

Especialização do prestador

**cad_fornecedores_representantes**

Vínculo fornecedor ↔ pessoa

O desenho tem uma intenção importante: **não transformar clientes, fornecedores e mecânicos em tipos de pessoa**. São papéis diferentes que uma mesma pessoa pode desempenhar.

Por exemplo, uma pessoa física pode ser cliente da oficina e também prestar serviços como mecânico. Não precisamos cadastrar seus dados pessoais duas vezes.

### **2.1 Uma decisão adicional:&#x20;**`cad_prestadores`

Como você escolheu mecânicos flexíveis, recomendo criar `cad_prestadores` como entidade intermediária.

Ela representa o vínculo profissional/comercial da pessoa com a oficina. `cad_mecanicos` será uma especialização desse prestador.

Isso permite que futuramente você tenha:

- Mecânicos contratados.
- Mecânicos terceirizados.
- Eletricistas.
- Funileiros.
- Pintores.
- Especialistas em injeção eletrônica.
- Outros profissionais ou empresas prestadoras de serviço.

Assim, não ficamos presos à ideia de que todo profissional que executa uma atividade na oficina precisa ser um mecânico.

## **3. Modelo relacional proposto**

Este é o modelo lógico que recomendo adotar.

### **3.1 Cadastro de pessoas**

| Tabela                   | Responsabilidade                                         |
| ------------------------ | -------------------------------------------------------- |
| `cad_pessoas`            | Dados comuns, documento principal, tipo PF/PJ e situação |
| `cad_pessoas_pf`         | Informações específicas de pessoa física                 |
| `cad_pessoas_pj`         | Informações específicas de pessoa jurídica               |
| `cad_pessoas_contatos`   | Telefones, e-mails e outros meios de contato             |
| `cad_pessoas_enderecos`  | Endereços residenciais, comerciais e de cobrança         |
| `cad_pessoas_documentos` | RG, CNH, certificados e documentos complementares        |
| `cad_pessoas_anexos`     | Arquivos relacionados à pessoa                           |

**Regra:** cada pessoa deverá ter uma única identificação principal, armazenada em `cad_pessoas.documento`. A extensão PF ou PJ deverá corresponder ao tipo da pessoa.

Não recomendo manter CPF em `cad_pessoas_pf` e novamente em `cad_pessoas.documento`. Isso cria duas fontes para a mesma informação.

### **3.2 Clientes**

| Tabela                             | Responsabilidade                                            |
| ---------------------------------- | ----------------------------------------------------------- |
| `cad_clientes`                     | Papel de cliente, código, origem, VIP, status e observações |
| `cad_clientes_financeiro`          | Limite de crédito, prazo e bloqueio                         |
| `cad_clientes_indicacoes`          | Informações sobre indicação                                 |
| `cad_clientes_lgpd_consentimentos` | Registro de consentimentos                                  |
| `cad_clientes_origens`             | Origem do cadastro                                          |

O cliente terá `pessoa_id`, apontando para `cad_pessoas`.

Os dados de contato, endereço, documentos e anexos passam a ser mantidos nas tabelas de pessoas.

### **3.3 Fornecedores**

| Tabela                            | Responsabilidade                        |
| --------------------------------- | --------------------------------------- |
| `cad_fornecedores`                | Papel de fornecedor e dados comerciais  |
| `cad_fornecedores_avaliacoes`     | Avaliações                              |
| `cad_fornecedores_bancos`         | Dados bancários e PIX                   |
| `cad_fornecedores_certificacoes`  | Certificações empresariais              |
| `cad_fornecedores_documentos`     | Documentos comerciais específicos       |
| `cad_fornecedores_representantes` | Relação entre fornecedor e pessoa       |
| `cad_fornecedores_segmentos`      | Catálogo de segmentos                   |
| `cad_fornecedores_segmentos_rel`  | Relação N:N entre fornecedor e segmento |

Contatos e endereços comuns passam para `cad_pessoas_contatos` e `cad_pessoas_enderecos`.

Os representantes deixam de armazenar nome, e-mail e telefone duplicados. A tabela passa a armazenar `fornecedor_id` e `pessoa_id`, além de cargo, preferência de contato, indicador de principal e observações.

### **3.4 Prestadores e mecânicos**

| Tabela                             | Responsabilidade                                 |
| ---------------------------------- | ------------------------------------------------ |
| `cad_prestadores`                  | Vínculo profissional/comercial com a oficina     |
| `cad_mecanicos`                    | Informações específicas do profissional mecânico |
| `cad_mecanicos_especialidades`     | Catálogo de especialidades                       |
| `cad_mecanicos_especialidades_rel` | Especialidades de cada mecânico                  |
| `cad_mecanicos_certificacoes`      | Certificações profissionais                      |
| `cad_mecanicos_disponibilidades`   | Horários disponíveis                             |
| `cad_mecanicos_experiencias`       | Histórico profissional                           |

A pessoa física ou jurídica será identificada em `cad_pessoas`; o prestador terá `pessoa_id`; e o mecânico terá `prestador_id`.

Isso também elimina a duplicação de nome, documento, nascimento e dados de contato que atualmente aparecem em `cad_mecanicos`.

## **4. Relacionamentos e cardinalidades**

O desenho abaixo representa as principais relações do núcleo cadastral.

\#chatgpt-mermaid-\_r_373\_{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;fill:rgb(237, 237, 237);}@keyframes edge-animation-frame{from{stroke-dashoffset:0;}}@keyframes dash{to{stroke-dashoffset:0;}}#chatgpt-mermaid-\_r_373\_ .edge-animation-slow{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 50s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_373\_ .edge-animation-fast{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 20s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_373\_ .error-icon{fill:rgb(48, 48, 48);}#chatgpt-mermaid-\_r_373\_ .error-text{fill:rgb(237, 237, 237);stroke:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_373\_ .edge-thickness-normal{stroke-width:1px;}#chatgpt-mermaid-\_r_373\_ .edge-thickness-thick{stroke-width:3.5px;}#chatgpt-mermaid-\_r_373\_ .edge-pattern-solid{stroke-dasharray:0;}#chatgpt-mermaid-\_r_373\_ .edge-thickness-invisible{stroke-width:0;fill:none;}#chatgpt-mermaid-\_r_373\_ .edge-pattern-dashed{stroke-dasharray:3;}#chatgpt-mermaid-\_r_373\_ .edge-pattern-dotted{stroke-dasharray:2;}#chatgpt-mermaid-\_r_373\_ .marker{fill:rgb(175, 175, 175);stroke:rgb(175, 175, 175);}#chatgpt-mermaid-\_r_373\_ .marker.cross{stroke:rgb(175, 175, 175);}#chatgpt-mermaid-\_r_373\_ svg{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;}#chatgpt-mermaid-\_r_373\_ p{margin:0;}#chatgpt-mermaid-\_r_373\_ .entityBox{fill:rgb(19, 33, 54);stroke:rgb(31, 78, 148);}#chatgpt-mermaid-\_r_373\_ .relationshipLabelBox{fill:rgb(48, 48, 48);opacity:0.7;background-color:rgb(48, 48, 48);}#chatgpt-mermaid-\_r_373\_ .relationshipLabelBox rect{opacity:0.5;}#chatgpt-mermaid-\_r_373\_ .labelBkg{background-color:rgba(48, 48, 48, 0.5);}#chatgpt-mermaid-\_r_373\_ .edgeLabel{background-color:rgb(14, 14, 14);}#chatgpt-mermaid-\_r_373\_ .edgeLabel .label rect{fill:rgb(14, 14, 14);}#chatgpt-mermaid-\_r_373\_ .edgeLabel .label text{fill:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_373\_ .edgeLabel .label{fill:rgb(31, 78, 148);font-size:14px;}#chatgpt-mermaid-\_r_373\_ .label{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";color:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_373\_ .edge-pattern-dashed{stroke-dasharray:8,8;}#chatgpt-mermaid-\_r_373\_ .node rect,#chatgpt-mermaid-\_r_373\_ .node circle,#chatgpt-mermaid-\_r_373\_ .node ellipse,#chatgpt-mermaid-\_r_373\_ .node polygon{fill:rgb(19, 33, 54);stroke:rgb(31, 78, 148);stroke-width:1px;}#chatgpt-mermaid-\_r_373\_ .relationshipLine{stroke:rgb(175, 175, 175);stroke-width:1px;fill:none;}#chatgpt-mermaid-\_r_373\_ .marker{fill:none!important;stroke:rgb(175, 175, 175)!important;stroke-width:1;}#chatgpt-mermaid-\_r_373\_ [data-look=neo].labelBkg{background-color:rgba(48, 48, 48, 0.5);}#chatgpt-mermaid-\_r_373\_ .node .neo-node{stroke:rgb(31, 78, 148);}#chatgpt-mermaid-\_r_373\_ [data-look="neo"].node rect,#chatgpt-mermaid-\_r_373\_ [data-look="neo"].cluster rect,#chatgpt-mermaid-\_r_373\_ [data-look="neo"].node polygon{stroke:url(#chatgpt-mermaid-\_r_373\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_373\_ [data-look="neo"].swimlane.cluster rect{filter:none;}#chatgpt-mermaid-\_r_373\_ [data-look="neo"].node path{stroke:url(#chatgpt-mermaid-\_r_373\_-gradient);stroke-width:1px;}#chatgpt-mermaid-\_r_373\_ [data-look="neo"].node .outer-path{filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_373\_ [data-look="neo"].node .neo-line path{stroke:rgb(31, 78, 148);filter:none;}#chatgpt-mermaid-\_r_373\_ [data-look="neo"].node circle{stroke:url(#chatgpt-mermaid-\_r_373\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_373\_ [data-look="neo"].node circle .state-start{fill:#000000;}#chatgpt-mermaid-\_r_373\_ [data-look="neo"].icon-shape .icon{fill:url(#chatgpt-mermaid-\_r_373\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_373\_ [data-look="neo"].icon-shape .icon-neo path{stroke:url(#chatgpt-mermaid-\_r_373\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_373\_ :root{--mermaid-font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";}CAD_PESSOASbigintidPKvarchartipo_pessoavarchardocumentoUKvarcharnomevarcharnome_exibicaoCAD_PESSOAS_PFbigintpessoa_idPK,FKdatedata_nascimentovarchargeneroCAD_PESSOAS_PJbigintpessoa_idPK,FKvarcharrazao_socialvarcharnome_fantasiavarcharinscricao_estadualCAD_PESSOAS_CONTATOSCAD_PESSOAS_ENDERECOSCAD_PESSOAS_DOCUMENTOSCAD_CLIENTESbigintidPKbigintpessoa_idFKbigintcodigoUKintstatusCAD_FORNECEDORESbigintidPKbigintpessoa_idFKvarcharcodigoUKvarcharstatusCAD_PRESTADORESbigintidPKbigintpessoa_idFKvarchartipo_prestadorCAD_MECANICOSbigintidPKbigintprestador_idFKdecimalvalor_horaCAD_FORNECEDORES_REPRESENTANTESbigintidPKbigintfornecedor_idFKbigintpessoa_idFKCAD_VEICULOSOS_ORDENSpossuipossuipossuipossuipossuiassume_papelassume_papelassume_papelespecializapossuirepresentapossuiexecutasolicitarecebe

Observação: o relacionamento entre pessoa e cada papel é opcional. Uma pessoa pode ser cliente, fornecedor e prestador ao mesmo tempo. As extensões PF/PJ devem ser mutuamente exclusivas por regra de domínio e validação transacional.

## **5. DDL proposto para o novo núcleo cadastral**

A seguir está a estrutura física de referência para as novas tabelas. Estou mantendo `BIGINT` para os identificadores, compatível com o padrão predominante do seu banco atual.

Atenção: este é o DDL do novo núcleo, não um script para executar diretamente sobre o banco atual. Primeiro precisamos criar as tabelas, migrar os dados e só então alterar as tabelas antigas.

### **5.1 Pessoas**

```
CREATE TABLE cad_pessoas (
    id BIGINT NOT NULL AUTO_INCREMENT,
    tipo_pessoa ENUM('PF', 'PJ') NOT NULL,

    documento VARCHAR(20) NOT NULL,
    nome VARCHAR(160) NOT NULL,
    nome_exibicao VARCHAR(160) DEFAULT NULL,

    ativo TINYINT(1) NOT NULL DEFAULT 1,

    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at DATETIME(6) DEFAULT NULL,
    deleted_at DATETIME(6) DEFAULT NULL,

    PRIMARY KEY (id),
    UNIQUE KEY uk_cad_pessoas_documento (documento),
    KEY ix_cad_pessoas_nome (nome),
    KEY ix_cad_pessoas_tipo_ativo (tipo_pessoa, ativo)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_0900_ai_ci;
```

O documento deverá ser armazenado normalizado, sem pontuação. Por exemplo, CPF como `12345678901` e CNPJ como `12345678000199`.

A aplicação deverá validar o documento e o tipo de pessoa. O índice único evita duplicidade exata, mas não substitui a validação de CPF/CNPJ.

### **5.2 Extensão de pessoa física**

```
CREATE TABLE cad_pessoas_pf (
    pessoa_id BIGINT NOT NULL,

    data_nascimento DATE DEFAULT NULL,
    rg VARCHAR(20) DEFAULT NULL,
    genero VARCHAR(30) DEFAULT NULL,
    estado_civil VARCHAR(30) DEFAULT NULL,
    profissao VARCHAR(120) DEFAULT NULL,

    PRIMARY KEY (pessoa_id),

    CONSTRAINT fk_pessoas_pf_pessoa
        FOREIGN KEY (pessoa_id)
        REFERENCES cad_pessoas(id)
        ON DELETE RESTRICT
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_0900_ai_ci;
```

### **5.3 Extensão de pessoa jurídica**

```
CREATE TABLE cad_pessoas_pj (
    pessoa_id BIGINT NOT NULL,

    razao_social VARCHAR(180) NOT NULL,
    nome_fantasia VARCHAR(180) DEFAULT NULL,
    inscricao_estadual VARCHAR(30) DEFAULT NULL,
    inscricao_municipal VARCHAR(30) DEFAULT NULL,

    PRIMARY KEY (pessoa_id),

    CONSTRAINT fk_pessoas_pj_pessoa
        FOREIGN KEY (pessoa_id)
        REFERENCES cad_pessoas(id)
        ON DELETE RESTRICT
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_0900_ai_ci;
```

### **5.4 Contatos**

```
CREATE TABLE cad_pessoas_contatos (
    id BIGINT NOT NULL AUTO_INCREMENT,
    pessoa_id BIGINT NOT NULL,

    tipo VARCHAR(30) NOT NULL,
    valor VARCHAR(160) NOT NULL,
    principal TINYINT(1) NOT NULL DEFAULT 0,
    observacao VARCHAR(240) DEFAULT NULL,

    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at DATETIME(6) DEFAULT NULL,
    deleted_at DATETIME(6) DEFAULT NULL,

    PRIMARY KEY (id),

    KEY ix_pessoas_contatos_pessoa (pessoa_id),
    KEY ix_pessoas_contatos_tipo_valor (tipo, valor),

    CONSTRAINT fk_pessoas_contatos_pessoa
        FOREIGN KEY (pessoa_id)
        REFERENCES cad_pessoas(id)
        ON DELETE RESTRICT
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_0900_ai_ci;
```

Tipos sugeridos: `TELEFONE`, `CELULAR`, `EMAIL`, `WHATSAPP`, `OUTRO`.

Não colocaria uma restrição única sobre telefone ou e-mail: uma família ou empresa pode compartilhar contatos.

### **5.5 Endereços**

```
CREATE TABLE cad_pessoas_enderecos (
    id BIGINT NOT NULL AUTO_INCREMENT,
    pessoa_id BIGINT NOT NULL,

    tipo VARCHAR(30) NOT NULL,
    cep VARCHAR(12) DEFAULT NULL,
    logradouro VARCHAR(160) NOT NULL,
    numero VARCHAR(20) DEFAULT NULL,
    complemento VARCHAR(120) DEFAULT NULL,
    bairro VARCHAR(120) DEFAULT NULL,
    cidade VARCHAR(120) NOT NULL,
    estado VARCHAR(60) NOT NULL,
    pais VARCHAR(80) NOT NULL DEFAULT 'Brasil',
    principal TINYINT(1) NOT NULL DEFAULT 0,

    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at DATETIME(6) DEFAULT NULL,
    deleted_at DATETIME(6) DEFAULT NULL,

    PRIMARY KEY (id),
    KEY ix_pessoas_enderecos_pessoa (pessoa_id),

    CONSTRAINT fk_pessoas_enderecos_pessoa
        FOREIGN KEY (pessoa_id)
        REFERENCES cad_pessoas(id)
        ON DELETE RESTRICT
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_0900_ai_ci;
```

### **5.6 Documentos complementares**

```
CREATE TABLE cad_pessoas_documentos (
    id BIGINT NOT NULL AUTO_INCREMENT,
    pessoa_id BIGINT NOT NULL,

    tipo VARCHAR(40) NOT NULL,
    numero VARCHAR(40) NOT NULL,
    data_emissao DATE DEFAULT NULL,
    data_validade DATE DEFAULT NULL,
    orgao_expedidor VARCHAR(80) DEFAULT NULL,
    arquivo_url VARCHAR(500) DEFAULT NULL,
    principal TINYINT(1) NOT NULL DEFAULT 0,

    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at DATETIME(6) DEFAULT NULL,
    deleted_at DATETIME(6) DEFAULT NULL,

    PRIMARY KEY (id),
    KEY ix_pessoas_documentos_pessoa (pessoa_id),

    CONSTRAINT fk_pessoas_documentos_pessoa
        FOREIGN KEY (pessoa_id)
        REFERENCES cad_pessoas(id)
        ON DELETE RESTRICT
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_0900_ai_ci;
```

CPF/CNPJ não entram nessa tabela: são documentos principais da pessoa. Aqui entram RG, CNH, certificados e outros documentos complementares.

### **5.7 Papéis de cliente e fornecedor**

```
CREATE TABLE cad_clientes (
    id BIGINT NOT NULL AUTO_INCREMENT,
    pessoa_id BIGINT NOT NULL,
    codigo BIGINT NOT NULL,

    origem_id BIGINT DEFAULT NULL,
    status INT NOT NULL DEFAULT 1,
    vip TINYINT(1) NOT NULL DEFAULT 0,
    observacoes VARCHAR(500) DEFAULT NULL,

    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at DATETIME(6) DEFAULT NULL,
    deleted_at DATETIME(6) DEFAULT NULL,

    PRIMARY KEY (id),
    UNIQUE KEY uk_clientes_pessoa (pessoa_id),
    UNIQUE KEY uk_clientes_codigo (codigo),
    KEY ix_clientes_origem (origem_id),

    CONSTRAINT fk_clientes_pessoa
        FOREIGN KEY (pessoa_id)
        REFERENCES cad_pessoas(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_clientes_origem
        FOREIGN KEY (origem_id)
        REFERENCES cad_clientes_origens(id)
        ON DELETE RESTRICT
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_0900_ai_ci;
```

```
CREATE TABLE cad_fornecedores (
    id BIGINT NOT NULL AUTO_INCREMENT,
    pessoa_id BIGINT NOT NULL,

    codigo VARCHAR(40) NOT NULL,
    segmento_principal_id BIGINT DEFAULT NULL,
    website VARCHAR(200) DEFAULT NULL,

    status VARCHAR(30) NOT NULL DEFAULT 'ATIVO',
    condicao_pagamento_padrao VARCHAR(120) DEFAULT NULL,
    prazo_entrega_medio INT DEFAULT NULL,
    nota_media DECIMAL(4,2) DEFAULT NULL,

    observacoes VARCHAR(600) DEFAULT NULL,
    prazo_garantia_padrao VARCHAR(120) DEFAULT NULL,
    termos_negociados VARCHAR(240) DEFAULT NULL,

    atendimento_personalizado TINYINT(1) NOT NULL DEFAULT 0,
    retirada_local TINYINT(1) NOT NULL DEFAULT 0,

    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at DATETIME(6) DEFAULT NULL,
    deleted_at DATETIME(6) DEFAULT NULL,

    PRIMARY KEY (id),
    UNIQUE KEY uk_fornecedores_pessoa (pessoa_id),
    UNIQUE KEY uk_fornecedores_codigo (codigo),

    CONSTRAINT fk_fornecedores_pessoa
        FOREIGN KEY (pessoa_id)
        REFERENCES cad_pessoas(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_fornecedores_segmento
        FOREIGN KEY (segmento_principal_id)
        REFERENCES cad_fornecedores_segmentos(id)
        ON DELETE RESTRICT
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_0900_ai_ci;
```

Repare que `Razao_Social`, `Nome_Fantasia`, `Documento`, `Email` e `Telefone_Principal` não aparecem mais em `cad_fornecedores`. Esses dados ficam nas tabelas centrais de pessoas.

### **5.8 Prestadores e mecânicos**

```
CREATE TABLE cad_prestadores (
    id BIGINT NOT NULL AUTO_INCREMENT,
    pessoa_id BIGINT NOT NULL,

    tipo_prestador VARCHAR(40) NOT NULL,
    data_inicio DATE DEFAULT NULL,
    data_fim DATE DEFAULT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'ATIVO',
    observacoes VARCHAR(500) DEFAULT NULL,

    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at DATETIME(6) DEFAULT NULL,
    deleted_at DATETIME(6) DEFAULT NULL,

    PRIMARY KEY (id),
    UNIQUE KEY uk_prestadores_pessoa (pessoa_id),

    CONSTRAINT fk_prestadores_pessoa
        FOREIGN KEY (pessoa_id)
        REFERENCES cad_pessoas(id)
        ON DELETE RESTRICT
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_0900_ai_ci;
```

```
CREATE TABLE cad_mecanicos (
    id BIGINT NOT NULL AUTO_INCREMENT,
    prestador_id BIGINT NOT NULL,

    especialidade_principal_id BIGINT DEFAULT NULL,
    nivel VARCHAR(40) DEFAULT NULL,
    valor_hora DECIMAL(18,2) DEFAULT NULL,
    carga_horaria_semanal DECIMAL(6,2) DEFAULT NULL,

    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at DATETIME(6) DEFAULT NULL,
    deleted_at DATETIME(6) DEFAULT NULL,

    PRIMARY KEY (id),
    UNIQUE KEY uk_mecanicos_prestador (prestador_id),

    CONSTRAINT fk_mecanicos_prestador
        FOREIGN KEY (prestador_id)
        REFERENCES cad_prestadores(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_mecanicos_especialidade
        FOREIGN KEY (especialidade_principal_id)
        REFERENCES cad_mecanicos_especialidades(id)
        ON DELETE RESTRICT
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_0900_ai_ci;
```

**Importante:** a estrutura acima não impede, sozinha, que uma pessoa `PJ` seja cadastrada como mecânico. Isso é intencional: você escolheu flexibilidade. A regra de quais tipos de prestadores podem executar cada atividade deverá ser validada na aplicação e, se necessário, reforçada por regras específicas do domínio.

### **5.9 Representantes de fornecedores**

```
CREATE TABLE cad_fornecedores_representantes (
    id BIGINT NOT NULL AUTO_INCREMENT,
    fornecedor_id BIGINT NOT NULL,
    pessoa_id BIGINT NOT NULL,

    cargo VARCHAR(100) DEFAULT NULL,
    preferencia_contato VARCHAR(60) DEFAULT NULL,
    principal TINYINT(1) NOT NULL DEFAULT 0,
    observacoes VARCHAR(240) DEFAULT NULL,

    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at DATETIME(6) DEFAULT NULL,
    deleted_at DATETIME(6) DEFAULT NULL,

    PRIMARY KEY (id),

    UNIQUE KEY uk_fornecedor_representante (fornecedor_id, pessoa_id),
    KEY ix_representantes_pessoa (pessoa_id),

    CONSTRAINT fk_representantes_fornecedor
        FOREIGN KEY (fornecedor_id)
        REFERENCES cad_fornecedores(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_representantes_pessoa
        FOREIGN KEY (pessoa_id)
        REFERENCES cad_pessoas(id)
        ON DELETE RESTRICT
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_0900_ai_ci;
```

A restrição única impede cadastrar duas vezes a mesma pessoa como representante do mesmo fornecedor. Caso você precise guardar histórico de vínculos encerrados e reativados, essa restrição deverá ser adaptada para contemplar a estratégia de histórico adotada.

## **6. Como ficam os demais módulos do banco**

A ideia não é remodelar tudo sem necessidade. Os módulos de estoque, financeiro, ordens de serviço e segurança têm responsabilidades próprias e devem continuar separados.

| Módulo           | Tabelas atuais                                                                                            | Direção arquitetural                                        |
| ---------------- | --------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------- |
| Cadastro         | `cad_clientes`, `cad_fornecedores`, `cad_mecanicos`                                                       | Adotar `cad_pessoas` e os papéis                            |
| Veículos         | `cad_veiculos`, `cad_veiculos_marcas`, `cad_veiculos_modelos`                                             | Manter, alterando a referência do proprietário para cliente |
| Estoque          | `est_categorias`, `est_fabricantes`, `est_localizacoes`, `est_pecas`, `est_movimentacoes`, demais tabelas | Manter o módulo e corrigir integridade e nomenclatura       |
| Financeiro       | `fin_contas_pagar`, `fin_contas_receber`, `fin_pagamentos`, `fin_lancamentos`, demais tabelas             | Manter e revisar vínculos, histórico e valores              |
| Ordem de serviço | `os_ordens`, `os_itens`, `os_pagamentos`, `os_checklists`, demais tabelas                                 | Manter, corrigindo exclusões e relacionamentos              |
| Segurança        | `seg_usuarios`, `seg_perfis`, `seg_permissoes`, demais tabelas                                            | Manter independente de pessoas                              |

### **6.1 Veículos**

A relação atual `cad_veiculos.Cliente_Id` deve continuar apontando para `cad_clientes.id`.

Não recomendo apontar diretamente para `cad_pessoas`, pois o veículo é registrado em nome de um cliente da oficina, e não simplesmente de qualquer pessoa cadastrada.

Também recomendo:

- Placa normalizada em maiúsculas e sem caracteres separadores.
- `km` como inteiro, se representar sempre quilômetros inteiros.
- Índice único para placa, conforme a regra de negócio.
- `proximo_km_revisao` com regra de validação.
- Não excluir fisicamente veículos que possuam ordens de serviço.

### **6.2 Ordem de serviço**

A tabela `os_ordens` deve continuar referenciando:

- `cliente_id` → `cad_clientes.id`
- `veiculo_id` → `cad_veiculos.id`
- `mecanico_id` → `cad_mecanicos.id`

Eu manteria `mecanico_id` como referência direta a `cad_mecanicos`, mesmo com a introdução de `cad_prestadores`. Isso evita alterar desnecessariamente a lógica da OS e preserva a especialização do profissional que executa o serviço.

Se futuramente a oficina quiser atribuir ordens a qualquer tipo de prestador, podemos evoluir a relação de execução para `prestador_id`, com regras específicas para cada tipo de serviço.

### **6.3 Segurança**

Como você escolheu usuários separados, `seg_usuarios` permanece independente.

Não criaremos `pessoa_id` obrigatório nem relacionamento com `cad_pessoas`.

Isso significa que o usuário pode ser identificado por nome, login e e-mail sem que exista uma pessoa cadastrada como cliente, fornecedor ou prestador.

A auditoria deverá continuar referenciando `seg_usuarios`, preferencialmente por chave estrangeira quando se tratar de ações realizadas por usuários autenticados.

## **7. Ajustes importantes nas tabelas existentes**

Além do núcleo cadastral, há algumas correções que eu faria antes de considerar o banco definitivo.

Esses pontos foram identificados na estrutura SQL que você compartilhou. O arquivo contém a definição das tabelas e das chaves estrangeiras, mas não os registros. Portanto, são avaliações estruturais, não uma confirmação de problemas nos dados.&#x20;

Texto colado(1).txt



### **7.1 Exclusões em cascata**

Eu mudaria a política de exclusão das relações abaixo:

| Relação atual                           | Problema                              | Direção recomendada |
| --------------------------------------- | ------------------------------------- | ------------------- |
| `os_ordens` → `cad_clientes`            | Apagar cliente pode apagar ordens     | `RESTRICT`          |
| `os_pagamentos` → `os_ordens`           | Apagar OS pode apagar pagamentos      | `RESTRICT`          |
| `est_movimentacoes` → `est_pecas`       | Apagar peça pode apagar movimentações | `RESTRICT`          |
| `est_pecas_historico` → `est_pecas`     | Apagar peça pode apagar histórico     | `RESTRICT`          |
| `fin_contas_pagar` → `cad_fornecedores` | Preservar obrigações financeiras      | `RESTRICT`          |
| `fin_contas_receber` → `cad_clientes`   | Preservar recebíveis                  | `RESTRICT`          |

A regra geral será:

- `CASCADE` para tabelas associativas e dependências que não possuem significado independente.
- `RESTRICT` para registros com valor operacional, financeiro ou histórico.
- `SET NULL` quando o relacionamento for opcional e o registro filho puder continuar existindo sem o vínculo.

Não precisamos remover o soft delete. Pelo contrário: ele será a forma normal de desativar cadastros que já participaram de operações.

### **7.2 Problemas específicos identificados**

| Tabela            | Campo                            | Correção                                                                   |
| ----------------- | -------------------------------- | -------------------------------------------------------------------------- |
| `os_ordens`       | `veiculo_id NOT NULL DEFAULT 0`  | Remover o valor padrão zero; usar `NULL` se a OS puder existir sem veículo |
| `cad_clientes`    | `OrigemCadastroId` e `Origem_Id` | Consolidar em um único campo após conferir a semântica                     |
| `fin_anexos`      | Três FKs opcionais               | Definir se cada anexo pertence a exatamente um tipo de registro            |
| `fin_historico`   | `entidade` e `entidade_id`       | Manter como histórico polimórfico ou substituir por relações específicas   |
| `fin_lancamentos` | Referência textual               | Avaliar relacionamento com a origem do lançamento                          |
| `os_observacoes`  | `Usuario` como texto             | Avaliar `usuario_id` como FK para `seg_usuarios`                           |
| `seg_audit_log`   | `registro_id` textual            | Manter flexível, documentando a estratégia de auditoria                    |

O caso de `veiculo_id = 0` merece atenção especial: zero não deve representar um veículo inexistente. Em banco relacional, ausência de relacionamento é representada por `NULL`, desde que a regra de negócio permita.

### **7.3 Padronização geral**

Eu adotaria estas convenções para todo o banco:

| Elemento                      | Padrão                                         |
| ----------------------------- | ---------------------------------------------- |
| Tabelas                       | `snake_case`                                   |
| Colunas                       | `snake_case`                                   |
| PK                            | `id`                                           |
| FK                            | `<entidade>_id`                                |
| Data de criação               | `created_at`                                   |
| Data de atualização           | `updated_at`                                   |
| Exclusão lógica               | `deleted_at`                                   |
| Ativo/inativo                 | `ativo` ou `status`, conforme o significado    |
| Valores monetários            | `DECIMAL(18,2)`                                |
| Datas de nascimento           | `DATE`                                         |
| Quantidades inteiras          | `INT` ou `BIGINT`, conforme volume             |
| Datas e horários operacionais | `DATETIME(6)` quando a precisão for necessária |

Também recomendo padronizar a estratégia de exclusão lógica. Hoje aparecem `DeletedAt` e `IsDeleted` juntos. Minha preferência é manter apenas `deleted_at`, onde `NULL` significa ativo e uma data significa excluído logicamente.

Se a aplicação precisar de um status funcional (ativo, bloqueado, suspenso, pendente), esse status deve ser independente do soft delete.

## **8. O que muda no inventário de tabelas**

A seguir está a proposta de reorganização do seu conjunto de 64 tabelas.

Legenda: manter = preservar a tabela; alterar = ajustar estrutura ou relacionamentos; substituir = migrar para uma estrutura centralizada; criar = nova tabela.

| Tabela atual                        | Destino                                                                      |
| ----------------------------------- | ---------------------------------------------------------------------------- |
| `cad_clientes`                      | Alterar                                                                      |
| `cad_clientes_pf`                   | Substituir por `cad_pessoas_pf`                                              |
| `cad_clientes_pj`                   | Substituir por `cad_pessoas_pj`                                              |
| `cad_clientes_contatos`             | Substituir por `cad_pessoas_contatos`                                        |
| `cad_clientes_enderecos`            | Substituir por `cad_pessoas_enderecos`                                       |
| `cad_clientes_documentos`           | Substituir por `cad_pessoas_documentos`                                      |
| `cad_clientes_anexos`               | Substituir por `cad_pessoas_anexos`                                          |
| `cad_clientes_financeiro`           | Manter                                                                       |
| `cad_clientes_indicacoes`           | Manter e avaliar vínculo com pessoa indicadora                               |
| `cad_clientes_lgpd_consentimentos`  | Manter                                                                       |
| `cad_clientes_origens`              | Manter                                                                       |
| `cad_fornecedores`                  | Alterar                                                                      |
| `cad_fornecedores_contatos`         | Substituir por `cad_pessoas_contatos`                                        |
| `cad_fornecedores_enderecos`        | Substituir por `cad_pessoas_enderecos`                                       |
| `cad_fornecedores_representantes`   | Alterar para vínculo com pessoa                                              |
| `cad_fornecedores_documentos`       | Manter para documentos específicos da empresa                                |
| `cad_fornecedores_avaliacoes`       | Manter                                                                       |
| `cad_fornecedores_bancos`           | Manter                                                                       |
| `cad_fornecedores_certificacoes`    | Manter                                                                       |
| `cad_fornecedores_segmentos`        | Manter                                                                       |
| `cad_fornecedores_segmentos_rel`    | Manter                                                                       |
| `cad_mecanicos`                     | Alterar para especialização de prestador                                     |
| `cad_mecanicos_contatos`            | Substituir por `cad_pessoas_contatos`                                        |
| `cad_mecanicos_enderecos`           | Substituir por `cad_pessoas_enderecos`                                       |
| `cad_mecanicos_documentos`          | Migrar documentos pessoais para pessoas; manter os profissionais específicos |
| `cad_mecanicos_certificacoes`       | Manter                                                                       |
| `cad_mecanicos_disponibilidades`    | Manter                                                                       |
| `cad_mecanicos_especialidades`      | Manter                                                                       |
| `cad_mecanicos_especialidades_rel`  | Manter                                                                       |
| `cad_mecanicos_experiencias`        | Manter                                                                       |
| `cad_veiculos` e tabelas auxiliares | Manter e ajustar                                                             |
| Tabelas `est_*`                     | Manter e corrigir integridade                                                |
| Tabelas `fin_*`                     | Manter e revisar relacionamentos                                             |
| Tabelas `os_*`                      | Manter e corrigir integridade                                                |
| Tabelas `seg_*`                     | Manter independentes                                                         |

**Novas tabelas centrais:**

- `cad_pessoas`
- `cad_pessoas_pf`
- `cad_pessoas_pj`
- `cad_pessoas_contatos`
- `cad_pessoas_enderecos`
- `cad_pessoas_documentos`
- `cad_pessoas_anexos`
- `cad_prestadores`

O objetivo é diminuir redundância, não simplesmente diminuir o número de tabelas. Algumas tabelas continuarão existindo porque representam responsabilidades diferentes.

## **9. Plano de migração recomendado**

Como não há produção nem dados reais em uso, temos liberdade para fazer uma migração estrutural mais ampla. Ainda assim, eu seguiria uma sequência controlada para não quebrar a API e o Angular.

1. **Etapa 1 — Fechar o modelo**

   Definir entidades, atributos, cardinalidades, regras de negócio, índices e constraints. Aprovar o DER antes de implementar.
2. **Etapa 2 — Criar o núcleo de pessoas**

   Criar `cad_pessoas`, PF, PJ, contatos, endereços, documentos e anexos.
3. **Etapa 3 — Migrar clientes**

   Consolidar dados comuns e específicos, ajustar as FKs e manter as tabelas financeiras e de consentimentos.
4. **Etapa 4 — Migrar fornecedores**

   Centralizar identificação e contatos, transformar representantes em pessoas e preservar informações comerciais.
5. **Etapa 5 — Migrar prestadores e mecânicos**

   Criar o vínculo profissional, migrar dados pessoais e manter especialidades, disponibilidade, experiência e certificações.
6. **Etapa 6 — Ajustar módulos dependentes**

   Atualizar veículos, OS, estoque e financeiro para os novos relacionamentos e políticas de exclusão.
7. **Etapa 7 — Padronizar o banco**

   Renomear colunas, ajustar tipos, constraints, índices, defaults e política de soft delete.
8. **Etapa 8 — Atualizar a API**

   Revisar entidades, configurações do ORM, DTOs, repositórios, serviços e validações.
9. **Etapa 9 — Atualizar o Angular**

   Revisar formulários de clientes, fornecedores, mecânicos e representantes para refletir a estrutura centralizada.
10. **Etapa 10 — Validar**

    Testar cadastros PF/PJ, múltiplos papéis, OS, pagamentos, estoque, histórico, exclusão lógica e permissões.

Minha recomendação é não executar renomeações e exclusões de tabelas antigas até que a nova API esteja funcionando e os testes tenham sido aprovados.

## **10. Regras de integridade que precisam fazer parte do projeto**

Existem algumas regras que não são resolvidas apenas criando tabelas e chaves estrangeiras. Elas precisam estar documentadas e ser aplicadas pela API.

| Regra                                                                | Como garantir                        |
| -------------------------------------------------------------------- | ------------------------------------ |
| Pessoa PF possui extensão PF                                         | Validação de domínio e transação     |
| Pessoa PJ possui extensão PJ                                         | Validação de domínio e transação     |
| Pessoa não pode ser PF e PJ simultaneamente                          | Validação de domínio e transação     |
| Documento principal não pode se repetir                              | Índice único                         |
| Pessoa pode ter vários papéis                                        | Tabelas de papéis independentes      |
| Pessoa pode ter vários contatos                                      | Relacionamento 1:N                   |
| Pessoa pode ter vários endereços                                     | Relacionamento 1:N                   |
| Fornecedor pode ter vários representantes                            | Relacionamento 1:N                   |
| Mecânico precisa estar vinculado a prestador                         | FK obrigatória                       |
| Registros financeiros não podem desaparecer por exclusão de cadastro | FKs com `RESTRICT` e exclusão lógica |

Uma observação sobre os índices únicos: eles também consideram registros excluídos logicamente. Isso significa que, com o modelo apresentado, não será possível reutilizar um CPF/CNPJ ou um vínculo de representante simplesmente porque o registro anterior foi marcado como excluído. Eu considero isso desejável para documentos principais, mas para vínculos históricos precisamos definir se queremos reativação ou novo vínculo.

Também vale reforçar: as FKs não conseguem garantir sozinhas que uma pessoa `PF` tenha exatamente uma extensão PF e nenhuma PJ. Essa consistência deve ser protegida por uma operação transacional na aplicação, ou por uma estratégia adicional de banco, se quisermos impor a regra diretamente no MySQL.

## **11. Minha recomendação final**

Eu adotaria esta arquitetura como direção definitiva do banco:

1. `cad_pessoas` como núcleo de identificação.
2. `cad_pessoas_pf` e `cad_pessoas_pj` como extensões.
3. Clientes, fornecedores e prestadores como papéis independentes.
4. Mecânicos como especialização de prestadores.
5. Representantes como pessoas relacionadas a fornecedores.
6. Contatos, endereços, documentos e anexos centralizados.
7. Segurança independente do cadastro de pessoas.
8. Estoque, financeiro e ordens de serviço preservados como módulos de domínio.
9. Histórico operacional e financeiro protegido contra exclusão em cascata.
10. Padrão único de nomenclatura, tipos, índices e exclusão lógica.

**Não recomendo começar a alterar a API ou o Angular ainda.** Primeiro precisamos congelar o modelo lógico e o DER. Depois disso, produzimos o DDL completo de todas as tabelas, não apenas do núcleo cadastral.

## **12. Próxima entrega: modelo físico completo**

Minha proposta é dividir a implementação em três entregas revisáveis:

**Etapa 1 — DER definitivo**

Modelo lógico

Diagrama completo com as 64 tabelas atuais, novas tabelas, cardinalidades, PKs, FKs e relacionamentos revisados.

**Etapa 2 — DDL completo**

MySQL 8

Script de criação do banco inteiro, organizado por módulos, com índices, constraints, tipos, defaults e convenções padronizadas.

**Etapa 3 — Migração e diagnóstico**

Scripts SQL

Consultas para identificar inconsistências, scripts de migração, validação das relações e testes de integridade.

Eu começaria pela Etapa 1, porque ela permite revisar a arquitetura sem comprometer a implementação atual.

**Uma última decisão que precisamos fechar antes de gerar o DER:** uma mesma pessoa poderá ter mais de um vínculo profissional com a oficina, por exemplo, atuar como mecânico e também como eletricista?

Minha recomendação é permitir. Nesse caso, `cad_prestadores` representa o vínculo profissional e `cad_mecanicos` é apenas uma de suas especializações. Isso deixa o modelo preparado para crescer sem precisar remodelar o cadastro novamente.

**************************************

Perfeito. Então vamos considerar que **um mecânico pode ter várias especializações e executar serviços de acordo com cada uma delas**. Por exemplo:

- João é cadastrado como mecânico.
- Possui as especializações: mecânica geral, elétrica de motocicletas e injeção eletrônica.
- Pode ser selecionado em uma Ordem de Serviço para executar um serviço elétrico, mesmo que seu cadastro principal seja de mecânico.

Isso define uma decisão importante para o modelo: **as atividades profissionais não devem ficar limitadas à tabela&#x20;**`cad_mecanicos`. Vamos criar um catálogo de atividades e relacioná-lo aos prestadores.

Assim, no futuro, podemos cadastrar eletricistas, funileiros, pintores e outros profissionais sem precisar criar uma tabela específica para cada profissão.

# **Etapa 1 — DER definitivo do Oficina Motos**

## **1.1. Premissas do modelo**

O DER será construído com estas decisões:

| Decisão            | Regra adotada                                             |
| ------------------ | --------------------------------------------------------- |
| Pessoa             | Cadastro central, independente dos papéis                 |
| Cliente            | Uma pessoa pode ser cliente                               |
| Fornecedor         | Uma pessoa pode ser fornecedor                            |
| Prestador          | Uma pessoa pode prestar serviços à oficina                |
| Mecânico           | Especialização de um prestador                            |
| Especialidades     | Um prestador pode ter várias atividades profissionais     |
| Representante      | Deve ser uma pessoa cadastrada, vinculada a um fornecedor |
| Usuário do sistema | Continua independente de `cad_pessoas`                    |
| Histórico          | Não deve ser apagado junto com o cadastro principal       |
| Exclusão           | Preferência por inativação e exclusão lógica              |

Uma pessoa poderá acumular papéis. Por exemplo, uma pessoa pode ser cliente e também prestador da oficina.

## **1.2. Núcleo de cadastros**

O núcleo central será responsável por identificar pessoas e seus diferentes vínculos.

\#chatgpt-mermaid-\_r_3aq\_{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;fill:rgb(237, 237, 237);}@keyframes edge-animation-frame{from{stroke-dashoffset:0;}}@keyframes dash{to{stroke-dashoffset:0;}}#chatgpt-mermaid-\_r_3aq\_ .edge-animation-slow{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 50s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_3aq\_ .edge-animation-fast{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 20s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_3aq\_ .error-icon{fill:rgb(48, 48, 48);}#chatgpt-mermaid-\_r_3aq\_ .error-text{fill:rgb(237, 237, 237);stroke:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3aq\_ .edge-thickness-normal{stroke-width:1px;}#chatgpt-mermaid-\_r_3aq\_ .edge-thickness-thick{stroke-width:3.5px;}#chatgpt-mermaid-\_r_3aq\_ .edge-pattern-solid{stroke-dasharray:0;}#chatgpt-mermaid-\_r_3aq\_ .edge-thickness-invisible{stroke-width:0;fill:none;}#chatgpt-mermaid-\_r_3aq\_ .edge-pattern-dashed{stroke-dasharray:3;}#chatgpt-mermaid-\_r_3aq\_ .edge-pattern-dotted{stroke-dasharray:2;}#chatgpt-mermaid-\_r_3aq\_ .marker{fill:rgb(175, 175, 175);stroke:rgb(175, 175, 175);}#chatgpt-mermaid-\_r_3aq\_ .marker.cross{stroke:rgb(175, 175, 175);}#chatgpt-mermaid-\_r_3aq\_ svg{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;}#chatgpt-mermaid-\_r_3aq\_ p{margin:0;}#chatgpt-mermaid-\_r_3aq\_ .entityBox{fill:rgb(19, 33, 54);stroke:rgb(31, 78, 148);}#chatgpt-mermaid-\_r_3aq\_ .relationshipLabelBox{fill:rgb(48, 48, 48);opacity:0.7;background-color:rgb(48, 48, 48);}#chatgpt-mermaid-\_r_3aq\_ .relationshipLabelBox rect{opacity:0.5;}#chatgpt-mermaid-\_r_3aq\_ .labelBkg{background-color:rgba(48, 48, 48, 0.5);}#chatgpt-mermaid-\_r_3aq\_ .edgeLabel{background-color:rgb(14, 14, 14);}#chatgpt-mermaid-\_r_3aq\_ .edgeLabel .label rect{fill:rgb(14, 14, 14);}#chatgpt-mermaid-\_r_3aq\_ .edgeLabel .label text{fill:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3aq\_ .edgeLabel .label{fill:rgb(31, 78, 148);font-size:14px;}#chatgpt-mermaid-\_r_3aq\_ .label{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";color:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3aq\_ .edge-pattern-dashed{stroke-dasharray:8,8;}#chatgpt-mermaid-\_r_3aq\_ .node rect,#chatgpt-mermaid-\_r_3aq\_ .node circle,#chatgpt-mermaid-\_r_3aq\_ .node ellipse,#chatgpt-mermaid-\_r_3aq\_ .node polygon{fill:rgb(19, 33, 54);stroke:rgb(31, 78, 148);stroke-width:1px;}#chatgpt-mermaid-\_r_3aq\_ .relationshipLine{stroke:rgb(175, 175, 175);stroke-width:1px;fill:none;}#chatgpt-mermaid-\_r_3aq\_ .marker{fill:none!important;stroke:rgb(175, 175, 175)!important;stroke-width:1;}#chatgpt-mermaid-\_r_3aq\_ [data-look=neo].labelBkg{background-color:rgba(48, 48, 48, 0.5);}#chatgpt-mermaid-\_r_3aq\_ .node .neo-node{stroke:rgb(31, 78, 148);}#chatgpt-mermaid-\_r_3aq\_ [data-look="neo"].node rect,#chatgpt-mermaid-\_r_3aq\_ [data-look="neo"].cluster rect,#chatgpt-mermaid-\_r_3aq\_ [data-look="neo"].node polygon{stroke:url(#chatgpt-mermaid-\_r_3aq\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3aq\_ [data-look="neo"].swimlane.cluster rect{filter:none;}#chatgpt-mermaid-\_r_3aq\_ [data-look="neo"].node path{stroke:url(#chatgpt-mermaid-\_r_3aq\_-gradient);stroke-width:1px;}#chatgpt-mermaid-\_r_3aq\_ [data-look="neo"].node .outer-path{filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3aq\_ [data-look="neo"].node .neo-line path{stroke:rgb(31, 78, 148);filter:none;}#chatgpt-mermaid-\_r_3aq\_ [data-look="neo"].node circle{stroke:url(#chatgpt-mermaid-\_r_3aq\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3aq\_ [data-look="neo"].node circle .state-start{fill:#000000;}#chatgpt-mermaid-\_r_3aq\_ [data-look="neo"].icon-shape .icon{fill:url(#chatgpt-mermaid-\_r_3aq\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3aq\_ [data-look="neo"].icon-shape .icon-neo path{stroke:url(#chatgpt-mermaid-\_r_3aq\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3aq\_ :root{--mermaid-font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";}CAD_PESSOASbigintidPKenumtipo_pessoavarchardocumentoUKvarcharnomevarcharnome_exibicaobooleanativoCAD_PESSOAS_PFbigintpessoa_idPK,FKdatedata_nascimentovarcharrgCAD_PESSOAS_PJbigintpessoa_idPK,FKvarcharrazao_socialvarcharnome_fantasiavarcharinscricao_estadualCAD_PESSOAS_CONTATOSCAD_PESSOAS_ENDERECOSCAD_PESSOAS_DOCUMENTOSCAD_PESSOAS_ANEXOSCAD_CLIENTESbigintidPKbigintpessoa_idFK,UKbigintorigem_idFKvarcharcodigovarcharstatusCAD_FORNECEDORESbigintidPKbigintpessoa_idFK,UKbigintsegmento_principal_idFKvarcharcodigovarcharstatusCAD_PRESTADORESbigintidPKbigintpessoa_idFK,UKvarchartipo_vinculovarcharstatusCAD_MECANICOSbigintidPKbigintprestador_idFK,UKvarcharniveldecimalvalor_horaCAD_PRESTADORES_ATIVIDADESbigintidPKbigintprestador_idFKbigintatividade_idFKvarcharnivelbooleanprincipalCAD_ATIVIDADES_PROFISSIONAISbigintidPKvarcharcodigoUKvarcharnomebooleanativoCAD_FORNECEDORES_REPRESENTANTESCAD_VEICULOSpossuipossuipossuipossuipossuipossuiassume_papelassume_papelassume_papelespecializaexecutaclassificapossuirepresentapossui

**Ponto importante sobre as especializações:** a relação `CAD_PRESTADORES_ATIVIDADES` permite que o mesmo profissional tenha várias atividades. A atividade "Elétrica de Motocicletas", por exemplo, não precisa ser uma profissão ou um cadastro separado.

A tabela `CAD_MECANICOS` continua existindo para guardar informações específicas de mecânicos. Já as atividades profissionais indicam quais serviços aquele prestador está apto a executar.

## **1.3. Módulo de clientes e veículos**

O cliente será um papel associado a uma pessoa. Seus dados de contato, endereço e documentos ficarão centralizados no cadastro de pessoas.

Relacionamentos:

- Uma pessoa pode ser cliente.
- Um cliente pode possuir vários veículos.
- Um veículo pertence a um cliente.
- Marca e modelo serão mantidos em tabelas de referência.

Tabelas envolvidas:

- `cad_clientes`
- `cad_clientes_origens`
- `cad_clientes_financeiro`
- `cad_clientes_indicacoes`
- `cad_clientes_lgpd_consentimentos`
- `cad_veiculos`
- `cad_veiculos_marcas`
- `cad_veiculos_modelos`

As tabelas `cad_clientes_pf`, `cad_clientes_pj`, `cad_clientes_contatos`, `cad_clientes_enderecos`, `cad_clientes_documentos` e `cad_clientes_anexos` terão suas responsabilidades transferidas para as tabelas compartilhadas de pessoas, evitando duplicidade.

## **1.4. Módulo de fornecedores**

O fornecedor também será um papel de uma pessoa.

O fornecedor poderá ter vários representantes, e cada representante será uma pessoa cadastrada.

\#chatgpt-mermaid-\_r_3b1\_{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;fill:rgb(237, 237, 237);}@keyframes edge-animation-frame{from{stroke-dashoffset:0;}}@keyframes dash{to{stroke-dashoffset:0;}}#chatgpt-mermaid-\_r_3b1\_ .edge-animation-slow{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 50s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_3b1\_ .edge-animation-fast{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 20s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_3b1\_ .error-icon{fill:rgb(48, 48, 48);}#chatgpt-mermaid-\_r_3b1\_ .error-text{fill:rgb(237, 237, 237);stroke:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3b1\_ .edge-thickness-normal{stroke-width:1px;}#chatgpt-mermaid-\_r_3b1\_ .edge-thickness-thick{stroke-width:3.5px;}#chatgpt-mermaid-\_r_3b1\_ .edge-pattern-solid{stroke-dasharray:0;}#chatgpt-mermaid-\_r_3b1\_ .edge-thickness-invisible{stroke-width:0;fill:none;}#chatgpt-mermaid-\_r_3b1\_ .edge-pattern-dashed{stroke-dasharray:3;}#chatgpt-mermaid-\_r_3b1\_ .edge-pattern-dotted{stroke-dasharray:2;}#chatgpt-mermaid-\_r_3b1\_ .marker{fill:rgb(175, 175, 175);stroke:rgb(175, 175, 175);}#chatgpt-mermaid-\_r_3b1\_ .marker.cross{stroke:rgb(175, 175, 175);}#chatgpt-mermaid-\_r_3b1\_ svg{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;}#chatgpt-mermaid-\_r_3b1\_ p{margin:0;}#chatgpt-mermaid-\_r_3b1\_ .entityBox{fill:rgb(19, 33, 54);stroke:rgb(31, 78, 148);}#chatgpt-mermaid-\_r_3b1\_ .relationshipLabelBox{fill:rgb(48, 48, 48);opacity:0.7;background-color:rgb(48, 48, 48);}#chatgpt-mermaid-\_r_3b1\_ .relationshipLabelBox rect{opacity:0.5;}#chatgpt-mermaid-\_r_3b1\_ .labelBkg{background-color:rgba(48, 48, 48, 0.5);}#chatgpt-mermaid-\_r_3b1\_ .edgeLabel{background-color:rgb(14, 14, 14);}#chatgpt-mermaid-\_r_3b1\_ .edgeLabel .label rect{fill:rgb(14, 14, 14);}#chatgpt-mermaid-\_r_3b1\_ .edgeLabel .label text{fill:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3b1\_ .edgeLabel .label{fill:rgb(31, 78, 148);font-size:14px;}#chatgpt-mermaid-\_r_3b1\_ .label{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";color:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3b1\_ .edge-pattern-dashed{stroke-dasharray:8,8;}#chatgpt-mermaid-\_r_3b1\_ .node rect,#chatgpt-mermaid-\_r_3b1\_ .node circle,#chatgpt-mermaid-\_r_3b1\_ .node ellipse,#chatgpt-mermaid-\_r_3b1\_ .node polygon{fill:rgb(19, 33, 54);stroke:rgb(31, 78, 148);stroke-width:1px;}#chatgpt-mermaid-\_r_3b1\_ .relationshipLine{stroke:rgb(175, 175, 175);stroke-width:1px;fill:none;}#chatgpt-mermaid-\_r_3b1\_ .marker{fill:none!important;stroke:rgb(175, 175, 175)!important;stroke-width:1;}#chatgpt-mermaid-\_r_3b1\_ [data-look=neo].labelBkg{background-color:rgba(48, 48, 48, 0.5);}#chatgpt-mermaid-\_r_3b1\_ .node .neo-node{stroke:rgb(31, 78, 148);}#chatgpt-mermaid-\_r_3b1\_ [data-look="neo"].node rect,#chatgpt-mermaid-\_r_3b1\_ [data-look="neo"].cluster rect,#chatgpt-mermaid-\_r_3b1\_ [data-look="neo"].node polygon{stroke:url(#chatgpt-mermaid-\_r_3b1\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3b1\_ [data-look="neo"].swimlane.cluster rect{filter:none;}#chatgpt-mermaid-\_r_3b1\_ [data-look="neo"].node path{stroke:url(#chatgpt-mermaid-\_r_3b1\_-gradient);stroke-width:1px;}#chatgpt-mermaid-\_r_3b1\_ [data-look="neo"].node .outer-path{filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3b1\_ [data-look="neo"].node .neo-line path{stroke:rgb(31, 78, 148);filter:none;}#chatgpt-mermaid-\_r_3b1\_ [data-look="neo"].node circle{stroke:url(#chatgpt-mermaid-\_r_3b1\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3b1\_ [data-look="neo"].node circle .state-start{fill:#000000;}#chatgpt-mermaid-\_r_3b1\_ [data-look="neo"].icon-shape .icon{fill:url(#chatgpt-mermaid-\_r_3b1\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3b1\_ [data-look="neo"].icon-shape .icon-neo path{stroke:url(#chatgpt-mermaid-\_r_3b1\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3b1\_ :root{--mermaid-font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";}CAD_FORNECEDORESbigintidPKbigintpessoa_idFKbigintsegmento_principal_idFKvarcharcodigovarcharstatusdecimalnota_mediaCAD_FORNECEDORES_REPRESENTANTESbigintidPKbigintfornecedor_idFKbigintpessoa_idFKvarcharcargobooleanprincipalCAD_PESSOASCAD_FORNECEDORES_SEGMENTOSbigintidPKvarcharcodigovarcharnomeCAD_FORNECEDORES_SEGMENTOS_RELbigintidPKbigintfornecedor_idFKbigintsegmento_idFKCAD_FORNECEDORES_AVALIACOESCAD_FORNECEDORES_BANCOSCAD_FORNECEDORES_CERTIFICACOESpossuirepresentaclassificapossuiclassificarecebepossuipossui

As informações de contato, endereço e documentos do fornecedor também serão centralizadas em `cad_pessoas_contatos`, `cad_pessoas_enderecos` e `cad_pessoas_documentos`.

## **1.5. Módulo de Ordens de Serviço**

Este é um dos módulos mais importantes, pois conecta clientes, veículos, prestadores, estoque e financeiro.

\#chatgpt-mermaid-\_r_3b8\_{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;fill:rgb(237, 237, 237);}@keyframes edge-animation-frame{from{stroke-dashoffset:0;}}@keyframes dash{to{stroke-dashoffset:0;}}#chatgpt-mermaid-\_r_3b8\_ .edge-animation-slow{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 50s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_3b8\_ .edge-animation-fast{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 20s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_3b8\_ .error-icon{fill:rgb(48, 48, 48);}#chatgpt-mermaid-\_r_3b8\_ .error-text{fill:rgb(237, 237, 237);stroke:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3b8\_ .edge-thickness-normal{stroke-width:1px;}#chatgpt-mermaid-\_r_3b8\_ .edge-thickness-thick{stroke-width:3.5px;}#chatgpt-mermaid-\_r_3b8\_ .edge-pattern-solid{stroke-dasharray:0;}#chatgpt-mermaid-\_r_3b8\_ .edge-thickness-invisible{stroke-width:0;fill:none;}#chatgpt-mermaid-\_r_3b8\_ .edge-pattern-dashed{stroke-dasharray:3;}#chatgpt-mermaid-\_r_3b8\_ .edge-pattern-dotted{stroke-dasharray:2;}#chatgpt-mermaid-\_r_3b8\_ .marker{fill:rgb(175, 175, 175);stroke:rgb(175, 175, 175);}#chatgpt-mermaid-\_r_3b8\_ .marker.cross{stroke:rgb(175, 175, 175);}#chatgpt-mermaid-\_r_3b8\_ svg{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;}#chatgpt-mermaid-\_r_3b8\_ p{margin:0;}#chatgpt-mermaid-\_r_3b8\_ .entityBox{fill:rgb(19, 33, 54);stroke:rgb(31, 78, 148);}#chatgpt-mermaid-\_r_3b8\_ .relationshipLabelBox{fill:rgb(48, 48, 48);opacity:0.7;background-color:rgb(48, 48, 48);}#chatgpt-mermaid-\_r_3b8\_ .relationshipLabelBox rect{opacity:0.5;}#chatgpt-mermaid-\_r_3b8\_ .labelBkg{background-color:rgba(48, 48, 48, 0.5);}#chatgpt-mermaid-\_r_3b8\_ .edgeLabel{background-color:rgb(14, 14, 14);}#chatgpt-mermaid-\_r_3b8\_ .edgeLabel .label rect{fill:rgb(14, 14, 14);}#chatgpt-mermaid-\_r_3b8\_ .edgeLabel .label text{fill:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3b8\_ .edgeLabel .label{fill:rgb(31, 78, 148);font-size:14px;}#chatgpt-mermaid-\_r_3b8\_ .label{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";color:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3b8\_ .edge-pattern-dashed{stroke-dasharray:8,8;}#chatgpt-mermaid-\_r_3b8\_ .node rect,#chatgpt-mermaid-\_r_3b8\_ .node circle,#chatgpt-mermaid-\_r_3b8\_ .node ellipse,#chatgpt-mermaid-\_r_3b8\_ .node polygon{fill:rgb(19, 33, 54);stroke:rgb(31, 78, 148);stroke-width:1px;}#chatgpt-mermaid-\_r_3b8\_ .relationshipLine{stroke:rgb(175, 175, 175);stroke-width:1px;fill:none;}#chatgpt-mermaid-\_r_3b8\_ .marker{fill:none!important;stroke:rgb(175, 175, 175)!important;stroke-width:1;}#chatgpt-mermaid-\_r_3b8\_ [data-look=neo].labelBkg{background-color:rgba(48, 48, 48, 0.5);}#chatgpt-mermaid-\_r_3b8\_ .node .neo-node{stroke:rgb(31, 78, 148);}#chatgpt-mermaid-\_r_3b8\_ [data-look="neo"].node rect,#chatgpt-mermaid-\_r_3b8\_ [data-look="neo"].cluster rect,#chatgpt-mermaid-\_r_3b8\_ [data-look="neo"].node polygon{stroke:url(#chatgpt-mermaid-\_r_3b8\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3b8\_ [data-look="neo"].swimlane.cluster rect{filter:none;}#chatgpt-mermaid-\_r_3b8\_ [data-look="neo"].node path{stroke:url(#chatgpt-mermaid-\_r_3b8\_-gradient);stroke-width:1px;}#chatgpt-mermaid-\_r_3b8\_ [data-look="neo"].node .outer-path{filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3b8\_ [data-look="neo"].node .neo-line path{stroke:rgb(31, 78, 148);filter:none;}#chatgpt-mermaid-\_r_3b8\_ [data-look="neo"].node circle{stroke:url(#chatgpt-mermaid-\_r_3b8\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3b8\_ [data-look="neo"].node circle .state-start{fill:#000000;}#chatgpt-mermaid-\_r_3b8\_ [data-look="neo"].icon-shape .icon{fill:url(#chatgpt-mermaid-\_r_3b8\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3b8\_ [data-look="neo"].icon-shape .icon-neo path{stroke:url(#chatgpt-mermaid-\_r_3b8\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3b8\_ :root{--mermaid-font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";}CAD_CLIENTESOS_ORDENSbigintidPKbigintcliente_idFKbigintveiculo_idFKbigintmecanico_idFKvarcharnumerovarcharstatusdatetimedata_aberturadatetimedata_fechamentodecimalvalor_totalCAD_VEICULOSCAD_MECANICOSOS_ITENSbigintidPKbigintordem_servico_idFKbigintpeca_idFKbigintprestador_idFKbigintatividade_idFKvarchartipovarchardescricaodecimalquantidadedecimalvalor_unitarioOS_ANEXOSOS_CHECKLISTSOS_OBSERVACOESOS_AVALIACOESOS_ORDENS_HISTORICOOS_PAGAMENTOSbigintidPKbigintordem_servico_idFKbigintpagamento_idFKdecimalvalorCAD_PRESTADORESCAD_ATIVIDADES_PROFISSIONAISEST_PECASsolicitareceberesponsavelpossuipossuipossuipossuireceberegistrapossuiexecutaclassificautiliza

**Uma mudança importante em relação ao modelo atual:** o responsável geral pela OS pode continuar sendo um mecânico, mas cada item de serviço poderá apontar para o prestador que efetivamente o executou e para a atividade correspondente.

Exemplo:

| Serviço na OS        | Prestador | Atividade      |
| -------------------- | --------- | -------------- |
| Revisão geral        | João      | Mecânica geral |
| Diagnóstico elétrico | João      | Elétrica       |
| Troca de relação     | Carlos    | Transmissão    |

Isso permite registrar quem executou cada serviço, sem obrigar que todos os serviços de uma OS sejam realizados pelo mesmo mecânico.

## **1.6. Módulo de estoque**

O estoque permanece independente dos cadastros, mas se relaciona com fornecedores e Ordens de Serviço.

Tabelas:

- `est_categorias`
- `est_fabricantes`
- `est_localizacoes`
- `est_pecas`
- `est_pecas_anexos`
- `est_pecas_fornecedores`
- `est_pecas_historico`
- `est_movimentacoes`

Relacionamentos principais:

- Uma categoria classifica várias peças.
- Um fabricante pode produzir várias peças.
- Uma localização pode armazenar várias peças.
- Uma peça pode ter vários fornecedores.
- Uma peça pode ter várias movimentações.
- Uma peça pode ter vários registros de histórico.
- Uma peça pode aparecer em vários itens de OS.

## **1.7. Módulo financeiro**

O financeiro continuará separado dos cadastros e da Ordem de Serviço.

Tabelas:

- `fin_anexos`
- `fin_contas_pagar`
- `fin_contas_receber`
- `fin_historico`
- `fin_lancamentos`
- `fin_metodos_pagamento`
- `fin_pagamentos`

Relacionamentos principais:

- Um fornecedor pode estar associado a várias contas a pagar.
- Um cliente pode estar associado a várias contas a receber.
- Um método de pagamento pode ser utilizado em vários pagamentos e lançamentos financeiros.
- Um pagamento pode possuir anexos.
- Contas a pagar e receber podem possuir anexos.
- O histórico registra alterações financeiras.

A tabela `fin_historico` continuará podendo registrar diferentes entidades, mas sua referência polimórfica precisará ser documentada, pois não possui uma FK tradicional para todas as entidades.

## **1.8. Módulo de segurança**

O módulo de segurança permanece independente do cadastro de pessoas, conforme sua decisão.

Tabelas:

- `seg_usuarios`
- `seg_refresh_tokens`
- `seg_perfis`
- `seg_permissoes`
- `seg_modulos`
- `seg_perfis_permissoes`
- `seg_usuarios_perfis`
- `seg_audit_log`

Relacionamentos:

- Um usuário pode possuir vários perfis.
- Um perfil pode ser atribuído a vários usuários.
- Um perfil pode possuir várias permissões.
- Uma permissão pertence a um módulo.
- Um módulo pode possuir módulos filhos.
- Um usuário pode possuir vários refresh tokens.
- O log de auditoria pode referenciar o usuário responsável.

apenas as tabelas atuais, mas também as melhorias necessárias para deixar a estrutura sustentável.

## **1.9. Visão geral do relacionamento entre os módulos**

Este é o mapa conceitual de como os módulos se conectam:

\#chatgpt-mermaid-\_r_3bf\_{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;fill:rgb(237, 237, 237);}@keyframes edge-animation-frame{from{stroke-dashoffset:0;}}@keyframes dash{to{stroke-dashoffset:0;}}#chatgpt-mermaid-\_r_3bf\_ .edge-animation-slow{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 50s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_3bf\_ .edge-animation-fast{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 20s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_3bf\_ .error-icon{fill:rgb(48, 48, 48);}#chatgpt-mermaid-\_r_3bf\_ .error-text{fill:rgb(237, 237, 237);stroke:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3bf\_ .edge-thickness-normal{stroke-width:1px;}#chatgpt-mermaid-\_r_3bf\_ .edge-thickness-thick{stroke-width:3.5px;}#chatgpt-mermaid-\_r_3bf\_ .edge-pattern-solid{stroke-dasharray:0;}#chatgpt-mermaid-\_r_3bf\_ .edge-thickness-invisible{stroke-width:0;fill:none;}#chatgpt-mermaid-\_r_3bf\_ .edge-pattern-dashed{stroke-dasharray:3;}#chatgpt-mermaid-\_r_3bf\_ .edge-pattern-dotted{stroke-dasharray:2;}#chatgpt-mermaid-\_r_3bf\_ .marker{fill:rgb(175, 175, 175);stroke:rgb(175, 175, 175);}#chatgpt-mermaid-\_r_3bf\_ .marker.cross{stroke:rgb(175, 175, 175);}#chatgpt-mermaid-\_r_3bf\_ svg{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;}#chatgpt-mermaid-\_r_3bf\_ p{margin:0;}#chatgpt-mermaid-\_r_3bf\_ .label{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";color:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3bf\_ .cluster-label text{fill:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3bf\_ .cluster-label span{color:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3bf\_ .cluster-label span p{background-color:transparent;}#chatgpt-mermaid-\_r_3bf\_ .label text,#chatgpt-mermaid-\_r_3bf\_ span{fill:rgb(237, 237, 237);color:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3bf\_ .node rect,#chatgpt-mermaid-\_r_3bf\_ .node circle,#chatgpt-mermaid-\_r_3bf\_ .node ellipse,#chatgpt-mermaid-\_r_3bf\_ .node polygon,#chatgpt-mermaid-\_r_3bf\_ .node path{fill:rgb(19, 33, 54);stroke:rgb(31, 78, 148);stroke-width:1px;}#chatgpt-mermaid-\_r_3bf\_ .rough-node .label text,#chatgpt-mermaid-\_r_3bf\_ .node .label text,#chatgpt-mermaid-\_r_3bf\_ .image-shape .label,#chatgpt-mermaid-\_r_3bf\_ .icon-shape .label{text-anchor:middle;}#chatgpt-mermaid-\_r_3bf\_ .node .katex path{fill:#000;stroke:#000;stroke-width:1px;}#chatgpt-mermaid-\_r_3bf\_ .rough-node .label,#chatgpt-mermaid-\_r_3bf\_ .node .label,#chatgpt-mermaid-\_r_3bf\_ .image-shape .label,#chatgpt-mermaid-\_r_3bf\_ .icon-shape .label{text-align:center;}#chatgpt-mermaid-\_r_3bf\_ .node.clickable{cursor:pointer;}#chatgpt-mermaid-\_r_3bf\_ .root .anchor path{fill:rgb(175, 175, 175)!important;stroke-width:0;stroke:rgb(175, 175, 175);}#chatgpt-mermaid-\_r_3bf\_ .arrowheadPath{fill:rgb(175, 175, 175);}#chatgpt-mermaid-\_r_3bf\_ .edgePath .path{stroke:rgb(175, 175, 175);stroke-width:1px;}#chatgpt-mermaid-\_r_3bf\_ .flowchart-link{stroke:rgb(175, 175, 175);fill:none;}#chatgpt-mermaid-\_r_3bf\_ .edgeLabel{background-color:rgb(14, 14, 14);text-align:center;}#chatgpt-mermaid-\_r_3bf\_ .edgeLabel p{background-color:rgb(14, 14, 14);}#chatgpt-mermaid-\_r_3bf\_ .edgeLabel rect{opacity:0.5;background-color:rgb(14, 14, 14);fill:rgb(14, 14, 14);}#chatgpt-mermaid-\_r_3bf\_ .labelBkg{background-color:rgba(14, 14, 14, 0.5);}#chatgpt-mermaid-\_r_3bf\_ .cluster rect{fill:rgb(48, 48, 48);stroke:rgba(255, 255, 255, 0.15);stroke-width:1px;}#chatgpt-mermaid-\_r_3bf\_ .cluster text{fill:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3bf\_ .cluster span{color:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3bf\_ div.mermaidTooltip{position:absolute;text-align:center;max-width:200px;padding:2px;font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:12px;background:rgb(48, 48, 48);border:1px solid rgba(255, 255, 255, 0.15);border-radius:2px;pointer-events:none;z-index:100;}#chatgpt-mermaid-\_r_3bf\_ .flowchartTitleText{text-anchor:middle;font-size:18px;fill:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3bf\_ rect.text{fill:none;stroke-width:0;}#chatgpt-mermaid-\_r_3bf\_ .icon-shape,#chatgpt-mermaid-\_r_3bf\_ .image-shape{background-color:rgb(14, 14, 14);text-align:center;}#chatgpt-mermaid-\_r_3bf\_ .icon-shape p,#chatgpt-mermaid-\_r_3bf\_ .image-shape p{background-color:rgb(14, 14, 14);padding:2px;}#chatgpt-mermaid-\_r_3bf\_ .icon-shape .label rect,#chatgpt-mermaid-\_r_3bf\_ .image-shape .label rect{opacity:0.5;background-color:rgb(14, 14, 14);fill:rgb(14, 14, 14);}#chatgpt-mermaid-\_r_3bf\_ .label-icon{display:inline-block;height:1em;overflow:visible;vertical-align:-0.125em;}#chatgpt-mermaid-\_r_3bf\_ .node .label-icon path{fill:currentColor;stroke:revert;stroke-width:revert;}#chatgpt-mermaid-\_r_3bf\_ .node .neo-node{stroke:rgb(31, 78, 148);}#chatgpt-mermaid-\_r_3bf\_ [data-look="neo"].node rect,#chatgpt-mermaid-\_r_3bf\_ [data-look="neo"].cluster rect,#chatgpt-mermaid-\_r_3bf\_ [data-look="neo"].node polygon{stroke:url(#chatgpt-mermaid-\_r_3bf\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3bf\_ [data-look="neo"].swimlane.cluster rect{filter:none;}#chatgpt-mermaid-\_r_3bf\_ [data-look="neo"].node path{stroke:url(#chatgpt-mermaid-\_r_3bf\_-gradient);stroke-width:1px;}#chatgpt-mermaid-\_r_3bf\_ [data-look="neo"].node .outer-path{filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3bf\_ [data-look="neo"].node .neo-line path{stroke:rgb(31, 78, 148);filter:none;}#chatgpt-mermaid-\_r_3bf\_ [data-look="neo"].node circle{stroke:url(#chatgpt-mermaid-\_r_3bf\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3bf\_ [data-look="neo"].node circle .state-start{fill:#000000;}#chatgpt-mermaid-\_r_3bf\_ [data-look="neo"].icon-shape .icon{fill:url(#chatgpt-mermaid-\_r_3bf\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3bf\_ [data-look="neo"].icon-shape .icon-neo path{stroke:url(#chatgpt-mermaid-\_r_3bf\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3bf\_ .node text{font-size:14px;font-weight:600;letter-spacing:normal;fill:rgb(153, 206, 255);}#chatgpt-mermaid-\_r_3bf\_ .edgeLabels text{font-size:13px;font-weight:600;letter-spacing:-0.08px;fill:rgb(153, 206, 255);}#chatgpt-mermaid-\_r_3bf\_ .node tspan[font-weight="normal"],#chatgpt-mermaid-\_r_3bf\_ .edgeLabels tspan[font-weight="normal"]{font-weight:600;}#chatgpt-mermaid-\_r_3bf\_ .edgeLabel .label rect{opacity:1;rx:13px;ry:13px;fill:rgb(0, 14, 26);stroke:rgb(26, 62, 95);stroke-width:1px;}#chatgpt-mermaid-\_r_3bf\_ .node rect,#chatgpt-mermaid-\_r_3bf\_ .node circle,#chatgpt-mermaid-\_r_3bf\_ .node ellipse,#chatgpt-mermaid-\_r_3bf\_ .node polygon,#chatgpt-mermaid-\_r_3bf\_ .node path{fill:rgb(0, 40, 77);stroke:rgba(255, 255, 255, 0.1);stroke-width:1px;}#chatgpt-mermaid-\_r_3bf\_ .node rect{rx:16px;ry:16px;}#chatgpt-mermaid-\_r_3bf\_ .mermaid-decision .label-container{fill:rgb(0, 14, 26);stroke:rgb(26, 62, 95);stroke-dasharray:2,2;}#chatgpt-mermaid-\_r_3bf\_ .edgePaths .flowchart-link{stroke:rgb(175, 175, 175);stroke-width:1px;stroke-linecap:round;stroke-linejoin:round;}#chatgpt-mermaid-\_r_3bf\_ .marker{fill:rgb(175, 175, 175);stroke:rgb(175, 175, 175);}#chatgpt-mermaid-\_r_3bf\_ :root{--mermaid-font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";}SEGURANÇAFINANCEIROESTOQUEORDENS DE SERVIÇOCADASTROSUsuáriosPerfisPermissõesAuditoriaContas a pagarContas a receberPagamentosLançamentosPeçasMovimentaçõesHistórico de peçasOrdens de ServiçoItens da OSHistórico da OSAnexos e checklistsPessoasClientesFornecedoresPrestadoresMecânicosAtividades profissionaisVeículosRepresentantes

## **1.10. Destino das tabelas atuais**

O objetivo não é simplesmente apagar tabelas antigas. É consolidar responsabilidades e preservar os dados que possuem valor para o negócio.

| Estrutura atual                                      | Destino proposto                                                    |
| ---------------------------------------------------- | ------------------------------------------------------------------- |
| `cad_clientes_pf`                                    | Incorporar em `cad_pessoas_pf`                                      |
| `cad_clientes_pj`                                    | Incorporar em `cad_pessoas_pj`                                      |
| `cad_clientes_contatos`                              | Migrar para `cad_pessoas_contatos`                                  |
| `cad_clientes_enderecos`                             | Migrar para `cad_pessoas_enderecos`                                 |
| `cad_clientes_documentos`                            | Migrar para `cad_pessoas_documentos`                                |
| `cad_clientes_anexos`                                | Migrar para `cad_pessoas_anexos`, quando forem documentos da pessoa |
| `cad_fornecedores_contatos`                          | Migrar para contatos da pessoa                                      |
| `cad_fornecedores_enderecos`                         | Migrar para endereços da pessoa                                     |
| `cad_fornecedores_documentos`                        | Migrar para documentos da pessoa                                    |
| `cad_fornecedores_representantes`                    | Reestruturar para usar `pessoa_id`                                  |
| `cad_mecanicos_contatos`                             | Migrar para contatos da pessoa                                      |
| `cad_mecanicos_enderecos`                            | Migrar para endereços da pessoa                                     |
| `cad_mecanicos_documentos`                           | Migrar para documentos da pessoa                                    |
| `cad_mecanicos_especialidades`                       | Generalizar para `cad_atividades_profissionais`                     |
| `cad_mecanicos_especialidades_rel`                   | Generalizar para `cad_prestadores_atividades`                       |
| `cad_mecanicos`                                      | Manter como especialização de `cad_prestadores`                     |
| Demais tabelas de clientes, fornecedores e mecânicos | Preservar e ajustar suas FKs conforme o novo núcleo                 |

As tabelas de estoque, financeiro, OS e segurança permanecem em seus respectivos módulos, com os ajustes de relacionamento indicados.

Essa proposta parte da estrutura do dump MySQL enviado, que contém as tabelas e restrições atuais do banco `oficina_db`.&#x20;

Texto colado(1).txt



## **1.11. Regras estruturais que o DER deverá respeitar**

Além dos relacionamentos, vamos adotar regras para evitar problemas futuros:

1. **Uma pessoa, um cadastro central:** CPF ou CNPJ não deve ser duplicado entre clientes, fornecedores e prestadores.
2. **Papéis independentes:** ser cliente não impede ser fornecedor ou prestador.
3. **Especializações flexíveis:** atividades profissionais devem ser cadastradas em catálogo, sem depender exclusivamente da existência de um mecânico.
4. **Histórico preservado:** movimentações de estoque, pagamentos, OS e auditoria não devem desaparecer quando um cadastro for inativado.
5. **Integridade referencial:** FKs devem impedir exclusões que comprometam informações históricas.
6. **Padronização:** nomes em `snake_case`, PK `id`, FKs com o padrão `<entidade>_id`.
7. **Exclusão lógica:** padronizar o uso de `deleted_at`, evitando manter simultaneamente indicadores redundantes sem necessidade.
8. **Usuários independentes:** não obrigar todo usuário do sistema a ser uma pessoa cadastrada como cliente, fornecedor ou prestador.

## **1.12. Resultado esperado da Etapa 1**

Modelo conceitual definido

A estrutura proposta terá cinco grandes áreas:

| Área             | Responsabilidade                                        |
| ---------------- | ------------------------------------------------------- |
| Cadastros        | Pessoas, clientes, fornecedores, prestadores e veículos |
| Ordem de Serviço | Serviços, execução, peças, histórico e atendimento      |
| Estoque          | Produtos, fornecedores, movimentações e histórico       |
| Financeiro       | Contas, pagamentos, recebimentos e lançamentos          |
| Segurança        | Usuários, perfis, permissões e auditoria                |

**Minha recomendação:** manter o banco como um único banco relacional MySQL nesta fase. A separação dos módulos será lógica e arquitetural; não precisamos criar vários bancos ou microsserviços para conseguir um modelo organizado.

## **Antes de avançar para a Etapa 2**

Quero validar três decisões do modelo lógico antes de gerar o DDL completo.

**1. Cadastro das atividades profissionais**

Minha proposta é ter um catálogo único de atividades, como mecânica geral, elétrica, injeção eletrônica, transmissão e freios.

Catálogo único de atividades para todos os prestadores (recomendado).

Catálogo separado para mecânicos e outros prestadores.

**2. Identificação de quem executou cada serviço da OS**

Cada item de serviço registra o prestador responsável (recomendado).

Apenas a OS registra o mecânico responsável.

A OS registra o responsável geral e cada serviço registra seu executor.

**3. Anexos de clientes, fornecedores e prestadores**

Centralizar anexos em uma tabela comum, vinculada à pessoa (recomendado).

Manter tabelas de anexos separadas por módulo.

Enviar decisões

Com essas definições, fechamos o DER e partimos para a Etapa 2: DDL completo para MySQL 8, já considerando a estrutura atual e as alterações necessárias.


***************************************************

# **Oficina Motos — Etapa 1: DER consolidado para aprovação**

As três decisões foram incorporadas ao modelo:

1. **Catálogo único de atividades profissionais:** mecânicos e demais prestadores utilizam o mesmo catálogo.
2. **Executor identificado por item da OS:** cada serviço registra quem o executou e qual atividade realizou.
3. **Anexos centralizados:** uma tabela comum de anexos vinculada à pessoa, evitando estruturas repetidas nos cadastros.

A consequência é um modelo mais flexível: um mecânico pode executar serviços de mecânica geral, elétrica e injeção eletrônica, sem precisar de cadastros profissionais duplicados.

A seguir está a versão consolidada. Ela ainda é um modelo lógico: os nomes e relacionamentos serão transformados em DDL somente depois da sua aprovação.

## **1. Objetivos e princípios**

- Preservar os cinco módulos funcionais: Cadastros, Ordens de Serviço, Estoque, Financeiro e Segurança.
- Centralizar os dados comuns de pessoas.
- Separar a identidade da pessoa dos papéis que ela exerce.
- Permitir múltiplas atividades profissionais por prestador.
- Registrar a execução dos serviços individualmente na OS.
- Preservar históricos financeiros, operacionais e de estoque.
- Evitar exclusões em cascata que possam apagar informações de negócio.
- Padronizar nomes, chaves e datas.

## **2. DER — núcleo de cadastros**

\#chatgpt-mermaid-\_r_3cp\_{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;fill:rgb(237, 237, 237);}@keyframes edge-animation-frame{from{stroke-dashoffset:0;}}@keyframes dash{to{stroke-dashoffset:0;}}#chatgpt-mermaid-\_r_3cp\_ .edge-animation-slow{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 50s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_3cp\_ .edge-animation-fast{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 20s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_3cp\_ .error-icon{fill:rgb(48, 48, 48);}#chatgpt-mermaid-\_r_3cp\_ .error-text{fill:rgb(237, 237, 237);stroke:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3cp\_ .edge-thickness-normal{stroke-width:1px;}#chatgpt-mermaid-\_r_3cp\_ .edge-thickness-thick{stroke-width:3.5px;}#chatgpt-mermaid-\_r_3cp\_ .edge-pattern-solid{stroke-dasharray:0;}#chatgpt-mermaid-\_r_3cp\_ .edge-thickness-invisible{stroke-width:0;fill:none;}#chatgpt-mermaid-\_r_3cp\_ .edge-pattern-dashed{stroke-dasharray:3;}#chatgpt-mermaid-\_r_3cp\_ .edge-pattern-dotted{stroke-dasharray:2;}#chatgpt-mermaid-\_r_3cp\_ .marker{fill:rgb(175, 175, 175);stroke:rgb(175, 175, 175);}#chatgpt-mermaid-\_r_3cp\_ .marker.cross{stroke:rgb(175, 175, 175);}#chatgpt-mermaid-\_r_3cp\_ svg{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;}#chatgpt-mermaid-\_r_3cp\_ p{margin:0;}#chatgpt-mermaid-\_r_3cp\_ .entityBox{fill:rgb(19, 33, 54);stroke:rgb(31, 78, 148);}#chatgpt-mermaid-\_r_3cp\_ .relationshipLabelBox{fill:rgb(48, 48, 48);opacity:0.7;background-color:rgb(48, 48, 48);}#chatgpt-mermaid-\_r_3cp\_ .relationshipLabelBox rect{opacity:0.5;}#chatgpt-mermaid-\_r_3cp\_ .labelBkg{background-color:rgba(48, 48, 48, 0.5);}#chatgpt-mermaid-\_r_3cp\_ .edgeLabel{background-color:rgb(14, 14, 14);}#chatgpt-mermaid-\_r_3cp\_ .edgeLabel .label rect{fill:rgb(14, 14, 14);}#chatgpt-mermaid-\_r_3cp\_ .edgeLabel .label text{fill:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3cp\_ .edgeLabel .label{fill:rgb(31, 78, 148);font-size:14px;}#chatgpt-mermaid-\_r_3cp\_ .label{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";color:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3cp\_ .edge-pattern-dashed{stroke-dasharray:8,8;}#chatgpt-mermaid-\_r_3cp\_ .node rect,#chatgpt-mermaid-\_r_3cp\_ .node circle,#chatgpt-mermaid-\_r_3cp\_ .node ellipse,#chatgpt-mermaid-\_r_3cp\_ .node polygon{fill:rgb(19, 33, 54);stroke:rgb(31, 78, 148);stroke-width:1px;}#chatgpt-mermaid-\_r_3cp\_ .relationshipLine{stroke:rgb(175, 175, 175);stroke-width:1px;fill:none;}#chatgpt-mermaid-\_r_3cp\_ .marker{fill:none!important;stroke:rgb(175, 175, 175)!important;stroke-width:1;}#chatgpt-mermaid-\_r_3cp\_ [data-look=neo].labelBkg{background-color:rgba(48, 48, 48, 0.5);}#chatgpt-mermaid-\_r_3cp\_ .node .neo-node{stroke:rgb(31, 78, 148);}#chatgpt-mermaid-\_r_3cp\_ [data-look="neo"].node rect,#chatgpt-mermaid-\_r_3cp\_ [data-look="neo"].cluster rect,#chatgpt-mermaid-\_r_3cp\_ [data-look="neo"].node polygon{stroke:url(#chatgpt-mermaid-\_r_3cp\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3cp\_ [data-look="neo"].swimlane.cluster rect{filter:none;}#chatgpt-mermaid-\_r_3cp\_ [data-look="neo"].node path{stroke:url(#chatgpt-mermaid-\_r_3cp\_-gradient);stroke-width:1px;}#chatgpt-mermaid-\_r_3cp\_ [data-look="neo"].node .outer-path{filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3cp\_ [data-look="neo"].node .neo-line path{stroke:rgb(31, 78, 148);filter:none;}#chatgpt-mermaid-\_r_3cp\_ [data-look="neo"].node circle{stroke:url(#chatgpt-mermaid-\_r_3cp\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3cp\_ [data-look="neo"].node circle .state-start{fill:#000000;}#chatgpt-mermaid-\_r_3cp\_ [data-look="neo"].icon-shape .icon{fill:url(#chatgpt-mermaid-\_r_3cp\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3cp\_ [data-look="neo"].icon-shape .icon-neo path{stroke:url(#chatgpt-mermaid-\_r_3cp\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3cp\_ :root{--mermaid-font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";}CAD_PESSOASbigintidPKenumtipo_pessoavarchardocumentoUKvarcharnomevarcharnome_exibicaobooleanativodatetimecreated_atdatetimeupdated_atdatetimedeleted_atCAD_PESSOAS_PFbigintpessoa_idPK,FKdatedata_nascimentovarcharrgCAD_PESSOAS_PJbigintpessoa_idPK,FKvarcharrazao_socialvarcharnome_fantasiavarcharinscricao_estadualCAD_PESSOAS_CONTATOSbigintidPKbigintpessoa_idFKvarchartipovarcharvalorbooleanprincipalCAD_PESSOAS_ENDERECOSbigintidPKbigintpessoa_idFKvarchartipovarcharcepvarcharlogradourovarcharcidadevarcharestadobooleanprincipalCAD_PESSOAS_DOCUMENTOSbigintidPKbigintpessoa_idFKvarchartipovarcharnumerodatedata_validadeCAD_PESSOAS_ANEXOSbigintidPKbigintpessoa_idFKvarcharnome_arquivovarchartipo_arquivovarcharcaminhoCAD_CLIENTESbigintidPKbigintpessoa_idFK,UKvarcharcodigovarcharstatusCAD_FORNECEDORESbigintidPKbigintpessoa_idFK,UKvarcharcodigovarcharstatusCAD_PRESTADORESbigintidPKbigintpessoa_idFK,UKvarchartipo_vinculovarcharstatusCAD_MECANICOSbigintidPKbigintprestador_idFK,UKvarcharniveldecimalvalor_horaCAD_PRESTADORES_ATIVIDADESbigintidPKbigintprestador_idFKbigintatividade_idFKvarcharnivelbooleanprincipalCAD_ATIVIDADES_PROFISSIONAISbigintidPKvarcharcodigoUKvarcharnomebooleanativoCAD_FORNECEDORES_REPRESENTANTESbigintidPKbigintfornecedor_idFKbigintpessoa_idFKvarcharcargobooleanprincipalCAD_VEICULOSbigintidPKbigintcliente_idFKbigintmarca_idFKbigintmodelo_idFKvarcharplacavarcharchassiespecializaespecializapossuipossuipossuipossuipapelpapelpapelespecializacaoexecutaclassificapossuirepresentapossui

### **Regras do núcleo**

- `cad_pessoas` é a identidade central.
- `cad_pessoas_pf` e `cad_pessoas_pj` guardam os dados específicos de cada tipo.
- CPF/CNPJ fica no documento principal da pessoa.
- Contatos, endereços, documentos complementares e anexos são compartilhados.
- `cad_clientes`, `cad_fornecedores` e `cad_prestadores` representam papéis distintos.
- A mesma pessoa pode possuir mais de um desses papéis.
- `cad_mecanicos` guarda somente informações específicas de mecânicos.
- `cad_atividades_profissionais` é o catálogo comum.
- `cad_prestadores_atividades` relaciona prestadores às atividades que podem executar.

**Restrição importante:** a relação entre prestadores e atividades deve ter unicidade para o par `(prestador_id, atividade_id)`, impedindo cadastrar a mesma atividade duas vezes para o mesmo prestador.

## **3. DER — fornecedores e representantes**

\#chatgpt-mermaid-\_r_3d0\_{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;fill:rgb(237, 237, 237);}@keyframes edge-animation-frame{from{stroke-dashoffset:0;}}@keyframes dash{to{stroke-dashoffset:0;}}#chatgpt-mermaid-\_r_3d0\_ .edge-animation-slow{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 50s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_3d0\_ .edge-animation-fast{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 20s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_3d0\_ .error-icon{fill:rgb(48, 48, 48);}#chatgpt-mermaid-\_r_3d0\_ .error-text{fill:rgb(237, 237, 237);stroke:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3d0\_ .edge-thickness-normal{stroke-width:1px;}#chatgpt-mermaid-\_r_3d0\_ .edge-thickness-thick{stroke-width:3.5px;}#chatgpt-mermaid-\_r_3d0\_ .edge-pattern-solid{stroke-dasharray:0;}#chatgpt-mermaid-\_r_3d0\_ .edge-thickness-invisible{stroke-width:0;fill:none;}#chatgpt-mermaid-\_r_3d0\_ .edge-pattern-dashed{stroke-dasharray:3;}#chatgpt-mermaid-\_r_3d0\_ .edge-pattern-dotted{stroke-dasharray:2;}#chatgpt-mermaid-\_r_3d0\_ .marker{fill:rgb(175, 175, 175);stroke:rgb(175, 175, 175);}#chatgpt-mermaid-\_r_3d0\_ .marker.cross{stroke:rgb(175, 175, 175);}#chatgpt-mermaid-\_r_3d0\_ svg{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;}#chatgpt-mermaid-\_r_3d0\_ p{margin:0;}#chatgpt-mermaid-\_r_3d0\_ .entityBox{fill:rgb(19, 33, 54);stroke:rgb(31, 78, 148);}#chatgpt-mermaid-\_r_3d0\_ .relationshipLabelBox{fill:rgb(48, 48, 48);opacity:0.7;background-color:rgb(48, 48, 48);}#chatgpt-mermaid-\_r_3d0\_ .relationshipLabelBox rect{opacity:0.5;}#chatgpt-mermaid-\_r_3d0\_ .labelBkg{background-color:rgba(48, 48, 48, 0.5);}#chatgpt-mermaid-\_r_3d0\_ .edgeLabel{background-color:rgb(14, 14, 14);}#chatgpt-mermaid-\_r_3d0\_ .edgeLabel .label rect{fill:rgb(14, 14, 14);}#chatgpt-mermaid-\_r_3d0\_ .edgeLabel .label text{fill:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3d0\_ .edgeLabel .label{fill:rgb(31, 78, 148);font-size:14px;}#chatgpt-mermaid-\_r_3d0\_ .label{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";color:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3d0\_ .edge-pattern-dashed{stroke-dasharray:8,8;}#chatgpt-mermaid-\_r_3d0\_ .node rect,#chatgpt-mermaid-\_r_3d0\_ .node circle,#chatgpt-mermaid-\_r_3d0\_ .node ellipse,#chatgpt-mermaid-\_r_3d0\_ .node polygon{fill:rgb(19, 33, 54);stroke:rgb(31, 78, 148);stroke-width:1px;}#chatgpt-mermaid-\_r_3d0\_ .relationshipLine{stroke:rgb(175, 175, 175);stroke-width:1px;fill:none;}#chatgpt-mermaid-\_r_3d0\_ .marker{fill:none!important;stroke:rgb(175, 175, 175)!important;stroke-width:1;}#chatgpt-mermaid-\_r_3d0\_ [data-look=neo].labelBkg{background-color:rgba(48, 48, 48, 0.5);}#chatgpt-mermaid-\_r_3d0\_ .node .neo-node{stroke:rgb(31, 78, 148);}#chatgpt-mermaid-\_r_3d0\_ [data-look="neo"].node rect,#chatgpt-mermaid-\_r_3d0\_ [data-look="neo"].cluster rect,#chatgpt-mermaid-\_r_3d0\_ [data-look="neo"].node polygon{stroke:url(#chatgpt-mermaid-\_r_3d0\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3d0\_ [data-look="neo"].swimlane.cluster rect{filter:none;}#chatgpt-mermaid-\_r_3d0\_ [data-look="neo"].node path{stroke:url(#chatgpt-mermaid-\_r_3d0\_-gradient);stroke-width:1px;}#chatgpt-mermaid-\_r_3d0\_ [data-look="neo"].node .outer-path{filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3d0\_ [data-look="neo"].node .neo-line path{stroke:rgb(31, 78, 148);filter:none;}#chatgpt-mermaid-\_r_3d0\_ [data-look="neo"].node circle{stroke:url(#chatgpt-mermaid-\_r_3d0\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3d0\_ [data-look="neo"].node circle .state-start{fill:#000000;}#chatgpt-mermaid-\_r_3d0\_ [data-look="neo"].icon-shape .icon{fill:url(#chatgpt-mermaid-\_r_3d0\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3d0\_ [data-look="neo"].icon-shape .icon-neo path{stroke:url(#chatgpt-mermaid-\_r_3d0\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3d0\_ :root{--mermaid-font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";}CAD_FORNECEDORESCAD_FORNECEDORES_REPRESENTANTESCAD_PESSOASCAD_FORNECEDORES_SEGMENTOSCAD_FORNECEDORES_SEGMENTOS_RELCAD_FORNECEDORES_AVALIACOESCAD_FORNECEDORES_BANCOSCAD_FORNECEDORES_CERTIFICACOESpossuirepresentasegmento_principalpossuiclassificarecebepossuipossui

O representante não terá mais nome, telefone e e-mail independentes. Ele será uma pessoa cadastrada, e o relacionamento com o fornecedor guardará informações específicas daquele vínculo, como cargo, preferência de contato e indicação de representante principal.

As tabelas de contatos, endereços e documentos do fornecedor serão substituídas pelas estruturas centralizadas de pessoas.

## **4. DER — Ordens de Serviço**

Este módulo incorpora a decisão de registrar o executor em cada item de serviço.

\#chatgpt-mermaid-\_r_3d7\_{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;fill:rgb(237, 237, 237);}@keyframes edge-animation-frame{from{stroke-dashoffset:0;}}@keyframes dash{to{stroke-dashoffset:0;}}#chatgpt-mermaid-\_r_3d7\_ .edge-animation-slow{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 50s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_3d7\_ .edge-animation-fast{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 20s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_3d7\_ .error-icon{fill:rgb(48, 48, 48);}#chatgpt-mermaid-\_r_3d7\_ .error-text{fill:rgb(237, 237, 237);stroke:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3d7\_ .edge-thickness-normal{stroke-width:1px;}#chatgpt-mermaid-\_r_3d7\_ .edge-thickness-thick{stroke-width:3.5px;}#chatgpt-mermaid-\_r_3d7\_ .edge-pattern-solid{stroke-dasharray:0;}#chatgpt-mermaid-\_r_3d7\_ .edge-thickness-invisible{stroke-width:0;fill:none;}#chatgpt-mermaid-\_r_3d7\_ .edge-pattern-dashed{stroke-dasharray:3;}#chatgpt-mermaid-\_r_3d7\_ .edge-pattern-dotted{stroke-dasharray:2;}#chatgpt-mermaid-\_r_3d7\_ .marker{fill:rgb(175, 175, 175);stroke:rgb(175, 175, 175);}#chatgpt-mermaid-\_r_3d7\_ .marker.cross{stroke:rgb(175, 175, 175);}#chatgpt-mermaid-\_r_3d7\_ svg{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;}#chatgpt-mermaid-\_r_3d7\_ p{margin:0;}#chatgpt-mermaid-\_r_3d7\_ .entityBox{fill:rgb(19, 33, 54);stroke:rgb(31, 78, 148);}#chatgpt-mermaid-\_r_3d7\_ .relationshipLabelBox{fill:rgb(48, 48, 48);opacity:0.7;background-color:rgb(48, 48, 48);}#chatgpt-mermaid-\_r_3d7\_ .relationshipLabelBox rect{opacity:0.5;}#chatgpt-mermaid-\_r_3d7\_ .labelBkg{background-color:rgba(48, 48, 48, 0.5);}#chatgpt-mermaid-\_r_3d7\_ .edgeLabel{background-color:rgb(14, 14, 14);}#chatgpt-mermaid-\_r_3d7\_ .edgeLabel .label rect{fill:rgb(14, 14, 14);}#chatgpt-mermaid-\_r_3d7\_ .edgeLabel .label text{fill:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3d7\_ .edgeLabel .label{fill:rgb(31, 78, 148);font-size:14px;}#chatgpt-mermaid-\_r_3d7\_ .label{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";color:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3d7\_ .edge-pattern-dashed{stroke-dasharray:8,8;}#chatgpt-mermaid-\_r_3d7\_ .node rect,#chatgpt-mermaid-\_r_3d7\_ .node circle,#chatgpt-mermaid-\_r_3d7\_ .node ellipse,#chatgpt-mermaid-\_r_3d7\_ .node polygon{fill:rgb(19, 33, 54);stroke:rgb(31, 78, 148);stroke-width:1px;}#chatgpt-mermaid-\_r_3d7\_ .relationshipLine{stroke:rgb(175, 175, 175);stroke-width:1px;fill:none;}#chatgpt-mermaid-\_r_3d7\_ .marker{fill:none!important;stroke:rgb(175, 175, 175)!important;stroke-width:1;}#chatgpt-mermaid-\_r_3d7\_ [data-look=neo].labelBkg{background-color:rgba(48, 48, 48, 0.5);}#chatgpt-mermaid-\_r_3d7\_ .node .neo-node{stroke:rgb(31, 78, 148);}#chatgpt-mermaid-\_r_3d7\_ [data-look="neo"].node rect,#chatgpt-mermaid-\_r_3d7\_ [data-look="neo"].cluster rect,#chatgpt-mermaid-\_r_3d7\_ [data-look="neo"].node polygon{stroke:url(#chatgpt-mermaid-\_r_3d7\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3d7\_ [data-look="neo"].swimlane.cluster rect{filter:none;}#chatgpt-mermaid-\_r_3d7\_ [data-look="neo"].node path{stroke:url(#chatgpt-mermaid-\_r_3d7\_-gradient);stroke-width:1px;}#chatgpt-mermaid-\_r_3d7\_ [data-look="neo"].node .outer-path{filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3d7\_ [data-look="neo"].node .neo-line path{stroke:rgb(31, 78, 148);filter:none;}#chatgpt-mermaid-\_r_3d7\_ [data-look="neo"].node circle{stroke:url(#chatgpt-mermaid-\_r_3d7\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3d7\_ [data-look="neo"].node circle .state-start{fill:#000000;}#chatgpt-mermaid-\_r_3d7\_ [data-look="neo"].icon-shape .icon{fill:url(#chatgpt-mermaid-\_r_3d7\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3d7\_ [data-look="neo"].icon-shape .icon-neo path{stroke:url(#chatgpt-mermaid-\_r_3d7\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3d7\_ :root{--mermaid-font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";}CAD_CLIENTESOS_ORDENSbigintidPKbigintcliente_idFKbigintveiculo_idFKvarcharnumerovarcharstatusdatetimedata_aberturadatetimedata_fechamentodecimalvalor_totalCAD_VEICULOSOS_ITENSbigintidPKbigintordem_servico_idFKbigintpeca_idFKbigintprestador_idFKbigintatividade_idFKvarchartipovarchardescricaodecimalquantidadedecimalvalor_unitariodecimalvalor_totalOS_ANEXOSOS_CHECKLISTSOS_OBSERVACOESOS_AVALIACOESOS_ORDENS_HISTORICObigintidPKbigintordem_servico_idFKbigintusuario_idFKvarcharstatus_anteriorvarcharstatus_novodatetimedata_eventoOS_PAGAMENTOSbigintidPKbigintordem_servico_idFKbigintpagamento_idFKdecimalvalorCAD_PRESTADORESCAD_ATIVIDADES_PROFISSIONAISEST_PECASsolicitarecebecontempossuipossuiregistrareceberegistrapossuiexecutaclassificautilizada

### **Regras de execução dos serviços**

| Tipo de item     | Prestador              | Atividade              | Peça                           |
| ---------------- | ---------------------- | ---------------------- | ------------------------------ |
| Serviço          | Obrigatório            | Obrigatória            | Não aplicável                  |
| Peça/produto     | Não aplicável          | Não aplicável          | Obrigatória                    |
| Serviço com peça | Obrigatório no serviço | Obrigatória no serviço | Conforme a estrutura dos itens |

Uma recomendação de modelagem: se a OS permitir serviços e peças na mesma composição, precisamos definir se cada item representa uma única coisa ou se um serviço pode agrupar peças utilizadas. Para o modelo atual, a opção mais simples é manter itens separados, com o tipo identificando serviço ou produto.

**Sobre a responsabilidade geral da OS:** como você escolheu registrar o executor por item, não vamos criar um novo responsável obrigatório na OS. A atribuição será feita no item. Na migração, precisaremos avaliar o `mecanico_id` existente em `os_ordens`: não é seguro distribuir automaticamente esse mecânico por todos os itens sem validar a regra de negócio.

## **5. DER — Estoque**

\#chatgpt-mermaid-\_r_3de\_{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;fill:rgb(237, 237, 237);}@keyframes edge-animation-frame{from{stroke-dashoffset:0;}}@keyframes dash{to{stroke-dashoffset:0;}}#chatgpt-mermaid-\_r_3de\_ .edge-animation-slow{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 50s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_3de\_ .edge-animation-fast{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 20s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_3de\_ .error-icon{fill:rgb(48, 48, 48);}#chatgpt-mermaid-\_r_3de\_ .error-text{fill:rgb(237, 237, 237);stroke:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3de\_ .edge-thickness-normal{stroke-width:1px;}#chatgpt-mermaid-\_r_3de\_ .edge-thickness-thick{stroke-width:3.5px;}#chatgpt-mermaid-\_r_3de\_ .edge-pattern-solid{stroke-dasharray:0;}#chatgpt-mermaid-\_r_3de\_ .edge-thickness-invisible{stroke-width:0;fill:none;}#chatgpt-mermaid-\_r_3de\_ .edge-pattern-dashed{stroke-dasharray:3;}#chatgpt-mermaid-\_r_3de\_ .edge-pattern-dotted{stroke-dasharray:2;}#chatgpt-mermaid-\_r_3de\_ .marker{fill:rgb(175, 175, 175);stroke:rgb(175, 175, 175);}#chatgpt-mermaid-\_r_3de\_ .marker.cross{stroke:rgb(175, 175, 175);}#chatgpt-mermaid-\_r_3de\_ svg{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;}#chatgpt-mermaid-\_r_3de\_ p{margin:0;}#chatgpt-mermaid-\_r_3de\_ .entityBox{fill:rgb(19, 33, 54);stroke:rgb(31, 78, 148);}#chatgpt-mermaid-\_r_3de\_ .relationshipLabelBox{fill:rgb(48, 48, 48);opacity:0.7;background-color:rgb(48, 48, 48);}#chatgpt-mermaid-\_r_3de\_ .relationshipLabelBox rect{opacity:0.5;}#chatgpt-mermaid-\_r_3de\_ .labelBkg{background-color:rgba(48, 48, 48, 0.5);}#chatgpt-mermaid-\_r_3de\_ .edgeLabel{background-color:rgb(14, 14, 14);}#chatgpt-mermaid-\_r_3de\_ .edgeLabel .label rect{fill:rgb(14, 14, 14);}#chatgpt-mermaid-\_r_3de\_ .edgeLabel .label text{fill:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3de\_ .edgeLabel .label{fill:rgb(31, 78, 148);font-size:14px;}#chatgpt-mermaid-\_r_3de\_ .label{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";color:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3de\_ .edge-pattern-dashed{stroke-dasharray:8,8;}#chatgpt-mermaid-\_r_3de\_ .node rect,#chatgpt-mermaid-\_r_3de\_ .node circle,#chatgpt-mermaid-\_r_3de\_ .node ellipse,#chatgpt-mermaid-\_r_3de\_ .node polygon{fill:rgb(19, 33, 54);stroke:rgb(31, 78, 148);stroke-width:1px;}#chatgpt-mermaid-\_r_3de\_ .relationshipLine{stroke:rgb(175, 175, 175);stroke-width:1px;fill:none;}#chatgpt-mermaid-\_r_3de\_ .marker{fill:none!important;stroke:rgb(175, 175, 175)!important;stroke-width:1;}#chatgpt-mermaid-\_r_3de\_ [data-look=neo].labelBkg{background-color:rgba(48, 48, 48, 0.5);}#chatgpt-mermaid-\_r_3de\_ .node .neo-node{stroke:rgb(31, 78, 148);}#chatgpt-mermaid-\_r_3de\_ [data-look="neo"].node rect,#chatgpt-mermaid-\_r_3de\_ [data-look="neo"].cluster rect,#chatgpt-mermaid-\_r_3de\_ [data-look="neo"].node polygon{stroke:url(#chatgpt-mermaid-\_r_3de\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3de\_ [data-look="neo"].swimlane.cluster rect{filter:none;}#chatgpt-mermaid-\_r_3de\_ [data-look="neo"].node path{stroke:url(#chatgpt-mermaid-\_r_3de\_-gradient);stroke-width:1px;}#chatgpt-mermaid-\_r_3de\_ [data-look="neo"].node .outer-path{filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3de\_ [data-look="neo"].node .neo-line path{stroke:rgb(31, 78, 148);filter:none;}#chatgpt-mermaid-\_r_3de\_ [data-look="neo"].node circle{stroke:url(#chatgpt-mermaid-\_r_3de\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3de\_ [data-look="neo"].node circle .state-start{fill:#000000;}#chatgpt-mermaid-\_r_3de\_ [data-look="neo"].icon-shape .icon{fill:url(#chatgpt-mermaid-\_r_3de\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3de\_ [data-look="neo"].icon-shape .icon-neo path{stroke:url(#chatgpt-mermaid-\_r_3de\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3de\_ :root{--mermaid-font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";}EST_CATEGORIASEST_PECASEST_FABRICANTESEST_LOCALIZACOESEST_PECAS_ANEXOSEST_PECAS_FORNECEDORESCAD_FORNECEDORESEST_MOVIMENTACOESEST_PECAS_HISTORICOOS_ITENSclassificafabricaarmazenapossuifornecida_porfornecemovimentahistoricoutilizada

Tabelas mantidas:

- `est_categorias`
- `est_fabricantes`
- `est_localizacoes`
- `est_pecas`
- `est_pecas_anexos`
- `est_pecas_fornecedores`
- `est_pecas_historico`
- `est_movimentacoes`

Ajuste estrutural importante: peças com movimentações ou histórico não devem ser excluídas fisicamente. Devem ser inativadas.

## **6. DER — Financeiro**

\#chatgpt-mermaid-\_r_3dl\_{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;fill:rgb(237, 237, 237);}@keyframes edge-animation-frame{from{stroke-dashoffset:0;}}@keyframes dash{to{stroke-dashoffset:0;}}#chatgpt-mermaid-\_r_3dl\_ .edge-animation-slow{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 50s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_3dl\_ .edge-animation-fast{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 20s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_3dl\_ .error-icon{fill:rgb(48, 48, 48);}#chatgpt-mermaid-\_r_3dl\_ .error-text{fill:rgb(237, 237, 237);stroke:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3dl\_ .edge-thickness-normal{stroke-width:1px;}#chatgpt-mermaid-\_r_3dl\_ .edge-thickness-thick{stroke-width:3.5px;}#chatgpt-mermaid-\_r_3dl\_ .edge-pattern-solid{stroke-dasharray:0;}#chatgpt-mermaid-\_r_3dl\_ .edge-thickness-invisible{stroke-width:0;fill:none;}#chatgpt-mermaid-\_r_3dl\_ .edge-pattern-dashed{stroke-dasharray:3;}#chatgpt-mermaid-\_r_3dl\_ .edge-pattern-dotted{stroke-dasharray:2;}#chatgpt-mermaid-\_r_3dl\_ .marker{fill:rgb(175, 175, 175);stroke:rgb(175, 175, 175);}#chatgpt-mermaid-\_r_3dl\_ .marker.cross{stroke:rgb(175, 175, 175);}#chatgpt-mermaid-\_r_3dl\_ svg{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;}#chatgpt-mermaid-\_r_3dl\_ p{margin:0;}#chatgpt-mermaid-\_r_3dl\_ .entityBox{fill:rgb(19, 33, 54);stroke:rgb(31, 78, 148);}#chatgpt-mermaid-\_r_3dl\_ .relationshipLabelBox{fill:rgb(48, 48, 48);opacity:0.7;background-color:rgb(48, 48, 48);}#chatgpt-mermaid-\_r_3dl\_ .relationshipLabelBox rect{opacity:0.5;}#chatgpt-mermaid-\_r_3dl\_ .labelBkg{background-color:rgba(48, 48, 48, 0.5);}#chatgpt-mermaid-\_r_3dl\_ .edgeLabel{background-color:rgb(14, 14, 14);}#chatgpt-mermaid-\_r_3dl\_ .edgeLabel .label rect{fill:rgb(14, 14, 14);}#chatgpt-mermaid-\_r_3dl\_ .edgeLabel .label text{fill:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3dl\_ .edgeLabel .label{fill:rgb(31, 78, 148);font-size:14px;}#chatgpt-mermaid-\_r_3dl\_ .label{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";color:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3dl\_ .edge-pattern-dashed{stroke-dasharray:8,8;}#chatgpt-mermaid-\_r_3dl\_ .node rect,#chatgpt-mermaid-\_r_3dl\_ .node circle,#chatgpt-mermaid-\_r_3dl\_ .node ellipse,#chatgpt-mermaid-\_r_3dl\_ .node polygon{fill:rgb(19, 33, 54);stroke:rgb(31, 78, 148);stroke-width:1px;}#chatgpt-mermaid-\_r_3dl\_ .relationshipLine{stroke:rgb(175, 175, 175);stroke-width:1px;fill:none;}#chatgpt-mermaid-\_r_3dl\_ .marker{fill:none!important;stroke:rgb(175, 175, 175)!important;stroke-width:1;}#chatgpt-mermaid-\_r_3dl\_ [data-look=neo].labelBkg{background-color:rgba(48, 48, 48, 0.5);}#chatgpt-mermaid-\_r_3dl\_ .node .neo-node{stroke:rgb(31, 78, 148);}#chatgpt-mermaid-\_r_3dl\_ [data-look="neo"].node rect,#chatgpt-mermaid-\_r_3dl\_ [data-look="neo"].cluster rect,#chatgpt-mermaid-\_r_3dl\_ [data-look="neo"].node polygon{stroke:url(#chatgpt-mermaid-\_r_3dl\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3dl\_ [data-look="neo"].swimlane.cluster rect{filter:none;}#chatgpt-mermaid-\_r_3dl\_ [data-look="neo"].node path{stroke:url(#chatgpt-mermaid-\_r_3dl\_-gradient);stroke-width:1px;}#chatgpt-mermaid-\_r_3dl\_ [data-look="neo"].node .outer-path{filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3dl\_ [data-look="neo"].node .neo-line path{stroke:rgb(31, 78, 148);filter:none;}#chatgpt-mermaid-\_r_3dl\_ [data-look="neo"].node circle{stroke:url(#chatgpt-mermaid-\_r_3dl\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3dl\_ [data-look="neo"].node circle .state-start{fill:#000000;}#chatgpt-mermaid-\_r_3dl\_ [data-look="neo"].icon-shape .icon{fill:url(#chatgpt-mermaid-\_r_3dl\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3dl\_ [data-look="neo"].icon-shape .icon-neo path{stroke:url(#chatgpt-mermaid-\_r_3dl\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3dl\_ :root{--mermaid-font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";}CAD_CLIENTESFIN_CONTAS_RECEBERCAD_FORNECEDORESFIN_CONTAS_PAGARFIN_METODOS_PAGAMENTOFIN_PAGAMENTOSFIN_LANCAMENTOSFIN_ANEXOSOS_ORDENSOS_PAGAMENTOSFIN_HISTORICOpossuipossuiutilizadoutilizadopossuipossuipossuipossuivincularegistra

Tabelas mantidas:

- `fin_anexos`
- `fin_contas_pagar`
- `fin_contas_receber`
- `fin_historico`
- `fin_lancamentos`
- `fin_metodos_pagamento`
- `fin_pagamentos`

Pontos que serão tratados na etapa de DDL:

- `fin_anexos` precisa ter uma regra para garantir que o anexo pertença a exatamente uma entidade, ou ser reestruturada com uma estratégia de associação mais consistente.
- `fin_historico` pode continuar polimórfica, desde que sua utilização seja documentada.
- As referências financeiras às pessoas e aos documentos de negócio devem ser preservadas.
- Pagamentos relacionados à OS não devem ser apagados automaticamente com a exclusão de uma ordem.

## **7. DER — Segurança**

\#chatgpt-mermaid-\_r_3ds\_{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;fill:rgb(237, 237, 237);}@keyframes edge-animation-frame{from{stroke-dashoffset:0;}}@keyframes dash{to{stroke-dashoffset:0;}}#chatgpt-mermaid-\_r_3ds\_ .edge-animation-slow{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 50s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_3ds\_ .edge-animation-fast{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 20s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_3ds\_ .error-icon{fill:rgb(48, 48, 48);}#chatgpt-mermaid-\_r_3ds\_ .error-text{fill:rgb(237, 237, 237);stroke:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3ds\_ .edge-thickness-normal{stroke-width:1px;}#chatgpt-mermaid-\_r_3ds\_ .edge-thickness-thick{stroke-width:3.5px;}#chatgpt-mermaid-\_r_3ds\_ .edge-pattern-solid{stroke-dasharray:0;}#chatgpt-mermaid-\_r_3ds\_ .edge-thickness-invisible{stroke-width:0;fill:none;}#chatgpt-mermaid-\_r_3ds\_ .edge-pattern-dashed{stroke-dasharray:3;}#chatgpt-mermaid-\_r_3ds\_ .edge-pattern-dotted{stroke-dasharray:2;}#chatgpt-mermaid-\_r_3ds\_ .marker{fill:rgb(175, 175, 175);stroke:rgb(175, 175, 175);}#chatgpt-mermaid-\_r_3ds\_ .marker.cross{stroke:rgb(175, 175, 175);}#chatgpt-mermaid-\_r_3ds\_ svg{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;}#chatgpt-mermaid-\_r_3ds\_ p{margin:0;}#chatgpt-mermaid-\_r_3ds\_ .entityBox{fill:rgb(19, 33, 54);stroke:rgb(31, 78, 148);}#chatgpt-mermaid-\_r_3ds\_ .relationshipLabelBox{fill:rgb(48, 48, 48);opacity:0.7;background-color:rgb(48, 48, 48);}#chatgpt-mermaid-\_r_3ds\_ .relationshipLabelBox rect{opacity:0.5;}#chatgpt-mermaid-\_r_3ds\_ .labelBkg{background-color:rgba(48, 48, 48, 0.5);}#chatgpt-mermaid-\_r_3ds\_ .edgeLabel{background-color:rgb(14, 14, 14);}#chatgpt-mermaid-\_r_3ds\_ .edgeLabel .label rect{fill:rgb(14, 14, 14);}#chatgpt-mermaid-\_r_3ds\_ .edgeLabel .label text{fill:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3ds\_ .edgeLabel .label{fill:rgb(31, 78, 148);font-size:14px;}#chatgpt-mermaid-\_r_3ds\_ .label{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";color:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3ds\_ .edge-pattern-dashed{stroke-dasharray:8,8;}#chatgpt-mermaid-\_r_3ds\_ .node rect,#chatgpt-mermaid-\_r_3ds\_ .node circle,#chatgpt-mermaid-\_r_3ds\_ .node ellipse,#chatgpt-mermaid-\_r_3ds\_ .node polygon{fill:rgb(19, 33, 54);stroke:rgb(31, 78, 148);stroke-width:1px;}#chatgpt-mermaid-\_r_3ds\_ .relationshipLine{stroke:rgb(175, 175, 175);stroke-width:1px;fill:none;}#chatgpt-mermaid-\_r_3ds\_ .marker{fill:none!important;stroke:rgb(175, 175, 175)!important;stroke-width:1;}#chatgpt-mermaid-\_r_3ds\_ [data-look=neo].labelBkg{background-color:rgba(48, 48, 48, 0.5);}#chatgpt-mermaid-\_r_3ds\_ .node .neo-node{stroke:rgb(31, 78, 148);}#chatgpt-mermaid-\_r_3ds\_ [data-look="neo"].node rect,#chatgpt-mermaid-\_r_3ds\_ [data-look="neo"].cluster rect,#chatgpt-mermaid-\_r_3ds\_ [data-look="neo"].node polygon{stroke:url(#chatgpt-mermaid-\_r_3ds\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3ds\_ [data-look="neo"].swimlane.cluster rect{filter:none;}#chatgpt-mermaid-\_r_3ds\_ [data-look="neo"].node path{stroke:url(#chatgpt-mermaid-\_r_3ds\_-gradient);stroke-width:1px;}#chatgpt-mermaid-\_r_3ds\_ [data-look="neo"].node .outer-path{filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3ds\_ [data-look="neo"].node .neo-line path{stroke:rgb(31, 78, 148);filter:none;}#chatgpt-mermaid-\_r_3ds\_ [data-look="neo"].node circle{stroke:url(#chatgpt-mermaid-\_r_3ds\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3ds\_ [data-look="neo"].node circle .state-start{fill:#000000;}#chatgpt-mermaid-\_r_3ds\_ [data-look="neo"].icon-shape .icon{fill:url(#chatgpt-mermaid-\_r_3ds\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3ds\_ [data-look="neo"].icon-shape .icon-neo path{stroke:url(#chatgpt-mermaid-\_r_3ds\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3ds\_ :root{--mermaid-font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";}SEG_USUARIOSSEG_USUARIOS_PERFISSEG_PERFISSEG_PERFIS_PERMISSOESSEG_PERMISSOESSEG_MODULOSSEG_REFRESH_TOKENSSEG_AUDIT_LOGpossuiatribuidopossuiatribuidaagrupapossuiregistra

Tabelas mantidas:

- `seg_usuarios`
- `seg_refresh_tokens`
- `seg_perfis`
- `seg_permissoes`
- `seg_modulos`
- `seg_perfis_permissoes`
- `seg_usuarios_perfis`
- `seg_audit_log`

`seg_usuarios` continua independente de `cad_pessoas`. O vínculo de auditoria com usuário será preservado quando possível, mas o log deverá continuar disponível mesmo que uma conta seja inativada.

## **8. Inventário consolidado de tabelas**

Abaixo está o destino lógico de todas as estruturas atuais e das novas estruturas propostas.

| Grupo             | Tabelas                                                                                                                                                                                                                                                             |
| ----------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Pessoas           | `cad_pessoas`, `cad_pessoas_pf`, `cad_pessoas_pj`, `cad_pessoas_contatos`, `cad_pessoas_enderecos`, `cad_pessoas_documentos`, `cad_pessoas_anexos`                                                                                                                  |
| Clientes          | `cad_clientes`, `cad_clientes_origens`, `cad_clientes_financeiro`, `cad_clientes_indicacoes`, `cad_clientes_lgpd_consentimentos`                                                                                                                                    |
| Fornecedores      | `cad_fornecedores`, `cad_fornecedores_avaliacoes`, `cad_fornecedores_bancos`, `cad_fornecedores_certificacoes`, `cad_fornecedores_segmentos`, `cad_fornecedores_segmentos_rel`, `cad_fornecedores_representantes`                                                   |
| Prestadores       | `cad_prestadores`, `cad_mecanicos`, `cad_atividades_profissionais`, `cad_prestadores_atividades`, `cad_mecanicos_certificacoes`, `cad_mecanicos_disponibilidades`, `cad_mecanicos_especialidades`, `cad_mecanicos_especialidades_rel`, `cad_mecanicos_experiencias` |
| Veículos          | `cad_veiculos`, `cad_veiculos_marcas`, `cad_veiculos_modelos`                                                                                                                                                                                                       |
| Estoque           | `est_categorias`, `est_fabricantes`, `est_localizacoes`, `est_movimentacoes`, `est_pecas`, `est_pecas_anexos`, `est_pecas_fornecedores`, `est_pecas_historico`                                                                                                      |
| Ordens de Serviço | `os_ordens`, `os_itens`, `os_anexos`, `os_avaliacoes`, `os_checklists`, `os_observacoes`, `os_ordens_historico`, `os_pagamentos`                                                                                                                                    |
| Financeiro        | `fin_anexos`, `fin_contas_pagar`, `fin_contas_receber`, `fin_historico`, `fin_lancamentos`, `fin_metodos_pagamento`, `fin_pagamentos`                                                                                                                               |
| Segurança         | `seg_audit_log`, `seg_modulos`, `seg_perfis`, `seg_perfis_permissoes`, `seg_permissoes`, `seg_refresh_tokens`, `seg_usuarios`, `seg_usuarios_perfis`                                                                                                                |

**Observação importante:** algumas tabelas atuais de contato, endereço, documento e anexo serão substituídas pelas estruturas centralizadas. As tabelas antigas de especialidades também serão consolidadas no catálogo profissional. Não recomendo manter duas estruturas concorrentes depois da migração.

## **9. Regras técnicas definitivas propostas**

| Elemento                     | Padrão                                                                  |
| ---------------------------- | ----------------------------------------------------------------------- |
| Banco                        | MySQL 8                                                                 |
| Engine                       | InnoDB                                                                  |
| Charset                      | utf8mb4                                                                 |
| Collation                    | utf8mb4_0900_ai_ci, salvo necessidade específica                        |
| Tabelas e colunas            | snake_case                                                              |
| Chave primária               | `id`                                                                    |
| Chaves estrangeiras          | `<entidade>_id`                                                         |
| Datas de auditoria           | `created_at`, `updated_at`                                              |
| Exclusão lógica              | `deleted_at`                                                            |
| Valores monetários           | `DECIMAL(18,2)`, conforme necessidade                                   |
| Quantidades                  | Precisão decimal definida conforme o tipo de item                       |
| Relacionamentos históricos   | Preferencialmente `RESTRICT`                                            |
| Relacionamentos associativos | `CASCADE` somente quando o vínculo não possuir significado independente |
| Relacionamentos opcionais    | `SET NULL` quando adequado                                              |

### **Restrições importantes**

Além das FKs tradicionais, o DDL deverá garantir:

- CPF/CNPJ único no cadastro central, considerando a regra de normalização do documento.
- Um único registro de papel por pessoa em cada módulo.
- Uma única associação entre prestador e atividade.
- Um único representante principal por fornecedor, se essa for a regra de negócio.
- Uma única atividade principal por prestador, se essa regra for adotada.
- Um único contato principal por tipo, se essa for a regra desejada.
- Um prestador só pode executar uma atividade que esteja vinculada ao seu cadastro.

## **10. Plano de migração do modelo atual**

Como o sistema ainda está em desenvolvimento e não está em produção, podemos aproveitar para fazer uma reorganização mais profunda, sem carregar decisões ruins para o futuro.

A migração deverá seguir esta sequência:

\#chatgpt-mermaid-\_r_3e3\_{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;fill:rgb(237, 237, 237);}@keyframes edge-animation-frame{from{stroke-dashoffset:0;}}@keyframes dash{to{stroke-dashoffset:0;}}#chatgpt-mermaid-\_r_3e3\_ .edge-animation-slow{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 50s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_3e3\_ .edge-animation-fast{stroke-dasharray:9,5!important;stroke-dashoffset:900;animation:dash 20s linear infinite;stroke-linecap:round;}#chatgpt-mermaid-\_r_3e3\_ .error-icon{fill:rgb(48, 48, 48);}#chatgpt-mermaid-\_r_3e3\_ .error-text{fill:rgb(237, 237, 237);stroke:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3e3\_ .edge-thickness-normal{stroke-width:1px;}#chatgpt-mermaid-\_r_3e3\_ .edge-thickness-thick{stroke-width:3.5px;}#chatgpt-mermaid-\_r_3e3\_ .edge-pattern-solid{stroke-dasharray:0;}#chatgpt-mermaid-\_r_3e3\_ .edge-thickness-invisible{stroke-width:0;fill:none;}#chatgpt-mermaid-\_r_3e3\_ .edge-pattern-dashed{stroke-dasharray:3;}#chatgpt-mermaid-\_r_3e3\_ .edge-pattern-dotted{stroke-dasharray:2;}#chatgpt-mermaid-\_r_3e3\_ .marker{fill:rgb(175, 175, 175);stroke:rgb(175, 175, 175);}#chatgpt-mermaid-\_r_3e3\_ .marker.cross{stroke:rgb(175, 175, 175);}#chatgpt-mermaid-\_r_3e3\_ svg{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:16px;}#chatgpt-mermaid-\_r_3e3\_ p{margin:0;}#chatgpt-mermaid-\_r_3e3\_ .label{font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";color:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3e3\_ .cluster-label text{fill:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3e3\_ .cluster-label span{color:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3e3\_ .cluster-label span p{background-color:transparent;}#chatgpt-mermaid-\_r_3e3\_ .label text,#chatgpt-mermaid-\_r_3e3\_ span{fill:rgb(237, 237, 237);color:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3e3\_ .node rect,#chatgpt-mermaid-\_r_3e3\_ .node circle,#chatgpt-mermaid-\_r_3e3\_ .node ellipse,#chatgpt-mermaid-\_r_3e3\_ .node polygon,#chatgpt-mermaid-\_r_3e3\_ .node path{fill:rgb(19, 33, 54);stroke:rgb(31, 78, 148);stroke-width:1px;}#chatgpt-mermaid-\_r_3e3\_ .rough-node .label text,#chatgpt-mermaid-\_r_3e3\_ .node .label text,#chatgpt-mermaid-\_r_3e3\_ .image-shape .label,#chatgpt-mermaid-\_r_3e3\_ .icon-shape .label{text-anchor:middle;}#chatgpt-mermaid-\_r_3e3\_ .node .katex path{fill:#000;stroke:#000;stroke-width:1px;}#chatgpt-mermaid-\_r_3e3\_ .rough-node .label,#chatgpt-mermaid-\_r_3e3\_ .node .label,#chatgpt-mermaid-\_r_3e3\_ .image-shape .label,#chatgpt-mermaid-\_r_3e3\_ .icon-shape .label{text-align:center;}#chatgpt-mermaid-\_r_3e3\_ .node.clickable{cursor:pointer;}#chatgpt-mermaid-\_r_3e3\_ .root .anchor path{fill:rgb(175, 175, 175)!important;stroke-width:0;stroke:rgb(175, 175, 175);}#chatgpt-mermaid-\_r_3e3\_ .arrowheadPath{fill:rgb(175, 175, 175);}#chatgpt-mermaid-\_r_3e3\_ .edgePath .path{stroke:rgb(175, 175, 175);stroke-width:1px;}#chatgpt-mermaid-\_r_3e3\_ .flowchart-link{stroke:rgb(175, 175, 175);fill:none;}#chatgpt-mermaid-\_r_3e3\_ .edgeLabel{background-color:rgb(14, 14, 14);text-align:center;}#chatgpt-mermaid-\_r_3e3\_ .edgeLabel p{background-color:rgb(14, 14, 14);}#chatgpt-mermaid-\_r_3e3\_ .edgeLabel rect{opacity:0.5;background-color:rgb(14, 14, 14);fill:rgb(14, 14, 14);}#chatgpt-mermaid-\_r_3e3\_ .labelBkg{background-color:rgba(14, 14, 14, 0.5);}#chatgpt-mermaid-\_r_3e3\_ .cluster rect{fill:rgb(48, 48, 48);stroke:rgba(255, 255, 255, 0.15);stroke-width:1px;}#chatgpt-mermaid-\_r_3e3\_ .cluster text{fill:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3e3\_ .cluster span{color:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3e3\_ div.mermaidTooltip{position:absolute;text-align:center;max-width:200px;padding:2px;font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";font-size:12px;background:rgb(48, 48, 48);border:1px solid rgba(255, 255, 255, 0.15);border-radius:2px;pointer-events:none;z-index:100;}#chatgpt-mermaid-\_r_3e3\_ .flowchartTitleText{text-anchor:middle;font-size:18px;fill:rgb(237, 237, 237);}#chatgpt-mermaid-\_r_3e3\_ rect.text{fill:none;stroke-width:0;}#chatgpt-mermaid-\_r_3e3\_ .icon-shape,#chatgpt-mermaid-\_r_3e3\_ .image-shape{background-color:rgb(14, 14, 14);text-align:center;}#chatgpt-mermaid-\_r_3e3\_ .icon-shape p,#chatgpt-mermaid-\_r_3e3\_ .image-shape p{background-color:rgb(14, 14, 14);padding:2px;}#chatgpt-mermaid-\_r_3e3\_ .icon-shape .label rect,#chatgpt-mermaid-\_r_3e3\_ .image-shape .label rect{opacity:0.5;background-color:rgb(14, 14, 14);fill:rgb(14, 14, 14);}#chatgpt-mermaid-\_r_3e3\_ .label-icon{display:inline-block;height:1em;overflow:visible;vertical-align:-0.125em;}#chatgpt-mermaid-\_r_3e3\_ .node .label-icon path{fill:currentColor;stroke:revert;stroke-width:revert;}#chatgpt-mermaid-\_r_3e3\_ .node .neo-node{stroke:rgb(31, 78, 148);}#chatgpt-mermaid-\_r_3e3\_ [data-look="neo"].node rect,#chatgpt-mermaid-\_r_3e3\_ [data-look="neo"].cluster rect,#chatgpt-mermaid-\_r_3e3\_ [data-look="neo"].node polygon{stroke:url(#chatgpt-mermaid-\_r_3e3\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3e3\_ [data-look="neo"].swimlane.cluster rect{filter:none;}#chatgpt-mermaid-\_r_3e3\_ [data-look="neo"].node path{stroke:url(#chatgpt-mermaid-\_r_3e3\_-gradient);stroke-width:1px;}#chatgpt-mermaid-\_r_3e3\_ [data-look="neo"].node .outer-path{filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3e3\_ [data-look="neo"].node .neo-line path{stroke:rgb(31, 78, 148);filter:none;}#chatgpt-mermaid-\_r_3e3\_ [data-look="neo"].node circle{stroke:url(#chatgpt-mermaid-\_r_3e3\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3e3\_ [data-look="neo"].node circle .state-start{fill:#000000;}#chatgpt-mermaid-\_r_3e3\_ [data-look="neo"].icon-shape .icon{fill:url(#chatgpt-mermaid-\_r_3e3\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3e3\_ [data-look="neo"].icon-shape .icon-neo path{stroke:url(#chatgpt-mermaid-\_r_3e3\_-gradient);filter:drop-shadow( 1px 2px 2px rgba(185,185,185,1));}#chatgpt-mermaid-\_r_3e3\_ .node text{font-size:14px;font-weight:600;letter-spacing:normal;fill:rgb(153, 206, 255);}#chatgpt-mermaid-\_r_3e3\_ .edgeLabels text{font-size:13px;font-weight:600;letter-spacing:-0.08px;fill:rgb(153, 206, 255);}#chatgpt-mermaid-\_r_3e3\_ .node tspan[font-weight="normal"],#chatgpt-mermaid-\_r_3e3\_ .edgeLabels tspan[font-weight="normal"]{font-weight:600;}#chatgpt-mermaid-\_r_3e3\_ .edgeLabel .label rect{opacity:1;rx:13px;ry:13px;fill:rgb(0, 14, 26);stroke:rgb(26, 62, 95);stroke-width:1px;}#chatgpt-mermaid-\_r_3e3\_ .node rect,#chatgpt-mermaid-\_r_3e3\_ .node circle,#chatgpt-mermaid-\_r_3e3\_ .node ellipse,#chatgpt-mermaid-\_r_3e3\_ .node polygon,#chatgpt-mermaid-\_r_3e3\_ .node path{fill:rgb(0, 40, 77);stroke:rgba(255, 255, 255, 0.1);stroke-width:1px;}#chatgpt-mermaid-\_r_3e3\_ .node rect{rx:16px;ry:16px;}#chatgpt-mermaid-\_r_3e3\_ .mermaid-decision .label-container{fill:rgb(0, 14, 26);stroke:rgb(26, 62, 95);stroke-dasharray:2,2;}#chatgpt-mermaid-\_r_3e3\_ .edgePaths .flowchart-link{stroke:rgb(175, 175, 175);stroke-width:1px;stroke-linecap:round;stroke-linejoin:round;}#chatgpt-mermaid-\_r_3e3\_ .marker{fill:rgb(175, 175, 175);stroke:rgb(175, 175, 175);}#chatgpt-mermaid-\_r_3e3\_ :root{--mermaid-font-family:-apple-system-body,ui-sans-serif,-apple-system,system-ui,"Segoe UI",Helvetica,"Apple Color Emoji",Arial,sans-serif,"Segoe UI Emoji","Segoe UI Symbol";}Banco atualCriar núcleo de pessoasMigrar pessoas PF e PJConsolidar contatos, endereçose documentosMigrar clientes e fornecedoresMigrar representantesCriar prestadores e catálogoprofissionalMigrar mecânicos eespecialidadesAjustar veículos e Ordens deServiçoAjustar estoque e financeiroRevisar segurança e auditoriaValidar FKs, índices eintegridadeAtualizar API e frontend

Antes de eliminar as tabelas antigas, devemos:

1. Fazer backup integral.
2. Criar consultas de diagnóstico de duplicidade e inconsistência.
3. Mapear os IDs antigos para os novos.
4. Migrar os dados.
5. Comparar contagens e relacionamentos.
6. Executar testes de integridade.
7. Somente depois remover as estruturas antigas.

## **11. Pontos que ainda precisam de uma regra explícita**

Há quatro detalhes que merecem uma definição antes de fechar o desenho físico.

| Ponto                     | Minha recomendação                                                                                     |
| ------------------------- | ------------------------------------------------------------------------------------------------------ |
| OS sem veículo            | Permitir `veiculo_id` nulo, caso a oficina aceite serviços sem veículo cadastrado                      |
| OS com vários prestadores | Permitir prestadores diferentes em cada item de serviço                                                |
| Atividade principal       | Permitir apenas uma atividade principal por prestador                                                  |
| Anexos centralizados      | Um anexo pertence a uma pessoa; anexos de OS, peças e financeiro continuam em suas próprias estruturas |

Um detalhe sobre anexos: centralizar os anexos de pessoas não significa misturar todos os arquivos do sistema em uma única tabela. Os documentos pessoais, por exemplo, pertencem à pessoa; uma foto de peça pertence ao estoque; um documento financeiro pertence ao lançamento ou à conta correspondente.

## **12. Aprovação da Etapa 1**

Decisões principais incorporadas

O DER está consolidado conceitualmente. Antes de gerar o DDL, preciso validar os quatro detalhes abaixo. Minhas recomendações já estão selecionadas.

**1. Uma OS pode existir sem veículo cadastrado?**

Sim, veículo opcional (`veiculo_id` pode ser NULL).

Não, toda OS precisa de um veículo.

**2. Uma OS pode ter vários prestadores executando serviços diferentes?**

Sim, um executor por item de serviço.

Não, somente um prestador por OS.

**3. Quantas atividades principais um prestador pode ter?**

Somente uma atividade principal.

Pode ter várias atividades principais.

Não precisa indicar atividade principal.

**4. Onde ficam os anexos?**

Anexos de pessoas centralizados; OS, estoque e financeiro mantêm anexos próprios.

Todos os anexos do sistema em uma única estrutura genérica.

Confirmar modelo lógico

**Minha sugestão:** aprovar as opções recomendadas. Com isso, teremos um modelo que atende à oficina atual sem criar limitações desnecessárias para uma futura evolução do produto SaaS.

************************************


# **Oficina Motos — aprovação do DER**

DER aprovado

As quatro decisões foram incorporadas ao modelo:

| Decisão               | Regra aprovada                                                                                              |
| --------------------- | ----------------------------------------------------------------------------------------------------------- |
| OS sem veículo        | Permitida. `veiculo_id` será nullable.                                                                      |
| Prestadores por OS    | Múltiplos. Cada item de serviço poderá ter seu próprio prestador.                                           |
| Atividades principais | Uma atividade principal por prestador.                                                                      |
| Anexos                | Anexos de pessoas centralizados; anexos de OS, estoque e financeiro permanecem em suas próprias estruturas. |

Com isso, **não há pendências conceituais nas quatro decisões que estavam aguardando confirmação**. O modelo aprovado também mantém os princípios já definidos: pessoas independentes dos papéis, representantes vinculados a fornecedores por meio de pessoas, catálogo único de atividades profissionais e usuários do sistema independentes do cadastro de pessoas.

Vou avançar para a Etapa 2, preservando as estruturas atuais que continuam válidas e tratando a migração como uma evolução do banco existente — não como uma recriação que descarte dados.

## **Etapa 2 — DDL e plano de migração**

Entregáveis preparados

Analisei novamente o dump SQL original do banco `oficina_db`, gerado no MySQL 8.0.44. Ele contém 64 tabelas e suas estruturas, mas não contém os registros de negócio.&#x20;

Texto colado(1).txt



Preparei dois arquivos:

**1. DDL MySQL 8**

Criação das novas tabelas, alterações nas estruturas existentes, relacionamentos, índices, restrições e consultas de validação.

Baixar oficina_motos_etapa2_ddl_mysql8.sql

**2. Plano de migração**

Documento Markdown com as fases de execução, regras de conversão, validações, cuidados com dados históricos e estratégia de retirada das tabelas antigas.

Baixar oficina_motos_etapa2_plano_migracao.md

### **O que o DDL contempla**

| Área           | Alterações                                                         |
| -------------- | ------------------------------------------------------------------ |
| Pessoas        | Cadastro central, PF, PJ, contatos, endereços, documentos e anexos |
| Clientes       | Associação com `cad_pessoas`                                       |
| Fornecedores   | Associação com `cad_pessoas`                                       |
| Representantes | Associação com pessoas cadastradas                                 |
| Prestadores    | Nova estrutura profissional                                        |
| Mecânicos      | Especialização de prestadores                                      |
| Atividades     | Catálogo profissional único e associação N:N                       |
| OS             | Executor e atividade por item; veículo opcional                    |
| Estoque        | Preservação de movimentações e histórico                           |
| Financeiro     | Preservação de pagamentos e relacionamentos                        |
| Segurança      | Usuários continuam independentes de pessoas                        |

### **Atenção antes de executar**

Uma distinção importante: o SQL entregue é o **DDL completo da evolução do banco atual**, e não um script para criar um banco vazio do zero. Ele preserva as tabelas existentes e prepara a transição para o modelo V2.

Também deixei deliberadamente algumas etapas de migração condicionadas à validação dos dados:

1. Não criei pessoas automaticamente para cada cliente, fornecedor e mecânico, pois isso poderia reproduzir as duplicidades que estamos tentando eliminar.
2. Não atribuí automaticamente o mecânico da OS a todos os seus itens.
3. Não removi as tabelas antigas.
4. A restrição de CPF/CNPJ único só deve ser ativada depois da conciliação dos documentos.

Isso é especialmente importante porque o dump contém somente a estrutura. Não temos como garantir a correspondência entre pessoas ou executores históricos sem analisar os registros.

**Minha recomendação:** não executar ainda em produção. Primeiro, restaurar uma cópia do banco atual, executar a expansão em homologação e validar o resultado.

## **Próxima etapa técnica**

A sequência mais segura será:

1. Executar o DDL em uma cópia do banco.
2. Gerar o diagnóstico dos dados atuais.
3. Construir o backfill com os registros reais.
4. Validar as novas relações e os históricos.
5. Só então adaptar a API C# e o frontend Angular.

Assim evitamos fazer uma refatoração bonita no banco e descobrir depois que ela quebrou o funcionamento da aplicação.



***************************************************************************


