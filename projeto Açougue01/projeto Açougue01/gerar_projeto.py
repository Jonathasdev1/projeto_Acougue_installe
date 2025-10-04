import os
import zipfile

# Estrutura do projeto
arquivos = {
    "index.html": """<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8">
  <title>Boutique das Carnes</title>
  <link rel="stylesheet" href="style.css">
</head>
<body>
  <header class="cabecalho">
    <h1>Boutique das Carnes</h1>
    <div class="carrinho">
      <button id="btn-finalizar">Finalizar Pedido</button>
    </div>
  </header>

  <!-- Formulário de cliente -->
  <div id="form-cliente" style="display:none;">
    <input id="cliente-nome" placeholder="Nome"><br>
    <input id="cliente-telefone" placeholder="Telefone"><br>
    <input id="cliente-endereco" placeholder="Endereço"><br>
    <input id="cliente-cidade" placeholder="Cidade"><br>
    <input id="cliente-cep" placeholder="CEP"><br>
    <button id="btn-confirmar">Confirmar</button>
    <button id="btn-cancelar">Cancelar</button>
  </div>

  <ul id="listaCarrinho"></ul>

  <script src="java.Script.js"></script>
</body>
</html>""",

    "style.css": """body { font-family: Arial; margin:20px; }
.cabecalho { background:#b30000; color:#fff; padding:15px; }
""",

    "java.Script.js": """let carrinho = [];
const listaCarrinho = document.getElementById("listaCarrinho");

// Botão de finalizar
document.getElementById("btn-finalizar").addEventListener("click", () => {
  document.getElementById("form-cliente").style.display = "block";
});

// Cancelar
document.getElementById("btn-cancelar").addEventListener("click", () => {
  document.getElementById("form-cliente").style.display = "none";
});

// Confirmar
document.getElementById("btn-confirmar").addEventListener("click", () => {
  const nome = document.getElementById("cliente-nome").value;
  const telefone = document.getElementById("cliente-telefone").value;
  const endereco = document.getElementById("cliente-endereco").value;
  const cidade = document.getElementById("cliente-cidade").value;
  const cep = document.getElementById("cliente-cep").value;

  if (!nome || !telefone || !endereco) {
    alert("Preencha os campos obrigatórios!");
    return;
  }

  const pedido = {
    cliente: { nome, telefone, endereco, cidade, cep },
    itens: carrinho,
    subtotal: carrinho.reduce((t, i) => t + Number(i.subtotal||0), 0),
    total: carrinho.reduce((t, i) => t + Number(i.subtotal||0), 0)
  };

  fetch("salvar_pedido.php", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(pedido)
  })
    .then(r => r.json())
    .then(d => {
      if(d.success){
        alert("Pedido salvo! Nº " + d.numero_pedido);
        carrinho = [];
        listaCarrinho.innerHTML = "";
        document.getElementById("form-cliente").style.display = "none";
      } else {
        alert("Erro: " + d.message);
      }
    })
    .catch(e => alert("Falha: " + e));
});
""",

    "db.php": """<?php
$host = "localhost";
$dbname = "boutique_carnes";
$user = "root";
$pass = "";

try {
    $pdo = new PDO("mysql:host=$host;dbname=$dbname;charset=utf8mb4", $user, $pass);
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
} catch (PDOException $e) {
    die("Erro de conexão: " . $e->getMessage());
}
?>""",

    "salvar_pedido.php": """<?php
header("Content-Type: application/json; charset=utf-8");
require_once "db.php";

$dados = json_decode(file_get_contents("php://input"), true);
if (!$dados) {
    echo json_encode(["success" => false, "message" => "Nenhum dado recebido"]);
    exit;
}

try {
    $pdo->beginTransaction();

    $stmt = $pdo->prepare("INSERT INTO clientes (nome, telefone, endereco, cidade, cep, data_cadastro, ativo) VALUES (?, ?, ?, ?, ?, NOW(), 1)");
    $stmt->execute([
        $dados['cliente']['nome'],
        $dados['cliente']['telefone'],
        $dados['cliente']['endereco'],
        $dados['cliente']['cidade'] ?? null,
        $dados['cliente']['cep'] ?? null
    ]);
    $cliente_id = $pdo->lastInsertId();

    $numero_pedido = "PED" . date("YmdHis");
    $stmt = $pdo->prepare("INSERT INTO pedidos (cliente_id, numero_pedido, status_pedido, tipo_entrega, subtotal, total, data_pedido) VALUES (?, ?, 'pendente', 'delivery', ?, ?, NOW())");
    $stmt->execute([$cliente_id, $numero_pedido, $dados['subtotal'], $dados['total']]);
    $pedido_id = $pdo->lastInsertId();

    $stmtItem = $pdo->prepare("INSERT INTO itens_pedido (pedido_id, produto_id, quantidade_kg, preco_unitario, subtotal) VALUES (?, NULL, ?, ?, ?)");
    foreach ($dados['itens'] as $it) {
        $stmtItem->execute([$pedido_id, $it['peso'] ?? null, $it['precoUnit'] ?? 0, $it['subtotal'] ?? 0]);
    }

    $stmt = $pdo->prepare("INSERT INTO entregas (pedido_id, cliente_id, endereco_entrega, cidade, cep, data_entrega_prevista, status, criado_em) VALUES (?, ?, ?, ?, ?, DATE_ADD(NOW(), INTERVAL 1 DAY), 'pendente', NOW())");
    $stmt->execute([$pedido_id, $cliente_id, $dados['cliente']['endereco'], $dados['cliente']['cidade'] ?? null, $dados['cliente']['cep'] ?? null]);

    $pdo->commit();

    echo json_encode(["success"=>true, "numero_pedido"=>$numero_pedido]);
} catch (Exception $e) {
    $pdo->rollBack();
    echo json_encode(["success"=>false, "message"=>$e->getMessage()]);
}
?>""",

    "banco.sql": """CREATE TABLE IF NOT EXISTS entregas (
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
  atualizado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
"""
}

# Cria pasta
os.makedirs("acougue", exist_ok=True)

# Cria arquivos
for nome, conteudo in arquivos.items():
    with open(os.path.join("acougue", nome), "w", encoding="utf-8") as f:
        f.write(conteudo)

# Compacta
with zipfile.ZipFile("acougue.zip", "w") as zipf:
    for nome in arquivos.keys():
        zipf.write(os.path.join("acougue", nome), arcname=f"acougue/{nome}")

print("✅ Projeto gerado em acougue.zip")
