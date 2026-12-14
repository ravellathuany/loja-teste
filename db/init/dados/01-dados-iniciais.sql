-- Dados já preenchidos na criação do banco (só com CARREGAR_DADOS_INICIAIS=1; ver entrypoint.sh).
USE [$(BANCO)];
GO
SET NOCOUNT ON;

INSERT INTO produtos (nome, preco, categoria_id, origem)
SELECT p.nome, p.preco, c.id, N'dados iniciais (container)'
  FROM (VALUES
    (N'Cafeteira elétrica', 259.90, N'Casa'),
    (N'Mouse sem fio', 89.90, N'Eletrônicos'),
    (N'Teclado mecânico', 399.00, N'Eletrônicos'),
    (N'Memórias Póstumas de Brás Cubas', 29.90, N'Livros'),
    (N'Jogo de panelas', 499.00, N'Casa')
  ) AS p (nome, preco, categoria)
  JOIN categorias c ON c.nome = p.categoria;

UPDATE info SET valor = N'dados iniciais do container (CARREGAR_DADOS_INICIAIS=1)' WHERE chave = N'dados';
GO
