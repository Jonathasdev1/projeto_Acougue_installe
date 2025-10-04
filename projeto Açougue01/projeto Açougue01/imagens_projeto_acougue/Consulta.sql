CREATE TABLE entregas (
  id INT AUTO_INCREMENT PRIMARY KEY,
  pedido_id INT NOT NULL,
  cliente_id INT NOT NULL,
  endereco_entrega VARCHAR(255) NOT NULL,
  cidade VARCHAR(100),
  cep VARCHAR(20),
  data_entrega_prevista DATETIME,
  data_entrega_real DATETIME,
  taxa_entrega DECIMAL(8,2) DEFAULT 0.00,
  status ENUM('pendente','em_rota','entregue','cancelado') DEFAULT 'pendente',
  observacoes TEXT,
  criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  atualizado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (pedido_id) REFERENCES pedidos(id) ON DELETE CASCADE,
  FOREIGN KEY (cliente_id) REFERENCES clientes(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;