<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<title>Garment Production Tracker (serverless)</title>
<style>
body { font-family: Arial, sans-serif; max-width: 720px; margin: 30px auto; padding: 0 12px; }
input, select, button { padding: 6px; margin: 4px 4px 4px 0; }
table { border-collapse: collapse; width: 100%; margin-top: 16px; }
th, td { border: 1px solid #ccc; padding: 6px; text-align: left; }
th { background: #eee; }
</style>
</head>
<body>
<h1>Garment Production Tracker</h1>
<p>Serverless version: S3, API Gateway, Lambda, DynamoDB</p>

<form id="f">
  <input id="order_id" placeholder="Order number" required>
  <input id="customer" placeholder="Customer" required>
  <select id="stage">
    <option>Cutting</option>
    <option>Stitching</option>
    <option>Finishing</option>
    <option>Packing</option>
  </select>
  <input id="quantity" type="number" min="1" placeholder="Quantity" required>
  <button type="submit">Save order</button>
</form>

<table>
  <thead><tr><th>Order</th><th>Customer</th><th>Stage</th><th>Quantity</th></tr></thead>
  <tbody id="rows"></tbody>
</table>

<script>
const API = "${api_url}";

async function load() {
  const res = await fetch(API);
  const orders = await res.json();
  orders.sort((a, b) => a.order_id.localeCompare(b.order_id));
  const body = document.getElementById("rows");
  body.innerHTML = "";
  for (const o of orders) {
    const tr = document.createElement("tr");
    for (const key of ["order_id", "customer", "stage", "quantity"]) {
      const td = document.createElement("td");
      td.textContent = o[key];
      tr.appendChild(td);
    }
    body.appendChild(tr);
  }
}

document.getElementById("f").addEventListener("submit", async (e) => {
  e.preventDefault();
  const data = {
    order_id: document.getElementById("order_id").value,
    customer: document.getElementById("customer").value,
    stage: document.getElementById("stage").value,
    quantity: document.getElementById("quantity").value
  };
  await fetch(API, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(data)
  });
  e.target.reset();
  load();
});

load();
</script>
</body>
</html>
