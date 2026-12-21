const form = document.querySelector('#stock-form');
const list = document.querySelector('#stock-list');
const status = document.querySelector('#stock-status');
const user = localStorage.getItem('brujula-user');
const existencias = new Map();

document.querySelector('#user').textContent = user ?? '';

if (!user) {
  window.location.replace('/');
}

form.addEventListener('submit', (event) => {
  event.preventDefault();
  const sku = document.querySelector('#sku').value.trim().toUpperCase();
  const name = document.querySelector('#name').value.trim();

  if (existencias.has(sku)) {
    status.textContent = `El SKU ${sku} ya existe.`;
    return;
  }

  existencias.set(sku, name);
  const item = document.createElement('li');
  item.textContent = `${sku} — ${name}`;
  list.append(item);
  status.textContent = 'Existencia añadida.';
  form.reset();
});
