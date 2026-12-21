import { useState } from 'react';

export default function App() {
  const [items, setItems] = useState([]);
  const [status, setStatus] = useState('');

  function addItem(event) {
    event.preventDefault();
    const form = event.currentTarget;
    const fields = new FormData(form);
    const sku = String(fields.get('sku') ?? '').trim().toUpperCase();
    const name = String(fields.get('name') ?? '').trim();

    if (!sku || !name) {
      setStatus('Completa el SKU y el nombre.');
      return;
    }
    if (items.some((item) => item.sku === sku)) {
      setStatus(`El SKU ${sku} ya existe.`);
      return;
    }

    setItems((current) => [...current, { sku, name }]);
    setStatus('Existencia añadida.');
    form.reset();
  }

  return (
    <main>
      <h1>Existencias de Brújula</h1>
      <form onSubmit={addItem}>
        <label>
          SKU
          <input name="sku" autoComplete="off" />
        </label>
        <label>
          Nombre
          <input name="name" autoComplete="off" />
        </label>
        <button type="submit">Añadir existencia</button>
      </form>
      <p role="status">{status}</p>
      <ul aria-label="Existencias">
        {items.map((item) => (
          <li key={item.sku}>{item.sku} — {item.name}</li>
        ))}
      </ul>
    </main>
  );
}
