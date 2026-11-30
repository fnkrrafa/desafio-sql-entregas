-- =========================================
-- DESAFIO SQL: ENTREGAS
-- =========================================

-- =========================================
-- 1. EXPLORAÇÃO
-- =========================================

-- Primeira olhada nos dados
SELECT * FROM entregas LIMIT 10;

-- Quais nomes de transportadora existem e quantas linhas cada um tem
-- Achado: ' serra ' e 'Serra' são a mesma transportadora;
-- 51.090 linhas com NULL e 44.247 com texto vazio ou só espaços
SELECT transportadora, COUNT(*)
FROM entregas
GROUP BY transportadora;

-- Linhas sem id_entrega
-- Achado: 49.505
SELECT COUNT(*) FROM entregas WHERE id_entrega IS NULL;

-- Ids que aparecem mais de uma vez
-- Achado: 159.694 (inclui o grupo dos NULL)
SELECT COUNT(*) FROM (
  SELECT id_entrega
  FROM entregas
  GROUP BY id_entrega
  HAVING COUNT(*) > 1
);

-- Existe entrega repetida com transportadoras diferentes?
-- Achado: 0. Toda repetição é cópia da mesma entrega,
-- então basta remover as duplicatas com DISTINCT
SELECT COUNT(*) FROM (
  SELECT id_entrega
  FROM entregas
  WHERE id_entrega IS NOT NULL
    AND TRIM(transportadora) <> ''
  GROUP BY id_entrega
  HAVING COUNT(DISTINCT UPPER(TRIM(transportadora))) > 1
);

-- =========================================
-- 2. TRANSFORMAÇÃO
-- =========================================
-- - Padroniza o nome: tira espaços das pontas (TRIM) e deixa só a
--   primeira letra maiúscula (ex.: ' serra ' -> 'Serra')
-- - Descarta linhas sem id_entrega
-- - Descarta linhas sem transportadora (NULL, vazio ou só espaços)
-- - DISTINCT mantém uma linha por entrega

DROP TABLE IF EXISTS entregas_limpas;

CREATE TABLE entregas_limpas AS
SELECT DISTINCT
  id_entrega,
  UPPER(SUBSTR(TRIM(transportadora), 1, 1))
    || LOWER(SUBSTR(TRIM(transportadora), 2)) AS transportadora
FROM entregas
WHERE id_entrega IS NOT NULL
  AND TRIM(transportadora) <> '';

-- =========================================
-- 3. CONFERÊNCIA
-- =========================================

-- Cinco linhas da tabela limpa
SELECT * FROM entregas_limpas LIMIT 5;

-- Linhas antes e depois da limpeza
-- Resultado: antes 5.000.000, depois 4.699.454
SELECT
  (SELECT COUNT(*) FROM entregas)        AS antes,
  (SELECT COUNT(*) FROM entregas_limpas) AS depois;

-- Nenhum id repetido na tabela limpa (resultado: 0)
SELECT COUNT(*) FROM (
  SELECT id_entrega FROM entregas_limpas
  GROUP BY id_entrega HAVING COUNT(*) > 1
);

-- Só 4 transportadoras, sem NULL e sem vazio
SELECT transportadora, COUNT(*) AS entregas
FROM entregas_limpas
GROUP BY transportadora
ORDER BY entregas DESC;

-- =========================================
-- RESPOSTA
-- =========================================
-- A transportadora com mais entregas é a Serra, com 1.879.785 entregas.
-- Antes da padronização ela parecia empatada com as outras, porque os
-- registros estavam divididos entre 'Serra' e ' serra '.
