# Data Quality Rules - Dataset Shopify

## Objetivo
Definir regras de qualidade de dados para o dataset de produtos, com o intuito de garantir a confiabilidade dos dados para as camadas Silver e Gold.

## Visão Geral dos Datasets
|      Tabela      |    Granularidade    |
| ---------------- | ------------------- |
| bronze.products  | 1 produto por linha | 
| bronze.customers | 1 cliente por linha |
| bronze.orders    | 1 pedido por linha  |

# 🔵 TABELA PRODUCTS 

## Dataset
Fonte: Shopify API
Tabela: bronze.products
Granularidade: Um produto (shopify_id) por linha.

## Regras de Qualidade de Dados

### 1. Integridade da Chave Primária (PK)

* Regra: 'shopify_id' deve ser única e não nula
* Diagnóstico: Nenhuma duplicação ou dado nulo identificado
* Decisão: Definir 'shopify_id' como chave primária na camada Silver

### 2. Título do Produto

* Regra: 'title' deve ser não nulo/vazio
* Diagnóstico: Nenhum 'title' nulo ou vazio identificado
* Decisão: Manter como está

### 3. Descrição do Produto

* Regra: 'body_html' deve ser não nulo/vazio (problema não crítico)
* Diagnóstico: 20 registros com 'body_html' nulo ou vazio identificados
* Impacto: Afeta a experiência do usuário e SEO, mas não a análise dos dados
* Decisão: Manter os registros sem descartar nada

### 4. Categoria do Produto

* Regra: 'product_type' deve ser não nulo/vazio
* Diagnóstico: 1 registro com categoria vazia identificado
* Impacto: Afeta análises por categoria
* Decisão: Atribuir categoria 'Unknown' para valores nulos/vazios para evitar perda de dados e garantir análises consistentes

### 5. Consistência de Fornecedor

* Regra: Nomes de 'vendor' devem ser padronizados
* Diagnóstico: 1 registro com erro de digitação em 'vendor' ('portfolio-analytics-story') identificado
* Impacto: Afeta agregações por 'vendor'
* Decisão: Padronizar nomes de 'vendor' na camada Silver

### 6. Status do Produto

* Regra: Valor de 'status' deve ser válido ('active', 'draft', 'archived')
* Diagnóstico: Maioria 'active', todos válidos
* Decisão: Manter todos os 'status' e filtrar apenas 'active' quando necessário para análise

### 7. Integridade das Variantes

* Regra: Todos os produtos devem ter ao menos uma variante
* Diagnóstico: Nenhum registro sem variantes identificado
* Decisão: Manter como está

### 8. Validação de Preços

* Regra: 'price' deve ser númerico e maior que zero
* Diagnóstico: Um registro com 'price' = 0 identificado
* Impacto: Cálculos de receita inválidos 
* Decisão: Todos os registros serão mantidos na tabela, porém, será atribuída uma flag 'is_valid_price' e registros inválidos serão excluídos de métricas financeiras

### 9. Consistência do Inventário

* Regra: 'inventory_quantity' deve ser maior que zero quando 'status' for igual a 'active'
* Diagnóstico: 6 registros com 'inventory_quantity' = 0 e 'status' = 'active' identificados
* Impacto: Inconsistência operacional (produto disponível mas sem estoque)
* Decisão: Manter dados, mas atribuir flag 'is_in_stock' e flag 'inventory_inconsistency' para casos de 'status' = 'active' e 'inventory_quantity' = 0

### 10. Consistência de Tags

* Regra: 'tags' deve ser não nulo/vazio e seguir padrão consistente
* Diagnóstico: 4 registros com 'tags' nulo/vazio e registros com inconsistências de formatação identificados
* Impacto: Compromete análises por segmentação e dificulta filtros e agrupamentos
* Decisão: Normalizar 'tags' na camada Silver (lowercase, remoção de espaços extras, separação em arrays estruturados)

# 🟢 TABELA CUSTOMERS

## Dataset
Fonte: Dados simulados a partir de script Python
Tabela: bronze.customers
Granularidade: um cliente (shopify_id) por linha

## Regras de Qualidade de Dados

### 1. Integridade da Chave Primária (PK)

* Regra: 'shopify_id' deve ser único e não nulo/vazio
* Diagnóstico: Nenhuma duplicação ou dado nulo identificado
* Decisão: Definir 'shopify_id' como chave primária na camada Silver

### 2. Unicidade de Cliente (Baseado em E-mail)

* Regra: Cada cliente deve possuir um 'email' único
* Diagnóstico: 7 registros com 'email' duplicado identificados
* Impacto: Superestimação da base de clientes e distorção em métricas
* Decisão: Manter dados e tratar duplicidades em análises

### 3. Validação e Padronização de E-mail

* Regra: 'email' deve seguir um formato válido, não nulo/vazio e padronizado
* Diagnóstico: 2 registros inválidos e possíveis variações de formatação identificados
* Impacto: Afeta comunicação e deduplicação
* Decisão: Marcar e-mails inválidos criando a flag 'is_valid_email' e padronizar e-mails com LOWER() e TRIM()

### 4. Consistência de Nomes

* Regra: 'first_name' e 'last_name' devem ser não nulos ou vazios
* Diagnóstico: 6 registros de 'first_name' nulos identificados
* Impacto: Dificulta agregações e agrupamentos por cliente
* Decisão: Atribuir 'first_name' = 'Unknown' para dados nulos para garantir consistência em análises

### 5. Validação de Datas

* Regra: 'created_at' deve ser não nulo/vazio, ter formato válido e ser uma data possível
* Diagnóstico: Nenhuma inconsistência em 'created_at' identificada
* Decisão: Manter como está

### 6. Padronização de Textos

* Regra: Campos textuais devem ser padronizados
* Diagnóstico: Possíveis variações de castings e espaçamento
* Impacto: Afeta agrupamentos e comparações
* Decisão: Aplicar LOWER() e TRIM() na camada Silver

# 🔴 TABELA ORDERS

## Dataset
Fonte: Dados simulados a partir de script Python
Tabela: bronze.orders
Granularidade: Um pedido (shopify_id) por linha

## Regras de Qualidade de Dados

### 1. Integridade da Chave Primária (PK)

* Regra: 'shopify_id' deve ser único e não nulo/vazio
* Diagnóstico: Nenhuma duplicação ou dado nulo identificado
* Decisão: Definir 'shopify_id' como chave primária na camada Silver

### 2. Integridade da Chave Estrangeira 'customer_id' (FK)

* Regra: 'customer_id' deve ser não nulo/vazio e ter correspondência com 'shopify_id' da tabela bronze.customers
* Diagnóstico: 5 registros de 'customer_id' nulo/vazio identificados, nenhum registro de FK quebrada identificado
* Impacto: Quebra de análises por cliente
* Decisão: Manter registros, mas criar flag 'has_customer' para sinalizar dados inconsistentes

### 3. Integridade da Chave Estrangeira 'product_id' (FK)

* Regra: 'product_id' deve ser não nulo/vazio e ter correspondência com 'shopify_id' da tabela bronze.products
* Diagnóstico: Nenhuma inconsistência identificada
* Decisão: Manter como está

### 4. Integridade dos Itens do Pedido

* Regra: Todos os pedidos devem ter dados dentro do array 'line_items'
* Diagnóstico: Nenhuma inconsistência identificada
* Decisão: Manter como está

### 5. Consistência de Preços

* Regra: 'price' deve ser não nulo/vazio e maior que zero
* Diagnóstico: 27 registros de 'price' nulo/vazio ou menor ou igual a zero identificados
* Impacto: Afeta diretamente métricas financeiras e também gera inconsistências no campo 'total_price'
* Decisão: Manter registros mas criar flag 'is_valid_price' para marcar valores inválidos

### 6. Consistência de Quantidade de Itens

* Regra: 'quantity' deve ser não nulo/vazio e maior que zero
* Diagnóstico: 3 registros de 'quantity' nulo/vazio ou menor ou igual a zero identificados
* Impacto: Gera inconsistências nos pedidos e no campo 'total_price'
* Decisão: Manter registros mas criar flag 'is_valid_quantity' para marcar valores inválidos

### 7. Integridade de Valor Total do Pedido

* Regra: 'total_price' deve ser igual à soma de 'price' * 'quantity' dos itens
* Diagnóstico: 29 registros com inconsistências identificados
* Impacto: Divergência em métricas financeiras
* Decisão: Manter registros, mas criar flag de inconsistência 'is_total_consistent'

### 8. Validação de Datas

* Regra: 'created_at' deve ser não nulo/vazio, ter formato válido e ser uma data possível
* Diagnóstico: Nenhuma inconsistência em 'created_at' identificada
* Decisão: Manter como está

### 9. Validação de Status Financeiro

* Regra: 'financial_status' deve conter valores válidos ('paid', 'pending', 'refunded')
* Diagnóstico: Nenhuma inconsistência identificada
* Decisão: Manter como está

## Considerações Finais

* Nem todos os problemas necessitam a remoção de dados, alguns dados são relevantes para o negócio e devem ser preservados
* Na camada Silver, transformações serão aplicadas com base nas regras descritas neste documento
* Essas regras asseguram a confiabilidade dos dados, o que permitirá análises financeiras e operacionais com resultados fidedignos
