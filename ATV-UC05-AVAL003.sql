SELECT * FROM cliente
SELECT * FROM aluguel where data_hora_retirada BETWEEN '2024-12-25' AND '2024-12-31' 
SELECT * FROM aluguel_equipamento WHERE id_aluguel = 11
SELECT * FROM funcionario
SELECT * FROM equipamento
/*1.Criar um aluguel de equipamento para o mês de novembro (qualquer data e hora), 
qualquer equipamento, qualquer funcionário e qualquer cliente, mas cujo pagamento não tenha sido feito (ficou em aberto).*/
INSERT INTO aluguel(id_cliente,id_funcionario,data_hora_retirada)
VALUES 
(
(SELECT id_cliente FROM cliente WHERE cpf='70707070707'),
(SELECT id_funcionario FROM funcionario WHERE cpf='34567890123'),
'2025-11-28 12:30:00')
INSERT INTO aluguel_equipamento(id_aluguel,id_equipamento,valor_unitario,valor_item,qtd)
VALUES ((SELECT LAST_INSERT_ID()),2,3.50,3.50,1)
/*2.Listar nome de todos os funcionários, cpf e os aluguéis feitos por ele (apenas a data e que equipamento alugou). */
SELECT nome_funcionario,cpf,data_hora_retirada,nome_equipamento FROM funcionario 
LEFT JOIN aluguel ON funcionario.id_funcionario = aluguel.id_funcionario
LEFT JOIN aluguel_equipamento ON aluguel.id_aluguel = aluguel_equipamento.id_aluguel
LEFT JOIN equipamento ON equipamento.id_equipamento = aluguel_equipamento.id_equipamento
/*3.Listar nome do cliente, cpf, datas que ele esteve na praia, quem atendeu este
cliente, tudo isto, ordenado por data, da mais nova para a mais antiga, apenas no mês de DEZ24.  */
SELECT nome_cliente,cpf,data_hora_retirada,nome_equipamento FROM cliente
LEFT JOIN aluguel ON cliente.id_cliente = aluguel.id_cliente
LEFT JOIN aluguel_equipamento ON aluguel.id_aluguel = aluguel_equipamento.id_aluguel
LEFT JOIN equipamento ON equipamento.id_equipamento = aluguel_equipamento.id_equipamento
/*4.Lista do nome dos equipamentos que foram mais alugados em ordem decrescente,
do equipamento mais alugado para o menos alugado. Equipamentos não alugados devem sair no relatório. */
SELECT nome_equipamento, SUM(aluguel_equipamento.qtd)AS 'NAequipamentos'
FROM aluguel_equipamento JOIN equipamento ON aluguel_equipamento.id_equipamento = equipamento.id_equipamento
GROUP BY nome_equipamento
/*5.Listar a arrecadação bruta da barraca de praia entre Natal e Ano Novo.*/
/* Atualizações do dia 27 */
UPDATE aluguel
SET data_hora_devolucao = '2024-12-27 14:00:00',
    valor_a_pagar = '2',
    valor_pago = '2',
    pago = '1'
WHERE id_aluguel IN (3, 4, 5);
/* Atualizações do dia 28 */
UPDATE aluguel
SET data_hora_devolucao = '2024-12-28 14:00:00',
    valor_a_pagar = '10',
    valor_pago = '10',
    pago = '1'
WHERE id_aluguel IN (6, 7, 8, 9, 10, 11);
/* Soma da arrecadação bruta */
SELECT SUM(valor_pago) AS rendimento_bruto
FROM aluguel
WHERE data_hora_retirada BETWEEN '2024-12-25' AND '2024-12-31';
/*6.Reajustar preço por hora de todos os equipamentos em 10%.*/
UPDATE equipamento
SET valorHora = valorHora * 1.10;
 
/*7.Listar a quantidade de clientes que pagaram utilizando determinada forma de pagamento, 
em ordem crescente, do método mais usado para o menos usado. 
Também é necessário que pagamentos não realizados sejam apontados. */
SELECT 
    COALESCE(forma_pagamento, 'NÃO PAGO') AS forma_pagamento,
    COUNT(*) AS qtd
FROM aluguel
GROUP BY forma_pagamento
ORDER BY qtd ASC;
/*8.Listar quanto a barraca faturou por dia, em cada um dos dias do mês de dezembro apenas. */
SELECT 
    DATE(data_hora_retirada) AS dia,
    SUM(valor_pago) AS faturamento
FROM aluguel
WHERE data_hora_retirada BETWEEN '2024-12-01' AND '2024-12-31'
  AND pago = 1
GROUP BY dia
ORDER BY dia;
/*9.Excluir o pagamento e todas as referências a ele criadas no item 1.
Se tentar excluir direto da tabela aluguel teremos um problema? Por que isto ocorre? Como resolver (escrever o código usado)?*/
/*Como resolver:
Apagar primeiro na tabela filha (aluguel_equipamento)
Depois apagar na tabela aluguel*/
DELETE FROM aluguel_equipamento 
WHERE id_aluguel =  (SELECT id_aluguel FROM aluguel ORDER BY id_aluguel DESC LIMIT 1);
DELETE FROM aluguel 
WHERE id_aluguel = (SELECT id_aluguel FROM aluguel ORDER BY id_aluguel DESC LIMIT 1);
/*10.Listar todos os equipamentos que tiveram a quantidade de aluguéis inferiores a 5 unidades, durante o mês de DEZ24.*/
SELECT 
    e.nome_equipamento,
    COALESCE(SUM(ae.qtd), 0) AS total_alugado
FROM equipamento e
LEFT JOIN aluguel_equipamento ae 
    ON e.id_equipamento = ae.id_equipamento
LEFT JOIN aluguel a 
    ON a.id_aluguel = ae.id_aluguel
    AND a.data_hora_retirada BETWEEN '2024-12-01' AND '2024-12-31'
GROUP BY e.id_equipamento, e.nome_equipamento
HAVING SUM(ae.qtd) < 5;