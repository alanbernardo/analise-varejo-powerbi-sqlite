BEGIN TRANSACTION;
CREATE TABLE IF NOT EXISTS "dim_cliente" (
	"id_cliente"	INTEGER,
	"nome_cliente"	TEXT,
	"sexo"	TEXT,
	"faixa_etaria"	TEXT,
	"cidade"	TEXT,
	"estado"	TEXT,
	PRIMARY KEY("id_cliente")
);
CREATE TABLE IF NOT EXISTS "dim_data" (
	"data"	DATE,
	"ano"	INTEGER,
	"mes"	INTEGER,
	"nome_mes"	TEXT,
	"trimestre"	TEXT,
	"dia_semana"	TEXT,
	PRIMARY KEY("data")
);
CREATE TABLE IF NOT EXISTS "dim_loja" (
	"id_loja"	INTEGER,
	"nome_loja"	TEXT,
	"cidade"	TEXT,
	"estado"	TEXT,
	"tipo_loja"	TEXT,
	PRIMARY KEY("id_loja")
);
CREATE TABLE IF NOT EXISTS "dim_produto" (
	"id_produto"	INTEGER,
	"nome_produto"	TEXT,
	"categoria"	TEXT,
	"subcategoria"	TEXT,
	"marca"	TEXT,
	PRIMARY KEY("id_produto")
);
CREATE TABLE IF NOT EXISTS "dim_vendedor" (
	"id_vendedor"	INTEGER,
	"nome_vendedor"	TEXT,
	"equipe"	TEXT,
	"estado"	TEXT,
	PRIMARY KEY("id_vendedor")
);
CREATE TABLE IF NOT EXISTS "fato_vendas" (
	"id_venda"	INTEGER,
	"data"	DATE,
	"id_produto"	INTEGER,
	"id_cliente"	INTEGER,
	"id_loja"	INTEGER,
	"id_vendedor"	INTEGER,
	"quantidade"	INTEGER,
	"valor_unitario"	REAL,
	"valor_total"	REAL,
	"desconto"	REAL,
	"custo"	REAL,
	"margem"	REAL,
	PRIMARY KEY("id_venda"),
	FOREIGN KEY("data") REFERENCES "dim_data"("data"),
	FOREIGN KEY("id_cliente") REFERENCES "dim_cliente"("id_cliente"),
	FOREIGN KEY("id_loja") REFERENCES "dim_loja"("id_loja"),
	FOREIGN KEY("id_produto") REFERENCES "dim_produto"("id_produto"),
	FOREIGN KEY("id_vendedor") REFERENCES "dim_vendedor"("id_vendedor")
);
INSERT INTO "dim_cliente" VALUES (1,'Ana Souza','F','25-34','São Paulo','SP');
INSERT INTO "dim_cliente" VALUES (2,'Carlos Lima','M','35-44','Campinas','SP');
INSERT INTO "dim_cliente" VALUES (3,'Mariana Alves','F','18-24','Rio de Janeiro','RJ');
INSERT INTO "dim_cliente" VALUES (4,'João Pereira','M','45-54','Belo Horizonte','MG');
INSERT INTO "dim_cliente" VALUES (5,'Fernanda Rocha','F','35-44','Curitiba','PR');
INSERT INTO "dim_data" VALUES ('2024-01-10',2024,1,'Janeiro','Q1','Quarta');
INSERT INTO "dim_data" VALUES ('2024-01-15',2024,1,'Janeiro','Q1','Segunda');
INSERT INTO "dim_data" VALUES ('2024-02-05',2024,2,'Fevereiro','Q1','Segunda');
INSERT INTO "dim_data" VALUES ('2024-02-20',2024,2,'Fevereiro','Q1','Terça');
INSERT INTO "dim_data" VALUES ('2024-03-10',2024,3,'Março','Q1','Domingo');
INSERT INTO "dim_loja" VALUES (1,'Loja Paulista','São Paulo','SP','Física');
INSERT INTO "dim_loja" VALUES (2,'Loja Centro RJ','Rio de Janeiro','RJ','Física');
INSERT INTO "dim_loja" VALUES (3,'E-commerce','Online','BR','Online');
INSERT INTO "dim_produto" VALUES (1,'Geladeira Frost Free','Eletrodomésticos','Refrigeração','Brastemp');
INSERT INTO "dim_produto" VALUES (2,'Fogão 5 Bocas','Eletrodomésticos','Cozinha','Consul');
INSERT INTO "dim_produto" VALUES (3,'Smart TV 55"','Eletrônicos','TV','Samsung');
INSERT INTO "dim_produto" VALUES (4,'Notebook i5','Eletrônicos','Informática','Dell');
INSERT INTO "dim_produto" VALUES (5,'Smartphone X','Celulares','Smartphone','Motorola');
INSERT INTO "dim_produto" VALUES (6,'Liquidificador Turbo','Eletroportáteis','Cozinha','Philips');
INSERT INTO "dim_vendedor" VALUES (1,'André Pereira','Equipe A','SP');
INSERT INTO "dim_vendedor" VALUES (2,'Juliana Costa','Equipe A','RJ');
INSERT INTO "dim_vendedor" VALUES (3,'Marcos Silva','Equipe B','MG');
INSERT INTO "fato_vendas" VALUES (1,'2024-01-10',1,1,1,1,1,3200.0,3200.0,0.0,2500.0,700.0);
INSERT INTO "fato_vendas" VALUES (2,'2024-01-15',3,2,3,1,2,2800.0,5600.0,200.0,4000.0,1600.0);
INSERT INTO "fato_vendas" VALUES (3,'2024-02-05',5,3,2,2,1,2200.0,2200.0,0.0,1700.0,500.0);
INSERT INTO "fato_vendas" VALUES (4,'2024-02-20',4,4,3,3,1,4500.0,4500.0,300.0,3600.0,900.0);
INSERT INTO "fato_vendas" VALUES (5,'2024-03-10',6,5,1,1,3,300.0,900.0,0.0,600.0,300.0);
CREATE VIEW vw_kpi_categoria AS
SELECT
  categoria,
  ROUND(SUM(valor_liquido), 2) AS faturamento_liquido,
  SUM(quantidade) AS itens_vendidos,
  ROUND(SUM(margem), 2) AS margem_total,
  ROUND((SUM(margem) * 1.0 / SUM(valor_liquido)) * 100, 2) AS margem_pct
FROM vw_vendas_base
GROUP BY categoria
ORDER BY faturamento_liquido DESC;
CREATE VIEW vw_kpi_faturamento_mensal AS
SELECT
  ano,
  mes,
  nome_mes,
  ROUND(SUM(valor_liquido), 2) AS faturamento_liquido,
  ROUND(SUM(margem), 2) AS margem_total,
  ROUND((SUM(margem) * 1.0 / SUM(valor_liquido)) * 100, 2) AS margem_pct
FROM vw_vendas_base
GROUP BY ano, mes, nome_mes
ORDER BY ano, mes;
CREATE VIEW vw_kpi_loja AS
SELECT
  nome_loja,
  tipo_loja,
  estado_loja,
  ROUND(SUM(valor_liquido), 2) AS faturamento_liquido,
  SUM(quantidade) AS itens_vendidos,
  ROUND(SUM(margem), 2) AS margem_total
FROM vw_vendas_base
GROUP BY nome_loja, tipo_loja, estado_loja
ORDER BY faturamento_liquido DESC;
CREATE VIEW vw_kpi_produto AS
SELECT
  nome_produto,
  categoria,
  marca,
  ROUND(SUM(valor_liquido), 2) AS faturamento_liquido,
  SUM(quantidade) AS itens_vendidos,
  ROUND(SUM(margem), 2) AS margem_total
FROM vw_vendas_base
GROUP BY nome_produto, categoria, marca
ORDER BY faturamento_liquido DESC;
CREATE VIEW vw_kpi_resumo AS
SELECT
  ROUND(SUM(valor_liquido), 2) AS faturamento_liquido,
  SUM(quantidade) AS itens_vendidos,
  COUNT(DISTINCT id_venda) AS num_vendas,
  ROUND(AVG(valor_liquido), 2) AS ticket_medio_por_venda,
  ROUND(SUM(margem), 2) AS margem_total,
  ROUND((SUM(margem) * 1.0 / SUM(valor_liquido)) * 100, 2) AS margem_pct
FROM vw_vendas_base;
CREATE VIEW vw_kpi_vendedor AS
SELECT
  nome_vendedor,
  equipe,
  ROUND(SUM(valor_liquido), 2) AS faturamento_liquido,
  SUM(quantidade) AS itens_vendidos,
  COUNT(DISTINCT id_venda) AS num_vendas,
  ROUND(AVG(valor_liquido), 2) AS ticket_medio,
  ROUND(SUM(margem), 2) AS margem_total
FROM vw_vendas_base
GROUP BY nome_vendedor, equipe
ORDER BY faturamento_liquido DESC;
CREATE VIEW vw_vendas_base AS
SELECT
  v.id_venda,
  v.data,
  d.ano,
  d.mes,
  d.nome_mes,
  d.trimestre,
  d.dia_semana,

  p.id_produto,
  p.nome_produto,
  p.categoria,
  p.subcategoria,
  p.marca,

  c.id_cliente,
  c.nome_cliente,
  c.sexo,
  c.faixa_etaria,
  c.cidade AS cidade_cliente,
  c.estado AS estado_cliente,

  l.id_loja,
  l.nome_loja,
  l.cidade AS cidade_loja,
  l.estado AS estado_loja,
  l.tipo_loja,

  ven.id_vendedor,
  ven.nome_vendedor,
  ven.equipe,

  v.quantidade,
  v.valor_unitario,
  v.valor_total,
  v.desconto,
  (v.valor_total - v.desconto) AS valor_liquido,
  v.custo,
  v.margem
FROM fato_vendas v
JOIN dim_data d       ON d.data = v.data
JOIN dim_produto p    ON p.id_produto = v.id_produto
JOIN dim_cliente c    ON c.id_cliente = v.id_cliente
JOIN dim_loja l       ON l.id_loja = v.id_loja
JOIN dim_vendedor ven ON ven.id_vendedor = v.id_vendedor;
COMMIT;
