<?php
header('Content-Type: application/json; charset=utf-8');

require_once 'db.php';

// ler JSON do POST
$input = json_decode(file_get_contents('php://input'), true);
if (!$input) {
    http_response_code(400);
    echo json_encode(['success' => false, 'message' => 'JSON inválido.']);
    exit;
}

$cliente = $input['cliente'] ?? null;
$itens = $input['itens'] ?? null;
$subtotal = $input['subtotal'] ?? 0;
$total = $input['total'] ?? $subtotal;

if (!$cliente || !$itens || count($itens) === 0) {
    http_response_code(400);
    echo json_encode(['success' => false, 'message' => 'Dados incompletos: cliente ou itens faltando.']);
    exit;
}

try {
    $pdo->beginTransaction();

    // 1) Inserir ou recuperar cliente (busca por email então telefone)
    $cliente_id = null;
    if (!empty($cliente['email'])) {
        $stmt = $pdo->prepare("SELECT id FROM clientes WHERE email = ? LIMIT 1");
        $stmt->execute([$cliente['email']]);
        $row = $stmt->fetch();
        if ($row) $cliente_id = $row['id'];
    }
    if (!$cliente_id && !empty($cliente['telefone'])) {
        $stmt = $pdo->prepare("SELECT id FROM clientes WHERE telefone = ? LIMIT 1");
        $stmt->execute([$cliente['telefone']]);
        $row = $stmt->fetch();
        if ($row) $cliente_id = $row['id'];
    }

    if (!$cliente_id) {
        $stmt = $pdo->prepare("INSERT INTO clientes (nome, email, telefone, endereco, cidade, cep, data_cadastro, ativo) VALUES (?, ?, ?, ?, ?, ?, NOW(), 1)");
        $stmt->execute([
            $cliente['nome'] ?? null,
            $cliente['email'] ?? null,
            $cliente['telefone'] ?? null,
            $cliente['endereco'] ?? null,
            $cliente['cidade'] ?? null,
            $cliente['cep'] ?? null
        ]);
        $cliente_id = $pdo->lastInsertId();
    }

    // 2) Gerar número do pedido (PED + timestamp + random)
    $numero_pedido = 'PED' . date('YmdHis') . substr(uniqid(), -4);

    // 3) Inserir pedido
    $stmt = $pdo->prepare("INSERT INTO pedidos (cliente_id, numero_pedido, status_pedido, tipo_entrega, subtotal, desconto, taxa_entrega, total, observacoes, data_pedido) VALUES (?, ?, 'pendente', 'retirada', ?, 0, 0, ?, NULL, NOW())");
    $stmt->execute([$cliente_id, $numero_pedido, $subtotal, $total]);
    $pedido_id = $pdo->lastInsertId();

    // 4) Inserir itens do pedido
    $stmtItem = $pdo->prepare("INSERT INTO itens_pedido (pedido_id, produto_id, tipo_corte_id, quantidade_kg, quantidade_unidades, preco_unitario, subtotal, observacoes) VALUES (?, NULL, NULL, ?, ?, ?, ?, NULL)");

    foreach ($itens as $it) {
        // Como o front não envia product_id, armazenamos nome/descrição no campo observacoes ou você pode mapear produtos pelo nome.
        // Aqui assumimos compras por kg (quantidade em it.peso) ou por unidade.
        $quantidade_kg = isset($it['peso']) && $it['peso'] !== null ? $it['peso'] : null;
        $quantidade_unidades = isset($it['quantidade']) ? $it['quantidade'] : null;
        $preco_unitario = $it['precoUnit'] ?? $it['precoUnitario'] ?? 0;
        $subtotal_item = $it['subtotal'] ?? 0;

        // Inserimos com produto_id NULL (recomendo mapear os produtos por nome e gravar ID real)
        $stmtItem->execute([$pedido_id, $quantidade_kg, $quantidade_unidades, $preco_unitario, $subtotal_item]);
    }

    $pdo->commit();

    echo json_encode(['success' => true, 'message' => 'Pedido salvo com sucesso', 'numero_pedido' => $numero_pedido]);
    exit;
} catch (Exception $e) {
    $pdo->rollBack();
    http_response_code(500);
    echo json_encode(['success' => false, 'message' => 'Erro ao salvar pedido: ' . $e->getMessage()]);
    exit;
}