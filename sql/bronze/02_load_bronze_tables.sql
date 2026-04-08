/* ====================================================================================================
    CAMADA BRONZE - CARGA DAS TABELAS BRONZE
    - Esse arquivo documenta a carga de dados brutos (JSON) nas tabelas bronze.customers e
    bronze.orders.

    - Os dados foram gerados via script Python e armazenados em data/bronze/ em formato JSON, simulando
    o processo de extração da API Shopify.

    - A tabela bronze.products já foi carregada via script Python, e o script pode ser consultado em
    scripts/extract/load_products_to_db.py.

    - A carga foi realizada via terminal PSQL, utilizando o comando \COPY para leitura de arquivos locais.
    O processo foi dividido em 3 etapas, e é explicado neste documento.

    - Mantemos o padrão de armazenar:
        - shopify_id -> Chave rastreável
        - payload -> JSON bruto completo
    ==================================================================================================== */

-- =====================================
-- PRÉ-ETAPA: CONECTAR AO TERMINAL PSQL
-- =====================================
-- No terminal, conectei ao banco de dados PostgreSQL utilizando o comando:
-- psql -U nome_usuario -d nome_banco -h nome_host -p porta

-- =================================
-- ETAPA 1: CRIAR TABELA TEMPORÁRIA
-- =================================
-- No terminal, criei tabelas temporárias para as tabelas customers e orders, para facilitar a carga dos dados JSON brutos. Utilizei os comandos, também no terminal:
-- CREATE TEMP TABLE temp_customers (data JSONB);
-- CREATE TEMP TABLE temp_orders (data JSONB);

-- =====================================
-- ETAPA 2: CARGA DOS DADOS JSON BRUTOS
-- =====================================
-- Executado via terminal, os seguintes comandos:
-- \COPY temp_customers(data) FROM 'data/bronze/customers.jsonl';
-- \COPY temp_orders(data) FROM 'data/bronze/orders.jsonl';

-- ===================================
-- ETAPA 3: INSERT NAS TABELAS BRONZE
-- ===================================
-- Após a carga dos dados na tabela temporária, executei os seguintes comandos no terminal para inserir os dados nas tabelas bronze definitivas:
-- INSERT INTO bronze.customers (shopify_id, payload)
-- SELECT (data ->> 'id')::BIGINT, data
-- FROM temp_customers;

-- INSERT INTO bronze.orders (shopify_id, payload)
-- SELECT (data ->> 'id')::BIGINT, data
-- FROM temp_orders;