-- make populate-test: produtos fictícios para usar com os mocks. Pode rodar mais de uma vez.
SET NOCOUNT ON;
DELETE FROM produtos WHERE origem = N'populate-test';

INSERT INTO produtos (nome, preco, categoria_id, origem)
SELECT p.nome, p.preco, c.id, N'populate-test'
  FROM (VALUES
    (N'[MOCK] Produto aprovado', 10.00, N'Eletrônicos'),
    (N'[MOCK] Produto recusado', 20.00, N'Livros'),
    (N'[MOCK] Produto sem estoque', 30.00, N'Casa')
  ) AS p (nome, preco, categoria)
  JOIN categorias c ON c.nome = p.categoria;

UPDATE info SET valor = N'make populate-test (dados fictícios dos mocks)' WHERE chave = N'dados';
GO
