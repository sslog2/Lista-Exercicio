// Exercícios Neo4j & Cypher - Script de Entrega

// ---
// Exercício 1: Criando Nós Simples
// ---
// Apaga dados antigos para garantir um ambiente limpo (opcional)
MATCH (n) DETACH DELETE n;

// Cria três nós do tipo Pessoa
CREATE (a:Pessoa {nome:'Alice', idade:25}),
       (b:Pessoa {nome:'Bruno', idade:30}),
       (c:Pessoa {nome:'Carla', idade:28});

// ---
// Exercício 2: Criando Relacionamentos
// ---
// Cria uma relação de amizade de Alice para Bruno
MATCH (a:Pessoa {nome:'Alice'}), (b:Pessoa {nome:'Bruno'})
CREATE (a)-[:AMIGO_DE]->(b);

// ---
// Exercício 3: Consultando Nós e Relações
// ---
// Lista todas as conexões de amizade
MATCH (p1:Pessoa)-[:AMIGO_DE]->(p2:Pessoa)
RETURN p1.nome, 'é amigo de', p2.nome;

// ---
// Exercício 4: Filtrando Dados
// ---
// Lista pessoas com idade maior que 26
MATCH (p:Pessoa)
WHERE p.idade > 26
RETURN p.nome, p.idade;

// ---
// Exercício 5: Atualizando Propriedades
// ---
// Atualiza a idade de Bruno para 31
MATCH (p:Pessoa {nome:'Bruno'})
SET p.idade = 31;

// ---
// Exercício 7: Criando um Grafo de Filmes
// ---
// Cria um filme, um ator e a relação de atuação
CREATE (m:Filme {titulo:'Matrix', ano:1999}),
       (a:Ator {nome:'Keanu Reeves'}),
       (a)-[:ATUOU_EM]->(m);

// ---
// Exercício 8: Consultas com Caminhos
// ---
// Encontra os filmes em que Keanu Reeves atuou
MATCH (a:Ator {nome:'Keanu Reeves'})-[:ATUOU_EM]->(m:Filme)
RETURN a.nome, m.titulo, m.ano;

// ---
// Exercício 9: Funções de Agregação
// ---
// Conta quantos filmes cada ator tem no banco
MATCH (a:Ator)-[:ATUOU_EM]->(m:Filme)
RETURN a.nome, COUNT(m) AS total_filmes;

// ---
// Exercício 12: Consultas com Coleta
// ---
// Agrupa atores por filme
MATCH (a:Ator)-[:ATUOU_EM]->(m:Filme)
RETURN m.ano, COLLECT(a.nome) AS elenco, COUNT(a) AS total_atores;


// ---
// Desafio Final: Sistema de Recomendação
// ---

// Parte 1: Populando os dados necessários para o desafio
// Adiciona mais filmes
CREATE (:Filme {titulo: 'Pulp Fiction', ano: 1994}),
       (:Filme {titulo: 'Forrest Gump', ano: 1994}),
       (:Filme {titulo: 'The Godfather', ano: 1972});

// Adiciona os relacionamentos de ASSISTIU com notas
MATCH (alice:Pessoa {nome: 'Alice'}),
      (bruno:Pessoa {nome: 'Bruno'}),
      (carla:Pessoa {nome: 'Carla'}),
      (matrix:Filme {titulo: 'Matrix'}),
      (pulp:Filme {titulo: 'Pulp Fiction'}),
      (gump:Filme {titulo: 'Forrest Gump'}),
      (godfather:Filme {titulo: 'The Godfather'})
CREATE (alice)-[:ASSISTIU {nota: 9}]->(matrix),
       (alice)-[:ASSISTIU {nota: 8}]->(pulp),
       (bruno)-[:ASSISTIU {nota: 9.5}]->(matrix),
       (bruno)-[:ASSISTIU {nota: 10}]->(godfather),
       (carla)-[:ASSISTIU {nota: 7}]->(gump),
       (carla)-[:ASSISTIU {nota: 6}]->(matrix);