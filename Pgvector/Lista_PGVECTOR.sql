-- Exercícios para PGVector

-- Este script documenta os passos tomados para completar os exercícios.

-- Parte 1: Configuração do Ambiente e Parte 2: Dados Vetoriais
-- O banco de dados 'ia_semantica' é criado via docker-compose.
-- Conecte-se ao banco de dados 'ia_semantica' antes de executar o restante do script.

-- Exercício 1 e 2: Criar extensões
CREATE EXTENSION IF NOT EXISTS vector;
CREATE EXTENSION IF NOT EXISTS pg_trgm;

-- Exercício 3: Criar tabela
CREATE TABLE IF NOT EXISTS documentos (
  id SERIAL PRIMARY KEY,
  titulo TEXT,
  conteudo TEXT,
  embedding VECTOR(3)
);

-- Exercício 4: Inserir dados
-- Limpar dados existentes para tornar o script idempotente
TRUNCATE TABLE documentos RESTART IDENTITY;
INSERT INTO documentos (titulo, conteudo, embedding) VALUES
('Inteligência Artificial', 'A IA está transformando o mundo.', '[0.1, 0.2, 0.7]'),
('Machine Learning', 'ML é um subcampo da IA.', '[0.2, 0.3, 0.5]'),
('Deep Learning', 'Redes neurais profundas são poderosas.', '[0.3, 0.4, 0.3]'),
('Processamento de Linguagem Natural', 'PLN permite que computadores entendam a linguagem humana.', '[0.4, 0.5, 0.1]'),
('Visão Computacional', 'CV dá aos computadores a capacidade de ver.', '[0.5, 0.6, 0.9]');

-- Parte 3: Consultas Semânticas por Similaridade

-- Exercício 5: Busca por similaridade de Cosseno
-- Encontrar os 3 documentos mais semelhantes a um dado vetor.
SELECT *, 1 - (embedding <=> '[0.8, 0.1, 0.3]') AS similarity
FROM documentos
ORDER BY similarity DESC
LIMIT 3;

-- Exercício 6: Busca por distância L2
-- Encontrar os 3 documentos mais próximos usando distância Euclidiana.
SELECT *, (embedding <-> '[0.8, 0.1, 0.3]') AS distance
FROM documentos
ORDER BY distance ASC
LIMIT 3;

-- Exercício 7: Busca por produto interno
-- Encontrar os 3 documentos mais semelhantes usando produto interno.
SELECT *, (embedding <#> '[0.8, 0.1, 0.3]') AS inner_product
FROM documentos
ORDER BY inner_product DESC
LIMIT 3;

-- Parte 4: Índices Vetoriais

-- Exercício 8 e 9: Criar índice IVFFLAT
-- Nota: O nome do índice pode precisar ser ajustado se já existir.
DROP INDEX IF EXISTS documentos_embedding_idx;
CREATE INDEX documentos_embedding_idx ON documentos USING ivfflat (embedding vector_cosine_ops) WITH (lists = 100);

-- Exercício 10: Explicar Análise
-- Verificar se o índice está sendo usado (não será com este pequeno conjunto de dados).
EXPLAIN ANALYZE SELECT *, 1 - (embedding <=> '[0.8, 0.1, 0.3]') AS similarity
FROM documentos
ORDER BY similarity DESC
LIMIT 3;

-- Parte 5: Consultas Textuais e Híbridas

-- Exercício 11: Criar índices de busca textual
CREATE INDEX IF NOT EXISTS documentos_conteudo_idx ON documentos USING gin(to_tsvector('portuguese', conteudo));
CREATE INDEX IF NOT EXISTS documentos_titulo_idx ON documentos USING gin(to_tsvector('portuguese', titulo));

-- Exercício 12: Busca BM25 (Busca Textual)
-- Buscar pela palavra 'inteligência' na coluna 'titulo'.
SELECT *, ts_rank(to_tsvector('portuguese', titulo), to_tsquery('portuguese', 'inteligência')) AS rank
FROM documentos
WHERE to_tsvector('portuguese', titulo) @@ to_tsquery('portuguese', 'inteligência')
ORDER BY rank DESC;

-- Exercício 13: Busca Híbrida
-- Combinar busca vetorial e textual.
WITH vector_search AS (
  SELECT id, 1 - (embedding <=> '[0.8, 0.1, 0.3]') AS similarity
  FROM documentos
),
text_search AS (
  SELECT id, ts_rank(to_tsvector('portuguese', titulo), to_tsquery('portuguese', 'inteligência')) AS rank
  FROM documentos
  WHERE to_tsvector('portuguese', titulo) @@ to_tsquery('portuguese', 'inteligência')
)
SELECT
  d.id,
  d.titulo,
  d.conteudo,
  COALESCE(vs.similarity, 0) AS vector_similarity,
  COALESCE(ts.rank, 0) AS text_rank,
  (0.7 * COALESCE(vs.similarity, 0)) + (0.3 * COALESCE(ts.rank, 0)) AS hybrid_score
FROM documentos d
LEFT JOIN vector_search vs ON d.id = vs.id
LEFT JOIN text_search ts ON d.id = ts.id
ORDER BY hybrid_score DESC;

-- Parte 6: Recursos Avançados

-- Exercício 14: Inserção em massa
INSERT INTO documentos (titulo, conteudo, embedding)
SELECT
  'Documento Aleatório ' || i,
  'Conteúdo aleatório para o documento ' || i,
  ARRAY[random(), random(), random()]::vector
FROM generate_series(1, 100) AS i;