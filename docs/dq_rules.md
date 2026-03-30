# Data Quality Rules - Dataset Shopify

## Objetivo
Definir regras de qualidade de dados para o dataset de produtos, com o intuito de garantir a confiabilidade dos dados para as camadas Silver e Gold.

## Dataset
Fonte: Shopify API
Tabela: bronze.products
Granularidade: Um produto (shopify_id) por linha.

## Regras de Qualidade de Dados

### 1. Integridade da Chave Primária (PK)

* Regra: 'shopify_id' deve ser única e não nula
* Diagnóstico: Nenhuma duplicação ou dado nulo encontrado
* Decisão: Usar 'shopify_id' como chave primária na camada Silver

### 2. Título do Produto

* Regra: 'title' deve ser não nulo/vazio
* Diagnóstico: Nenhum 'title' nulo ou vazio
* Decisão: Manter como está

### 3. Descrição do Produto

* Regra: 'body_html' deve ser não nulo/vazio (problema não crítico)
* Diagnóstico: 20 registros com 'body_html' nulo ou vazio
* Impacto: Afeta a experiência do usuário e SEO, mas não a análise dos dados
* Decisão: Manter os registros sem descartar nada

### 4. Categoria do Produto

* Regra: 'product_type' deve ser não nulo/vazio
* Diagnóstico: 1 registro com categoria vazia
* Impacto: Afeta análises por categoria
* Decisão: Atribuir categoria 'Unknown' para valores nulos/vazios para evitar perda de dados e garantir análises consistentes

### 5. Consistência de Fornecedor

* Regra: Nomes de 'vendor' devem ser padronizados
* Diagnóstico: 1 registro com erro de digitação em 'vendor' ('portfolio-analytics-story')
* Impacto: Afeta agregações por 'vendor'
* Decisão: Padronizar nomes de 'vendor' na camada Silver

### 6. Status do Produto

* Regra: Valor de 'status' deve ser válido ('active', 'draft', 'archived')
* Diagnóstico: Maioria 'active', todos válidos
* Decisão: Manter todos os 'status' e filtrar apenas 'active' quando necessário para análise

### 7. Integridade das Variantes

* Regra: Todos os produtos devem ter ao menos uma variante
* Diagnóstico: Nenhum registro sem variantes
* Decisão: Manter como está

### 8. Validação de Preços

* Regra: 'price' deve ser númerico e maior que zero
* Diagnóstico: Um registro com 'price' = 0
* Impacto: Cálculos de receita inválidos 
* Decisão: Todos os registros serão mantidos na tabela, porém, será atribuída uma flag 'is_valid_price' e registros inválidos serão excluídos de métricas financeiras

### 9. Consistência do Inventário

* Regra: 'inventory_quantity' deve ser maior que zero quando 'status' for igual a 'active'
* Diagnóstico: 6 registros com 'inventory_quantity' = 0 e 'status' = 'active'
* Impacto: Inconsistência operacional (produto disponível mas sem estoque)
* Decisão: Manter dados, mas atribuir flag 'is_in_stock' e flag 'inventory_inconsistency' para casos de 'status' = 'active' e 'inventory_quantity' = 0

### 10. Consistência de Tags

* Regra: 'tags' deve ser não nulo/vazio e seguir padrão consistente
* Diagnóstico: 4 registros com 'tags' nulo/vazio e registros com inconsistências de formatação
* Impacto: Compromete análises por segmentação e dificulta filtros e agrupamentos
* Decisão: Normalizar 'tags' na camada Silver (lowercase, remoção de espaços extras, separação em arrays estruturados)

## Considerações Finais

* Nem todos os problemas necessitam a remoção de dados, alguns dados são relevantes para o negócio e devem ser preservados
* Na camada Silver, transformações serão aplicadas com base nas regras descritas neste documento
* Essas regras asseguram a confiabilidade dos dados, o que permitirá análises financeiras e operacionais com resultados fidedignos
