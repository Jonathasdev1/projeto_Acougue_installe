-- ============================================
-- BANCO DE DADOS: BOUTIQUE DAS CARNES E CONVENIÊNCIA JOIA
-- ============================================

-- Criar o banco de dados
CREATE DATABASE IF NOT EXISTS boutique_carnes;
USE boutique_carnes;

-- ============================================
-- 1. TABELA DE CATEGORIAS
-- ============================================
CREATE TABLE categorias (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(50) NOT NULL UNIQUE,
    descricao TEXT,
    ativo BOOLEAN DEFAULT TRUE,
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================
-- 2. TABELA DE PRODUTOS
-- ============================================
CREATE TABLE produtos (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    categoria_id INT NOT NULL,
    preco_kg DECIMAL(8,2) NOT NULL,
    preco_unidade DECIMAL(8,2) NULL, -- Para produtos vendidos por unidade
    imagem_url VARCHAR(255),
    descricao TEXT,
    tipo_venda ENUM('kg', 'unidade') DEFAULT 'kg',
    estoque_kg DECIMAL(8,2) DEFAULT 0,
    estoque_unidades INT DEFAULT 0,
    ativo BOOLEAN DEFAULT TRUE,
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_atualizacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (categoria_id) REFERENCES categorias(id),
    INDEX idx_categoria (categoria_id),
    INDEX idx_ativo (ativo),
    INDEX idx_nome (nome)
);

-- ============================================
-- 3. TABELA DE TIPOS DE CORTE
-- ============================================
CREATE TABLE tipos_corte (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(50) NOT NULL UNIQUE,
    descricao VARCHAR(100),
    ativo BOOLEAN DEFAULT TRUE
);

-- ============================================
-- 4. TABELA DE PRODUTOS x TIPOS DE CORTE
-- ============================================
CREATE TABLE produto_cortes (
    id INT PRIMARY KEY AUTO_INCREMENT,
    produto_id INT NOT NULL,
    tipo_corte_id INT NOT NULL,
    
    FOREIGN KEY (produto_id) REFERENCES produtos(id) ON DELETE CASCADE,
    FOREIGN KEY (tipo_corte_id) REFERENCES tipos_corte(id),
    UNIQUE KEY unique_produto_corte (produto_id, tipo_corte_id)
);

-- ============================================
-- 5. TABELA DE CLIENTES
-- ============================================
CREATE TABLE clientes (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    telefone VARCHAR(20),
    endereco TEXT,
    cidade VARCHAR(50),
    cep VARCHAR(10),
    data_nascimento DATE,
    data_cadastro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ativo BOOLEAN DEFAULT TRUE,
    
    INDEX idx_email (email),
    INDEX idx_telefone (telefone)
);

-- ============================================
-- 6. TABELA DE PEDIDOS
-- ============================================
CREATE TABLE pedidos (
    id INT PRIMARY KEY AUTO_INCREMENT,
    cliente_id INT,
    numero_pedido VARCHAR(20) UNIQUE NOT NULL,
    status_pedido ENUM('pendente', 'confirmado', 'preparando', 'pronto', 'entregue', 'cancelado') DEFAULT 'pendente',
    tipo_entrega ENUM('retirada', 'delivery') DEFAULT 'retirada',
    subtotal DECIMAL(10,2) NOT NULL DEFAULT 0,
    desconto DECIMAL(10,2) DEFAULT 0,
    taxa_entrega DECIMAL(8,2) DEFAULT 0,
    total DECIMAL(10,2) NOT NULL DEFAULT 0,
    observacoes TEXT,
    data_pedido TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_entrega_prevista DATETIME,
    data_finalizacao DATETIME,
    
    FOREIGN KEY (cliente_id) REFERENCES clientes(id),
    INDEX idx_status (status_pedido),
    INDEX idx_data_pedido (data_pedido),
    INDEX idx_numero_pedido (numero_pedido)
);

-- ============================================
-- 7. TABELA DE ITENS DO PEDIDO
-- ============================================
CREATE TABLE itens_pedido (
    id INT PRIMARY KEY AUTO_INCREMENT,
    pedido_id INT NOT NULL,
    produto_id INT NOT NULL,
    tipo_corte_id INT,
    quantidade_kg DECIMAL(8,2),
    quantidade_unidades INT,
    preco_unitario DECIMAL(8,2) NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL,
    observacoes VARCHAR(255),
    
    FOREIGN KEY (pedido_id) REFERENCES pedidos(id) ON DELETE CASCADE,
    FOREIGN KEY (produto_id) REFERENCES produtos(id),
    FOREIGN KEY (tipo_corte_id) REFERENCES tipos_corte(id),
    INDEX idx_pedido (pedido_id)
);

-- ============================================
-- 8. TABELA DE ESTOQUE (HISTÓRICO)
-- ============================================
CREATE TABLE movimentacao_estoque (
    id INT PRIMARY KEY AUTO_INCREMENT,
    produto_id INT NOT NULL,
    tipo_movimentacao ENUM('entrada', 'saida', 'ajuste') NOT NULL,
    quantidade_kg DECIMAL(8,2),
    quantidade_unidades INT,
    motivo VARCHAR(100),
    usuario_responsavel VARCHAR(50),
    data_movimentacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (produto_id) REFERENCES produtos(id),
    INDEX idx_produto (produto_id),
    INDEX idx_data (data_movimentacao)
);

-- ============================================
-- INSERIR DADOS INICIAIS
-- ============================================

-- Inserir categorias
INSERT INTO categorias (nome, descricao) VALUES
('Bovino', 'Cortes nobres de carne bovina'),
('Suíno', 'Cortes de carne suína'),
('Frango', 'Cortes e miúdos de frango'),
('Rotisseria', 'Pratos prontos e assados'),
('Conveniência', 'Produtos diversos para churrasco e conveniência');

-- Inserir tipos de corte
INSERT INTO tipos_corte (nome, descricao) VALUES
('Churrasco', 'Corte ideal para churrasco'),
('Bife', 'Corte em bifes'),
('Peça Inteira', 'Peça inteira sem cortes'),
('Pedaços para Cozinhar', 'Cortado em pedaços para cozimento'),
('Em Bifes', 'Cortado em bifes finos');

-- Inserir produtos BOVINOS
INSERT INTO produtos (nome, categoria_id, preco_kg, imagem_url, descricao, tipo_venda) VALUES
('Contra Filé', 1, 64.98, 'imagens_projeto_acougue/Carne_Primeira/Contra-file.jpeg', 'Corte nobre bovino', 'kg'),
('Picanha', 1, 79.98, 'imagens_projeto_acougue/Carne_Primeira/Picanha.jpeg', 'Corte premium bovino', 'kg'),
('Maminha', 1, 57.98, 'imagens_projeto_acougue/Carne_Primeira/maminha.jpeg', 'Corte macio bovino', 'kg'),
('Fraudinha', 1, 49.98, 'imagens_projeto_acougue/Carne_Primeira/Fraudinha.jpeg', 'Corte bovino saboroso', 'kg'),
('Filet Mignon', 1, 99.98, 'imagens_projeto_acougue/Carne_Primeira/Filet-mignon.Jpeg', 'Corte mais nobre bovino', 'kg'),
('Costela PA', 1, 25.98, 'imagens_projeto_acougue/Carne_Primeira/Costela-PA.jpeg', 'Costela com osso', 'kg'),
('Costela Ripa', 1, 22.98, 'imagens_projeto_acougue/Carne_Primeira/Costela-Ripa.jpeg', 'Costela em tiras', 'kg'),
('Coxão Mole', 1, 57.98, 'imagens_projeto_acougue/Carne_Primeira/Coxao-mole.jpeg', 'Corte bovino macio', 'kg'),
('Coxão Duro', 1, 55.98, 'imagens_projeto_acougue/Carne_Primeira/Coxao-Duro.jpeg', 'Corte bovino para assado', 'kg'),
('Patinho', 1, 56.98, 'imagens_projeto_acougue/Carne_Primeira/Patinho.jpeg', 'Corte bovino versátil', 'kg');

-- Inserir produtos SUÍNOS
INSERT INTO produtos (nome, categoria_id, preco_kg, imagem_url, descricao, tipo_venda) VALUES
('Bisteca', 2, 28.90, 'imagens_projeto_acougue/Carnes_Segunda/Bisteca.jpeg', 'Bisteca suína com osso', 'kg'),
('Costelinha', 2, 29.90, 'imagens_projeto_acougue/Carnes_Segunda/Costelinha.jpeg', 'Costela suína', 'kg'),
('Filé Mignon Suíno', 2, 33.90, 'imagens_projeto_acougue/Carnes_Segunda/file_mignon.webp', 'Corte nobre suíno', 'kg'),
('Panceta', 2, 29.90, 'imagens_projeto_acougue/Carnes_Segunda/Panceta.jpeg', 'Barriga de porco', 'kg'),
('Pernil com Osso', 2, 21.90, 'imagens_projeto_acougue/Carnes_Segunda/Pernilc_osso.jpeg', 'Pernil suíno com osso', 'kg'),
('Pernil sem Osso', 2, 25.90, 'imagens_projeto_acougue/Carnes_Segunda/PernilS_osso.jpeg', 'Pernil suíno desossado', 'kg'),
('Lombo', 2, 29.90, 'imagens_projeto_acougue/Carnes_Segunda/Lombo.jpeg', 'Lombo suíno', 'kg'),
('Linguiça Fina', 2, 29.90, 'imagens_projeto_acougue/Carnes_Segunda/Ling_Fina.jpeg', 'Linguiça artesanal fina', 'kg'),
('Linguiça Apimentada', 2, 22.90, 'imagens_projeto_acougue/Carnes_Segunda/Ling_Apim.jpeg', 'Linguiça com pimenta', 'kg');

-- Inserir produtos FRANGO
INSERT INTO produtos (nome, categoria_id, preco_kg, imagem_url, descricao, tipo_venda) VALUES
('Coração de Frango', 3, 29.90, 'imagens_projeto_acougue/Pasta_Frango/Coracao.jpeg', 'Coração de frango limpo', 'kg'),
('Coxa e Sobrecoxa', 3, 16.90, 'imagens_projeto_acougue/Pasta_Frango/Coxa_sobre_coxa.jpeg', 'Coxa com sobrecoxa', 'kg'),
('Coxinha da Asa', 3, 16.90, 'imagens_projeto_acougue/Pasta_Frango/Coxinha.jpeg', 'Coxinha da asa de frango', 'kg'),
('Peito com Osso', 3, 18.90, 'imagens_projeto_acougue/Pasta_Frango/PeitoC_osso.jpeg', 'Peito de frango com osso', 'kg'),
('Peito sem Osso', 3, 26.90, 'imagens_projeto_acougue/Pasta_Frango/PeitoS_osso.jpeg', 'Peito de frango desossado', 'kg'),
('Sobrecoxa', 3, 18.90, 'imagens_projeto_acougue/Pasta_Frango/Sobre_Coxa.jpeg', 'Sobrecoxa de frango', 'kg'),
('Tulipa', 3, 16.90, 'imagens_projeto_acougue/Pasta_Frango/Tulipa.jpeg', 'Tulipa da asa', 'kg'),
('Moela', 3, 16.90, 'imagens_projeto_acougue/Pasta_Frango/moela.jpeg', 'Moela de frango limpa', 'kg'),
('Fígado', 3, 16.90, 'imagens_projeto_acougue/Pasta_Frango/figado.jpeg', 'Fígado de frango', 'kg'),
('Pé de Frango', 3, 8.90, 'imagens_projeto_acougue/Pasta_Frango/pe.jpeg', 'Pé de frango limpo', 'kg');

-- Inserir produtos ROTISSERIA
INSERT INTO produtos (nome, categoria_id, preco_kg, imagem_url, descricao, tipo_venda) VALUES
('Arroz Grega', 4, 29.90, 'imagens_projeto_acougue/Rotisseria/Artroz_Grega.jpeg', 'Arroz à grega pronto', 'kg'),
('Contra Filé Assado', 4, 59.90, 'imagens_projeto_acougue/Rotisseria/Contra_assado.jpeg', 'Contra filé assado temperado', 'kg'),
('Maionese Caseira', 4, 29.90, 'imagens_projeto_acougue/Rotisseria/maionese.jpeg', 'Maionese artesanal', 'kg'),
('Picanha Assada', 4, 99.90, 'imagens_projeto_acougue/Rotisseria/Picanha_assada.jpeg', 'Picanha assada no ponto', 'kg');

-- Inserir produtos CONVENIÊNCIA
INSERT INTO produtos (nome, categoria_id, preco_unidade, imagem_url, descricao, tipo_venda) VALUES
('Carvão', 5, 15.90, 'imagens_projeto_acougue/Conveniencia/carvao.jpeg', 'Saco de carvão para churrasco', 'unidade'),
('Cerveja', 5, 15.90, 'imagens_projeto_acougue/Conveniencia/Cerveja.jpeg', 'Cerveja gelada', 'unidade');

-- Relacionar produtos com tipos de corte (produtos bovinos e suínos)
-- Bovinos com cortes churrasco e bife
INSERT INTO produto_cortes (produto_id, tipo_corte_id)
SELECT p.id, t.id 
FROM produtos p, tipos_corte t 
WHERE p.categoria_id = 1 AND t.id IN (1, 2); -- Churrasco e Bife

-- Suínos com todos os cortes
INSERT INTO produto_cortes (produto_id, tipo_corte_id)
SELECT p.id, t.id 
FROM produtos p, tipos_corte t 
WHERE p.categoria_id = 2 AND t.id IN (1, 2, 3, 4, 5); -- Todos os tipos

-- Frango com todos os cortes
INSERT INTO produto_cortes (produto_id, tipo_corte_id)
SELECT p.id, t.id 
FROM produtos p, tipos_corte t 
WHERE p.categoria_id = 3 AND t.id IN (3, 4, 5); -- Peça inteira, pedaços, bifes

-- ============================================
-- VIEWS ÚTEIS
-- ============================================

-- View para listar produtos com categoria
CREATE VIEW v_produtos_completos AS
SELECT 
    p.id,
    p.nome,
    c.nome as categoria,
    p.preco_kg,
    p.preco_unidade,
    p.tipo_venda,
    p.imagem_url,
    p.descricao,
    p.ativo,
    p.estoque_kg,
    p.estoque_unidades
FROM produtos p
INNER JOIN categorias c ON p.categoria_id = c.id;

-- View para pedidos com informações do cliente
CREATE VIEW v_pedidos_completos AS
SELECT 
    p.id,
    p.numero_pedido,
    c.nome as cliente_nome,
    c.telefone,
    p.status_pedido,
    p.tipo_entrega,
    p.total,
    p.data_pedido,
    p.data_entrega_prevista
FROM pedidos p
LEFT JOIN clientes c ON p.cliente_id = c.id;

-- View para relatório de vendas por produto
CREATE VIEW v_vendas_produtos AS
SELECT 
    p.nome as produto,
    c.nome as categoria,
    COUNT(ip.id) as qtd_vendas,
    SUM(ip.quantidade_kg) as total_kg_vendido,
    SUM(ip.quantidade_unidades) as total_unidades_vendidas,
    SUM(ip.subtotal) as receita_total
FROM produtos p
INNER JOIN categorias c ON p.categoria_id = c.id
LEFT JOIN itens_pedido ip ON p.id = ip.produto_id
LEFT JOIN pedidos ped ON ip.pedido_id = ped.id AND ped.status_pedido = 'entregue'
GROUP BY p.id, p.nome, c.nome;

-- ============================================
-- PROCEDURES ÚTEIS
-- ============================================

-- Procedure para gerar número do pedido
DELIMITER //
CREATE PROCEDURE GerarNumeroPedido(OUT numero_pedido VARCHAR(20))
BEGIN
    DECLARE ultimo_id INT;
    SELECT COALESCE(MAX(id), 0) + 1 INTO ultimo_id FROM pedidos;
    SET numero_pedido = CONCAT('PED', LPAD(ultimo_id, 6, '0'));
END //
DELIMITER ;

-- Procedure para atualizar estoque após venda
DELIMITER //
CREATE PROCEDURE AtualizarEstoque(
    IN p_produto_id INT,
    IN p_quantidade_kg DECIMAL(8,2),
    IN p_quantidade_unidades INT,
    IN p_motivo VARCHAR(100)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    -- Atualizar estoque do produto
    UPDATE produtos 
    SET 
        estoque_kg = estoque_kg - COALESCE(p_quantidade_kg, 0),
        estoque_unidades = estoque_unidades - COALESCE(p_quantidade_unidades, 0)
    WHERE id = p_produto_id;
    
    -- Registrar movimentação
    INSERT INTO movimentacao_estoque 
    (produto_id, tipo_movimentacao, quantidade_kg, quantidade_unidades, motivo)
    VALUES 
    (p_produto_id, 'saida', p_quantidade_kg, p_quantidade_unidades, p_motivo);
    
    COMMIT;
END //
DELIMITER ;

-- ============================================
-- CONSULTAS ÚTEIS PARA O SISTEMA
-- ============================================

-- 1. Listar produtos por categoria
-- SELECT * FROM v_produtos_completos WHERE categoria = 'Bovino' AND ativo = TRUE;

-- 2. Buscar produtos com tipos de corte disponíveis
/*
SELECT 
    p.nome,
    p.preco_kg,
    GROUP_CONCAT(tc.nome SEPARATOR ', ') as tipos_corte
FROM produtos p
INNER JOIN produto_cortes pc ON p.id = pc.produto_id
INNER JOIN tipos_corte tc ON pc.tipo_corte_id = tc.id
WHERE p.ativo = TRUE
GROUP BY p.id, p.nome, p.preco_kg;
*/

-- 3. Relatório de vendas do dia
/*
SELECT 
    p.numero_pedido,
    c.nome as cliente,
    p.total,
    p.status_pedido
FROM pedidos p
LEFT JOIN clientes c ON p.cliente_id = c.id
WHERE DATE(p.data_pedido) = CURDATE()
ORDER BY p.data_pedido DESC;
*/

-- 4. Produtos com estoque baixo
/*
SELECT 
    nome,
    estoque_kg,
    estoque_unidades,
    tipo_venda
FROM produtos 
WHERE (tipo_venda = 'kg' AND estoque_kg < 5) 
   OR (tipo_venda = 'unidade' AND estoque_unidades < 10)
   AND ativo = TRUE;
*/

-- ============================================
-- ÍNDICES PARA PERFORMANCE
-- ============================================

-- Já criados nas tabelas, mas caso precise adicionar mais:
-- CREATE INDEX idx_produto_ativo_categoria ON produtos(categoria_id, ativo);
-- CREATE INDEX idx_pedido_data_status ON pedidos(data_pedido, status_pedido);
-- CREATE INDEX idx_cliente_ativo ON clientes(ativo);

-- ============================================
-- DADOS DE TESTE
-- ============================================

-- Cliente de teste
INSERT INTO clientes (nome, email, telefone, endereco, cidade, cep) VALUES
('João Silva', 'joao@email.com', '(12) 99999-9999', 'Rua das Flores, 123', 'Taubaté', '12345-678'),
('Maria Santos', 'maria@email.com', '(12) 88888-8888', 'Av. Principal, 456', 'Taubaté', '12345-679');

-- Pedido de teste
CALL GerarNumeroPedido(@numero);
INSERT INTO pedidos (numero_pedido, cliente_id, status_pedido, subtotal, total) VALUES
(@numero, 1, 'confirmado', 150.00, 150.00);

-- Itens do pedido de teste
INSERT INTO itens_pedido (pedido_id, produto_id, tipo_corte_id, quantidade_kg, preco_unitario, subtotal) VALUES
(1, 1, 1, 1.5, 64.98, 97.47), -- Contra filé 1.5kg
(1, 3, 2, 1.0, 57.98, 57.98);  -- Maminha 1.0kg

COMMIT;