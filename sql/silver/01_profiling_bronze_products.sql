/* ====================================================================================================
    CAMADA SILVER - PROFILING DA TABELA BRONZE PRODUCTS

    Objetivos:
    - Entender a estrutura dos dados vindos da API Shopify
    - Identificar campos relevantes
    - Identificar problemas de qualidade, como valores nulos, inconsistências e outliers

    Observações:
    - Os dados estão armazenados em formato JSONB na tabela bronze.products
    - É necessário extrair os campos relevantes do JSON para análise futura
    ==================================================================================================== */

-- Explorar atributos importantes do JSONB
SELECT
    shopify_id,
    payload ->> 'title' AS title,
    payload ->> 'vendor' AS vendor,
    payload ->> 'product_type' AS product_type,
    payload ->> 'status' AS status,
    payload ->> 'handle' AS handle,
    payload ->> 'published_scope' AS published_scope,
    payload ->> 'tags' AS tags,
    payload ->> 'created_at' AS created_at
FROM bronze.products;

-- Identificar granularidade dos dados (um produto *shopify_id* por linha)
SELECT
    COUNT(*) AS qtd_linhas,
    COUNT(DISTINCT shopify_id) AS qtd_produtos_unicos
FROM bronze.products;

-- Checar duplicidade em shopify_id (mantido mesmo sem ocorrência, pois qtd_linhas = qtd_produtos_unicos, para monitoramento futuro)
SELECT
    shopify_id,
    COUNT(*) AS qtd_ocorrencias
FROM bronze.products
GROUP BY shopify_id
HAVING COUNT(*) > 1;

-- Identificar quantidade de variantes por produto
SELECT
    shopify_id,
    payload ->> 'title' AS title,
    jsonb_array_length(payload -> 'variants') AS qtd_variantes
FROM bronze.products
ORDER BY qtd_variantes DESC;

-- Verificar produtos sem variantes
SELECT
    payload ->> 'title' AS title,
    jsonb_array_length(payload -> 'variants') AS qtd_variantes
FROM bronze.products
WHERE jsonb_array_length(payload -> 'variants') = 0;

-- Observar preços explodindo o array de variantes
SELECT
    shopify_id,
    payload ->> 'title' AS title,
    jsonb_array_elements(payload -> 'variants') ->> 'price' AS price
FROM bronze.products;

-- Verificar campos críticos nulos
SELECT
    COUNT(*) FILTER (WHERE payload ->> 'title' IS NULL OR payload ->> 'title' = '') AS title_nulls,
    COUNT(*) FILTER (WHERE payload ->> 'vendor' IS NULL OR payload ->> 'vendor' = '') AS vendor_nulls,
    COUNT(*) FILTER (WHERE payload ->> 'product_type' IS NULL OR payload ->> 'product_type' = '') AS product_type_nulls,
    COUNT(*) FILTER (WHERE payload ->> 'status' IS NULL OR payload ->> 'status' = '') AS status_nulls,
    COUNT(*) FILTER (WHERE payload ->> 'handle' IS NULL OR payload ->> 'handle' = '') AS handle_nulls,
    COUNT(*) FILTER (WHERE payload ->> 'published_scope' IS NULL OR payload ->> 'published_scope' = '') AS published_scope_nulls,
    COUNT(*) FILTER (WHERE payload ->> 'tags' IS NULL OR payload ->> 'tags' = '') AS tags_nulls,
    COUNT(*) FILTER (WHERE payload ->> 'created_at' IS NULL OR payload ->> 'created_at' = '') AS created_at_nulls
FROM bronze.products;

-- Verificar preços inválidos
SELECT
    p.payload ->> 'title' AS title,
    v ->> 'price' AS price
FROM bronze.products p
CROSS JOIN LATERAL jsonb_array_elements(p.payload -> 'variants') AS v
WHERE (v ->> 'price') IS NULL
    OR (v ->> 'price') = ''
    OR (v ->> 'price') !~ '^\d+(\.\d{1,2})?$'
    OR (v ->> 'price')::numeric <= 0;

-- Verificar outliers nos preços
SELECT
    p.payload ->> 'title' AS title,
    v ->> 'price' AS price
FROM bronze.products p
CROSS JOIN LATERAL jsonb_array_elements(p.payload -> 'variants') AS v
ORDER BY (v ->> 'price')::numeric DESC;

-- Verificar duplicidade de handle
SELECT
    payload ->> 'handle' AS handle,
    COUNT(*) AS qtd
FROM bronze.products
GROUP BY handle
HAVING COUNT(*) > 1;

-- Verificar produtos sem descrição
SELECT
    payload ->> 'title' AS title
FROM bronze.products
WHERE payload ->> 'body_html' IS NULL
    OR payload ->> 'body_html' = '';

-- Verificar consistência de nomes em vendors
SELECT 
    payload ->> 'vendor' AS vendor,
    COUNT(*) AS qtd
FROM bronze.products
GROUP BY vendor
ORDER BY qtd DESC;

-- Verificar status dos produtos
SELECT
    payload ->> 'status' AS status,
    COUNT(*) AS qtd_status
FROM bronze.products
GROUP BY status;

-- Verificar consistência de tags
SELECT
    payload ->> 'tags' AS tags,
    COUNT(*) AS qtd
FROM bronze.products
GROUP BY tags
ORDER BY qtd DESC;

-- Verificar produtos sem estoque
SELECT
    p.payload ->> 'title' AS title,
    v ->> 'inventory_quantity' AS inventory_quantity
FROM bronze.products p
CROSS JOIN LATERAL jsonb_array_elements(p.payload -> 'variants') AS v
WHERE (v ->> 'inventory_quantity') IS NULL
    OR (v ->> 'inventory_quantity') = ''
    OR (v ->> 'inventory_quantity')::numeric <= 0;

-- Verificar status dos produtos sem estoque
SELECT
    p.payload ->> 'title' AS title,
    p.payload ->> 'status' AS status,
    v ->> 'inventory_quantity' AS qty
FROM bronze.products p
CROSS JOIN LATERAL jsonb_array_elements(p.payload -> 'variants') AS v
WHERE p.payload ->> 'status' = 'active'
    AND (
        (v ->> 'inventory_quantity') IS NULL
    OR (v ->> 'inventory_quantity') = ''
    OR (v ->> 'inventory_quantity')::numeric <= 0
    );

-- Verificar produtos sem categoria
SELECT
    payload ->> 'title' AS title,
    payload ->> 'product_type' AS categoria
FROM bronze.products
WHERE payload ->> 'product_type' IS NULL
    OR payload ->> 'product_type' = '';

