#!/bin/bash

# Script de exercícios para Riak KV
#
# Instruções:
# 1. Certifique-se de que o Riak KV está rodando e acessível em localhost:8098.
# 2. Execute este script a partir do terminal com: bash entrega_exercicios.sh

# Define a URL base da API do Riak
BASE_URL="http://localhost:8098/buckets"

echo "--- Questão 1: Inserindo objetos ---"
# Inserir 6 objetos em 3 buckets diferentes

# Professores
curl -v -X PUT -H "Content-Type: text/plain" -d "35" $BASE_URL/professores/keys/Thyago
curl -v -X PUT -H "Content-Type: text/plain" -d "28" $BASE_URL/professores/keys/Afonso

# Alunos
curl -v -X PUT -H "Content-Type: text/plain" -d "32" $BASE_URL/alunos/keys/Fernanda
curl -v -X PUT -H "Content-Type: text/plain" -d "12" $BASE_URL/alunos/keys/Theo

# Funcionários
curl -v -X PUT -H "Content-Type: text/plain" -d "20" $BASE_URL/funcionarios/keys/Sophia
curl -v -X PUT -H "Content-Type: text/plain" -d "15" $BASE_URL/funcionarios/keys/Leonardo

echo "\n--- Questão 2: Listando chaves de cada bucket ---"
echo "Professores:"
curl $BASE_URL/professores/keys?keys=true
echo "\nAlunos:"
curl $BASE_URL/alunos/keys?keys=true
echo "\nFuncionários:"
curl $BASE_URL/funcionarios/keys?keys=true

echo "\n\n--- Questão 3: Alterando a idade de Theo para 25 ---"
curl -v -X PUT -H "Content-Type: text/plain" -d "25" $BASE_URL/alunos/keys/Theo
echo "Idade de Theo alterada."

echo "\n--- Questão 4: Movendo Leonardo de funcionário para professor ---"
# Primeiro, pegamos a idade atual de Leonardo (vamos assumir que é 15)
# Em um cenário real, faríamos um GET primeiro.
# IDADE_LEONARDO=$(curl $BASE_URL/funcionarios/keys/Leonardo)
IDADE_LEONARDO="15"

# Adiciona Leonardo ao bucket de professores
curl -v -X PUT -H "Content-Type: text/plain" -d "$IDADE_LEONARDO" $BASE_URL/professores/keys/Leonardo
echo "Leonardo adicionado como professor."

# Remove Leonardo do bucket de funcionários
curl -v -X DELETE $BASE_URL/funcionarios/keys/Leonardo
echo "Leonardo removido como funcionário."

echo "\n--- Questão 5: Excluindo Afonso ---"
curl -v -X DELETE $BASE_URL/professores/keys/Afonso
echo "Afonso excluído."

echo "\n--- Questão 6: Obtendo a nova idade de Theo ---"
echo "Nova idade de Theo:"
curl $BASE_URL/alunos/keys/Theo
echo ""

echo "\n\n--- Questão 7: Listando chaves (estado final) ---"
echo "Professores:"
curl $BASE_URL/professores/keys?keys=true
echo "\nAlunos:"
curl $BASE_URL/alunos/keys?keys=true
echo "\nFuncionários:"
curl $BASE_URL/funcionarios/keys?keys=true
echo "\n"