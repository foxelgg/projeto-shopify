/* ====================================================================================================
    CAMADA SILVER
    - Este arquivo documenta a criação da tabela da camada SILVER silver.products.

    - O objetivo dessa camada é transformar os dados brutos da camada BRONZE em um formato mais estruturado,
    com tipagem correta de dados e correção de problemas de qualidade detectados no profiling.

    - Após transformação e carga, serão realizadas validações para garantir a integridade e qualidade
    dos dados na tabela silver.products.

    - As tabelas que serão criadas serão:
        - silver.products
    ==================================================================================================== */

-- ==================================
-- CRIAÇÃO DA TABELA SILVER.PRODUCTS
-- ==================================
DROP TABLE IF EXISTS silver.products;

CREATE TABLE silver.products AS
SELECT
    p.shopify_id,
    p.payload ->> 'title' AS title,
    LOWER(TRIM(p.payload ->> 'vendor')) AS vendor,
    COALESCE(NULLIF(p.payload ->> 'product_type', ''), 'Unknown') AS product_type,
    p.payload ->> 'status' AS status,
    (p.payload ->> 'created_at')::TIMESTAMP AS created_at,
    (v ->> 'id')::BIGINT AS variant_id,
    CASE
        WHEN (v ->> 'price') ~ '^\d+(\.\d{1,2})?$' THEN (v ->> 'price')::NUMERIC 
        ELSE NULL
    END AS price,
    CASE
        WHEN (v ->> 'inventory_quantity') ~ '^\d+$' THEN (v ->> 'inventory_quantity')::INTEGER
        ELSE NULL
    END AS inventory_quantity,
    CASE
        WHEN p.payload ->> 'status' = 'active'
        THEN TRUE ELSE FALSE
    END AS is_active,
    CASE
        WHEN (v ->> 'price') ~ '^\d+(\.\d{1,2})?$' AND (v ->> 'price')::NUMERIC > 0
        THEN TRUE ELSE FALSE
    END AS is_valid_price,
    CASE
        WHEN (v ->> 'inventory_quantity')::INTEGER > 0 
        THEN TRUE ELSE FALSE
    END AS is_in_stock,
    CASE
        WHEN p.payload ->> 'status' = 'active' AND (v ->> 'inventory_quantity')::INTEGER = 0
        THEN TRUE ELSE FALSE
    END AS inventory_inconsistency,
    ARRAY(
        SELECT DISTINCT TRIM(LOWER(tag)) 
        FROM UNNEST(STRING_TO_ARRAY(p.payload ->> 'tags', ',')) AS tag
        WHERE TRIM(tag) <> ''
    ) AS tags_array
FROM bronze.products p
CROSS JOIN LATERAL jsonb_array_elements(p.payload -> 'variants') AS v;

-- ==============================================
-- VALIDAÇÃO PÓS-CARGA DA TABELA SILVER_PRODUCTS
-- ==============================================

-- Contagem comparativa de linhas
SELECT
    (SELECT COUNT(*) FROM bronze.products) AS bronze_linhas,
    (SELECT COUNT(*) FROM silver.products) AS silver_linhas; -- O número de linhas aumenta porque o grão mudou para variante por linha

-- Verificação de PK nula
SELECT
    COUNT(*) AS pk_nulas
FROM silver.products
WHERE variant_id IS NULL;

-- Verificação de PK duplicada
SELECT
    variant_id,
    COUNT(*) AS duplicados
FROM silver.products
GROUP BY variant_id
HAVING COUNT(*) > 1;

-- Verificação de distribuição de status
SELECT
    status,
    COUNT(*) AS qtd
FROM silver.products
GROUP BY status;

-- Verificação de flags
SELECT
    COUNT(*) FILTER (WHERE is_active IS FALSE) AS inactives,
    COUNT(*) FILTER (WHERE is_valid_price IS FALSE) AS invalid_price,
    COUNT(*) FILTER (WHERE is_in_stock IS FALSE) AS out_of_stock,
    COUNT(*) FILTER (WHERE inventory_inconsistency IS TRUE) AS inventory_inconsistencies
FROM silver.products;

-- Verificação de consistência entre flags
SELECT *
FROM silver.products
WHERE is_valid_price = FALSE 
    AND price IS NOT NULL
    AND price > 0; -- Não deve retornar resultados, porque a flag de preço inválido só é FALSE quando o preço é nulo ou menor/igual a zero

SELECT *
FROM silver.products
WHERE is_active = FALSE
    AND inventory_inconsistency = TRUE; -- Não deve retornar resultados, porque só active pode apresentar inventory inconsistency

