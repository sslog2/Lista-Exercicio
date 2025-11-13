-- Lista de Exercícios de Cassandra - Script CQL

-- Questão 1: Criação do Keyspace
CREATE KEYSPACE IF NOT EXISTS ecommerce
  WITH replication = {'class': 'SimpleStrategy', 'replication_factor': 1};

-- Questão 2: Selecionar o Keyspace
USE ecommerce;

-- Questão 3: Criação de Tabela de Clientes
CREATE TABLE IF NOT EXISTS clientes (
  id_cliente UUID PRIMARY KEY,
  nome TEXT,
  email TEXT,
  pais TEXT
);

-- Questão 4: Inserção de Registros
INSERT INTO clientes (id_cliente, nome, email, pais) VALUES (uuid(), 'Maria Lima', 'maria.lima@gmail.com', 'Brasil');
INSERT INTO clientes (id_cliente, nome, email, pais) VALUES (uuid(), 'John Smith', 'john.smith@yahoo.com', 'EUA');
INSERT INTO clientes (id_cliente, nome, email, pais) VALUES (uuid(), 'Ana Torres', 'ana.torres@outlook.com', 'Portugal');

-- Questão 5: Consulta Simples
SELECT * FROM clientes;

-- Questão 6: Filtragem com ALLOW FILTERING
-- Lista apenas os clientes do Brasil.
SELECT nome, email FROM clientes WHERE pais = 'Brasil' ALLOW FILTERING;

-- Questão 7: Atualização de Dados
-- Atualiza o e-mail da cliente “Maria Lima”.
-- Nota: O UUID para 'Maria Lima' deve ser obtido com uma consulta primeiro.
-- Exemplo: SELECT id_cliente FROM clientes WHERE nome = 'Maria Lima';
-- O comando abaixo assume que você substituiu 'UUID_DA_MARIA' pelo ID real.
-- UPDATE clientes SET email = 'maria.lima@empresa.com.br' WHERE id_cliente = <UUID>; SELECT id_cliente, nome, email FROM clientes WHERE nome = 'Maria Lima' ALLOW FILTERING;

-- Questão 8: Criação de Índice Secundário
-- Cria um índice no campo 'pais' para otimizar consultas por país.
CREATE INDEX IF NOT EXISTS idx_pais ON clientes (pais);

-- Questão 9: Criação de Outra Tabela e Junção Lógica
-- Cria uma tabela 'pedidos' e demonstra o conceito de junção no lado da aplicação.
CREATE TABLE IF NOT EXISTS pedidos (
  id_pedido UUID PRIMARY KEY,
  id_cliente UUID,
  data_pedido DATE,
  valor_total DECIMAL
);

-- Inserção de Exemplo (com um id_cliente fictício):
-- INSERT INTO pedidos (id_pedido, id_cliente, data_pedido, valor_total) VALUES (uuid(), <UUID_DA_MARIA>, '2024-09-01', 299.90);

-- A consulta JOIN correspondente seria feita na aplicação, buscando primeiro
-- os clientes e depois os pedidos de cada cliente (ou vice-versa).

-- Questão 10: Exclusão e Limpeza de Dados
-- Exclui todos os registros da tabela 'clientes'.
TRUNCATE TABLE clientes;

-- Desafio Extra: Replicação em Múltiplos Datacenters
-- Cria um keyspace que replica dados em diferentes datacenters.
CREATE KEYSPACE IF NOT EXISTS global_store
  WITH replication = {
    'class': 'NetworkTopologyStrategy',
    'us_east': 2,
    'eu_west': 2
  };