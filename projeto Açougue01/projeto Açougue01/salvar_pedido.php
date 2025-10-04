<?php
header("Content-Type: application/json; charset=utf-8");
require_once "db.php";

// Receber dados JSON
$dados = json_decode(file_get_contents("php://input"), true);

if (!$dados) {
    echo json_encode(["success" => false, "message" => "Nenhum dado recebido"]);
    exit;
}

try {
    $pdo->beginTransaction();

    // Inserir cliente
    $stmt = $pdo->prepare("INSERT INTO clientes (nome, telefone, endereco, cidade, cep, data_cadastro, ativo) VALUES (?, ?, ?, ?, ?, NOW(), 1)");
    $stmt->execute([
        $dados['cliente']['nome'],
        $dados['cliente']['telefone'],
        $dados['cliente']['endereco'],
        $dados['cliente']['cidade'] ?? null,
        $dados['cliente']['cep'] ?? null
    ]);
    $cliente_id = $pdo->lastInsertId();

    // Criar pedido
    $numero_pedido = "PED" . date("YmdHis");
    $stmt = $pdo->prepare("INSERT INTO pedidos (cliente_id, numero_pedido, status_pedido, tipo_entrega, subtotal, total, data_pedido) VALUES (?, ?, 'pendente', 'delivery', ?, ?, NOW())");
    $stmt->execute([
        $cliente_id,
        $numero_pedido,
        $dados['subtotal'],
        $dados['total']
    ]);
    $pedido_id = $pdo->lastInsertId();

    // Inserir itens
    $stmtItem = $pdo->prepare("INSERT INTO itens_pedido (pedido_id, produto_id, quantidade_kg, preco_unitario, subtotal) VALUES (?, NULL, ?, ?, ?)");
    foreach ($dados['itens'] as $item) {
        $stmtItem->execute([
            $pedido_id,
            $item['peso'],
            $item['precoUnit'],
            $item['subtotal']
        ]);
    }

    // Inserir entrega
    $stmt = $pdo->prepare("INSERT INTO entregas (pedido_id, cliente_id, endereco_entrega, cidade, cep, data_entrega_prevista, status, criado_em) VALUES (?, ?, ?, ?, ?, DATE_ADD(NOW(), INTERVAL 1 DAY), 'pendente', NOW())");
    $stmt->execute([
        $pedido_id,
        $cliente_id,
        $dados['cliente']['endereco'],
        $dados['cliente']['cidade'] ?? null,
        $dados['cliente']['cep'] ?? null
    ]);

    $pdo->commit();

    echo json_encode(["success" => true, "message" => "Pedido registrado com sucesso!", "numero_pedido" => $numero_pedido]);

} catch (Exception $e) {
    $pdo->rollBack();
    echo json_encode(["success" => false, "message" => "Erro: " . $e->getMessage()]);
}
