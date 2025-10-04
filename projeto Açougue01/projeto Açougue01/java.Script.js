// Confirmar pedido
document.getElementById("btn-confirmar").addEventListener("click", () => {
  const nome = document.getElementById("cliente-nome").value;
  const telefone = document.getElementById("cliente-telefone").value;
  const endereco = document.getElementById("cliente-endereco").value;

  if (!nome || !telefone || !endereco) {
    alert("Por favor, preencha todos os dados!");
    return;
  }

  const pedido = {
    cliente: { nome, telefone, endereco },
    itens: carrinho,
    subtotal: carrinho.reduce((t, i) => t + i.subtotal, 0),
    total: carrinho.reduce((t, i) => t + i.subtotal, 0) // pode aplicar taxas/descontos aqui
  };

  fetch("salvar_pedido.php", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(pedido)
  })
    .then(res => res.json())
    .then(data => {
      if (data.success) {
        alert("Pedido confirmado! Nº " + data.numero_pedido);
        carrinho.length = 0;
        listaCarrinho.innerHTML = "";
        document.getElementById("form-cliente").style.display = "none";
      } else {
        alert("Erro: " + data.message);
      }
    })
    .catch(err => {
      console.error("Erro ao salvar pedido:", err);
      alert("Erro de conexão com servidor!");
    });
});
