/* ====================================================================================================
    CAMADA SILVER - PROFILING DA TABELA BRONZE ORDERS

    Objetivos:
    - Explorar os dados gerados pelo script Python armazenados na tabela bronze.orders
    - Identificar campos relevantes
    - Identificar problemas de qualidade, como valores nulos, inconsistências e outliers

    Observações:
    - Os dados estão armazenados em formato JSONB na tabela bronze.orders
    - É necessário extrair os campos relevantes do JSON para análise futura
    ==================================================================================================== */

-- Identificar granularidade dos dados (um pedido *shopify_id* por linha)
SELECT
    COUNT(*) AS qtd_linhas,
    COUNT(DISTINCT shopify_id) AS qtd_pedidos_unicos
FROM bronze.orders;

-- Checar duplicidade em shopify_id (mantido mesmo sem ocorrência, pois qtd_linhas = qtd_pedidos_unicos, para monitoramento futuro)
SELECT
    shopify_id,
    COUNT(*) AS qtd_ocorrencias
FROM bronze.orders
GROUP BY shopify_id
HAVING COUNT(*) > 1;

-- Verificar nulicidade da PK
SELECT
    COUNT(*)
FROM bronze.orders
WHERE shopify_id IS NULL;

-- Verificar campos críticos nulos
SELECT
    COUNT(*) FILTER (WHERE payload ->> 'customer_id' IS NULL OR payload ->> 'customer_id' = '') AS qtd_customer_id_nulo,
    COUNT(*) FILTER (WHERE payload ->> 'created_at' IS NULL OR payload ->> 'created_at' = '') AS qtd_created_at_nulo,
    COUNT(*) FILTER (WHERE payload ->> 'total_price' IS NULL OR payload ->> 'total_price' = '') AS qtd_total_price_nulo
FROM bronze.orders;

-- Verificar preço inválido por item de line_items (negativo, zero ou nulo)
SELECT *
FROM bronze.orders o
CROSS JOIN LATERAL jsonb_array_elements(o.payload -> 'line_items') AS li
WHERE (li ->> 'price') IS NULL OR (li ->> 'price') = '' OR (li ->> 'price')::NUMERIC <= 0;

-- Verificar formato de total_price (validação simples com REGEX)
SELECT *
FROM bronze.orders
WHERE (payload ->> 'total_price') !~ '^\d+(\.\d{1,2})?$';

-- Verificar valores inválidos em total_price (negativos ou zero)
SELECT *
FROM bronze.orders
WHERE (payload ->> 'total_price')::NUMERIC <= 0;

-- Verificar formato de data (campo created_at)
SELECT *
FROM bronze.orders
WHERE (payload ->> 'created_at') !~ '^\d{4}-\d{2}-\d{2}';

-- Verificar datas inválidas (campo created_at)
SELECT *
FROM bronze.orders
WHERE (payload ->> 'created_at') IS NOT NULL
    AND (payload ->> 'created_at')::TIMESTAMP IS NULL;

-- Verificar datas impossíveis (campo created_at)
SELECT *
FROM bronze.orders
WHERE (payload ->> 'created_at')::TIMESTAMP > CURRENT_TIMESTAMP;

-- Verificar integridade dos itens do pedido (pedidos sem itens)
SELECT *
FROM bronze.orders
WHERE jsonb_array_length(payload -> 'line_items') = 0;  

-- Verificar pedidos com quantidade total de itens negativa ou zero
SELECT 
    o.shopify_id
FROM bronze.orders o
CROSS JOIN LATERAL jsonb_array_elements(o.payload -> 'line_items') AS li
GROUP BY o.shopify_id
HAVING SUM((li ->> 'quantity')::INT) <= 0;

-- Verificar pedidos sem clientes associados
SELECT
    COUNT(*) AS qtd_pedidos_sem_cliente
FROM bronze.orders o
LEFT JOIN bronze.customers c ON (o.payload ->> 'customer_id')::BIGINT = c.shopify_id
WHERE c.shopify_id IS NULL;

-- Verificar outliers em total_price (valores muito altos)
SELECT
    (payload ->> 'total_price')::NUMERIC AS total_price
FROM bronze.orders
ORDER BY total_price DESC;

-- Verificar quantidade de itens por pedido e quantidade total de itens
SELECT
    o.shopify_id,
    COUNT(*) AS qtd_tipos_produto,
    SUM((li ->> 'quantity')::INT) AS qtd_total_itens
FROM bronze.orders o
CROSS JOIN LATERAL jsonb_array_elements(o.payload -> 'line_items') AS li
GROUP BY o.shopify_id
ORDER BY qtd_total_itens DESC;

-- Verificar pedidos com id nulo ou vazio dentro do array de line_items
SELECT *
FROM bronze.orders o
CROSS JOIN LATERAL jsonb_array_elements(o.payload -> 'line_items') AS li
WHERE li ->> 'product_id' IS NULL;

-- Verificar cliente inexistente (customer_id sem correspondência na tabela bronze.customers)
SELECT *
FROM bronze.orders o
LEFT JOIN bronze.customers c ON (o.payload ->> 'customer_id')::BIGINT = c.shopify_id
WHERE c.shopify_id IS NULL;

-- Verificar produto inexistente em line_items (product_id sem correspondência na tabela bronze.products)
SELECT *
FROM bronze.orders o
CROSS JOIN LATERAL jsonb_array_elements(o.payload -> 'line_items') AS li
LEFT JOIN bronze.products p
    ON (li ->> 'product_id')::BIGINT = p.shopify_id
WHERE p.shopify_id IS NULL;

-- Verificar inconsistência de total_price (total_price do pedido diferente da soma dos preços dos itens)
SELECT
    o.shopify_id,
    o.payload ->> 'total_price' AS total_price_pedido,
    SUM((li ->> 'price')::NUMERIC * (li ->> 'quantity')::INT) AS total_line_items
FROM bronze.orders o
CROSS JOIN LATERAL jsonb_array_elements(o.payload -> 'line_items') AS li
GROUP BY o.shopify_id, o.payload ->> 'total_price'
HAVING (o.payload ->> 'total_price')::NUMERIC <> SUM((li ->> 'price')::NUMERIC * (li ->> 'quantity')::INT);

-- Verificar consistência de financial_status (financial_status do pedido deve ser 'paid', 'pending' ou 'refunded')
SELECT *
FROM bronze.orders
WHERE (payload ->> 'financial_status') NOT IN ('paid', 'pending', 'refunded');