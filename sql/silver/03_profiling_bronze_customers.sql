/* ====================================================================================================
    CAMADA SILVER - PROFILING DA TABELA BRONZE CUSTOMERS

    Objetivos:
    - Explorar os dados gerados pelo script Python armazenados na tabela bronze.customers
    - Identificar campos relevantes
    - Identificar problemas de qualidade, como valores nulos, inconsistências e outliers

    Observações:
    - Os dados estão armazenados em formato JSONB na tabela bronze.customers
    - É necessário extrair os campos relevantes do JSON para análise futura
    ==================================================================================================== */

-- Identificar granularidade dos dados (um cliente *shopify_id* por linha)
SELECT
    COUNT(*) AS qtd_linhas,
    COUNT(DISTINCT shopify_id) AS qtd_clientes_unicos
FROM bronze.customers;

-- Checar duplicidade em shopify_id (mantido mesmo sem ocorrência, pois qtd_linhas = qtd_clientes_unicos, para monitoramento futuro)
SELECT
    shopify_id,
    COUNT(*) AS qtd_ocorrencias
FROM bronze.customers
GROUP BY shopify_id
HAVING COUNT(*) > 1;

-- Verificar nulicidade da PK
SELECT
    COUNT(*)
FROM bronze.customers
WHERE shopify_id IS NULL;

-- Verificar campos críticos nulos
SELECT
    COUNT(*) FILTER (WHERE payload ->> 'email' IS NULL OR payload ->> 'email' = '') AS qtd_email_nulo,
    COUNT(*) FILTER (WHERE payload ->> 'first_name' IS NULL OR payload ->> 'first_name' = '') AS qtd_first_name_nulo,
    COUNT(*) FILTER (WHERE payload ->> 'last_name' IS NULL OR payload ->> 'last_name' = '') AS qtd_last_name_nulo,
    COUNT(*) FILTER (WHERE payload ->> 'created_at' IS NULL OR payload ->> 'created_at' = '') AS qtd_created_at_nulo
FROM bronze.customers;

-- Verificar e-mails com formato inválido (validação simples de presença de '@')
SELECT *
FROM bronze.customers
WHERE payload ->> 'email' NOT LIKE '%@%';

-- Verificar e-mails duplicados
SELECT 
    payload ->> 'email' AS email,
    COUNT(*) AS qtd
FROM bronze.customers
GROUP BY email
HAVING COUNT(*) > 1;

-- Verificar clientes com nome completo vazio
SELECT *
FROM bronze.customers
WHERE (payload ->> 'first_name' IS NULL OR payload ->> 'first_name' = '')
    AND (payload ->> 'last_name' IS NULL OR payload ->> 'last_name' = '');

-- Verificar datas com formato inválido (campo created_at)
SELECT *
FROM bronze.customers
WHERE (payload ->> 'created_at') !~ '^\d{4}-\d{2}-\d{2}';

-- Verificar datas inválidas (campo created_at)
SELECT *
FROM bronze.customers
WHERE (
    payload ->> 'created_at'
) IS NOT NULL AND (
    payload ->> 'created_at'
)::TIMESTAMP IS NULL;

-- Verificar datas impossíveis (campo created_at)
SELECT *
FROM bronze.customers
WHERE (payload ->> 'created_at')::TIMESTAMP > CURRENT_TIMESTAMP;

-- Verificar outlier de volume de clientes por data (campo created_at)
SELECT
    DATE((payload ->> 'created_at')::TIMESTAMP) AS data,
    COUNT(*) AS qtd_clientes
FROM bronze.customers
GROUP BY data
ORDER BY qtd_clientes DESC;