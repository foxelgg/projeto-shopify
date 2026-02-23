/* ====================================================================================================
    CAMADA BRONZE
    - Este arquivo documenta a criação das tabelas da camada BRONZE do projeto.

    - O intuito das tabelas dessa camada é armazenar os dados exatamente como foram coletados, sem 
    transformações, modelagens ou interpretações. 

    - As tabelas bronze armazenarão JSON bruto, com o objetivo de preservar fidelidade à API, permitir
    reprocessamento e simular ambiente real. 

    - As tabelas que serão criadas serão:
        - bronze.products
        - bronze.orders
        - bronze.customers
    ==================================================================================================== */

-- Criação da tabela bronze.products
CREATE TABLE IF NOT EXISTS bronze.products (
    id BIGSERIAL PRIMARY KEY,
    shopify_id BIGINT,
    payload JSONB NOT NULL,
    extracted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Criação da tabela bronze.orders
CREATE TABLE IF NOT EXISTS bronze.orders (
    id BIGSERIAL PRIMARY KEY,
    shopify_id BIGINT,
    payload JSONB NOT NULL,
    extracted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Criação da tabela bronze.customers
CREATE TABLE IF NOT EXISTS bronze.customers (
    id BIGSERIAL PRIMARY KEY,
    shopify_id BIGINT,
    payload JSONB NOT NULL,
    extracted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);