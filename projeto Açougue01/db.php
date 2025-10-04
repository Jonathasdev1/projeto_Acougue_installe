<?php
// db.php - ajuste as credenciais abaixo
$DB_HOST = 'localhost';
$DB_NAME = 'boutique_carnes'; // ou o nome que você importou do banco.sql
$DB_USER = 'seu_usuario';
$DB_PASS = 'sua_senha';

$dsn = "mysql:host=$DB_HOST;dbname=$DB_NAME;charset=utf8mb4";

$options = [
    PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
];

try {
    $pdo = new PDO($dsn, $DB_USER, $DB_PASS, $options);
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(['success' => false, 'message' => 'Falha na conexão com o banco: ' . $e->getMessage()]);
    exit;
}