-- make populate: produtos de exemplo para as integrações reais. Pode rodar mais de uma vez.
SET NOCOUNT ON;
DELETE FROM produtos WHERE origem = N'populate';

INSERT INTO produtos (nome, preco, categoria_id, origem)
SELECT p.nome, p.preco, c.id, N'populate'
  FROM (VALUES
    (N'Notebook 14"', 4299.90, N'Eletrônicos'),
    (N'Fone sem fio', 349.00, N'Eletrônicos'),
    (N'Dom Casmurro', 39.90, N'Livros'),
    (N'Luminária de mesa', 129.50, N'Casa')
  ) AS p (nome, preco, categoria)
  JOIN categorias c ON c.nome = p.categoria;

UPDATE info SET valor = N'make populate (dados de exemplo)' WHERE chave = N'dados';
GO
