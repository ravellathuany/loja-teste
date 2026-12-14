-- Roda na primeira vez que o container do banco é criado (ver entrypoint.sh).
-- $(BANCO) é o nome do banco (variável DB_DATABASE).
IF DB_ID(N'$(BANCO)') IS NULL CREATE DATABASE [$(BANCO)];
GO
USE [$(BANCO)];
GO
SET NOCOUNT ON;

CREATE TABLE categorias (
  id   int IDENTITY(1, 1) PRIMARY KEY,
  nome nvarchar(100) NOT NULL UNIQUE
);

CREATE TABLE produtos (
  id           int IDENTITY(1, 1) PRIMARY KEY,
  nome         nvarchar(200) NOT NULL,
  preco        decimal(10, 2) NOT NULL,
  categoria_id int NULL REFERENCES categorias (id),
  origem       nvarchar(100) NOT NULL DEFAULT N'manual'
);

CREATE TABLE info (
  chave nvarchar(50) PRIMARY KEY,
  valor nvarchar(400) NOT NULL
);

INSERT INTO categorias (nome) VALUES (N'Eletrônicos'), (N'Livros'), (N'Casa');

INSERT INTO info (chave, valor) VALUES
  (N'criado_em', FORMAT(SYSDATETIME(), 'dd/MM/yyyy HH:mm:ss')),
  (N'dados', N'só a estrutura (init), sem produtos');
GO
