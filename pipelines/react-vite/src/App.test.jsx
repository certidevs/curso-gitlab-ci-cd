import { cleanup, fireEvent, render, screen } from '@testing-library/react';
import { afterEach, describe, expect, it } from 'vitest';
import App from './App.jsx';

afterEach(cleanup);

describe('existencias', () => {
  it('añade un SKU y normaliza sus mayúsculas', () => {
    render(<App />);
    fireEvent.change(screen.getByLabelText('SKU'), { target: { value: 'chaqueta-01' } });
    fireEvent.change(screen.getByLabelText('Nombre'), { target: { value: 'Chaqueta ligera' } });
    fireEvent.click(screen.getByRole('button', { name: 'Añadir existencia' }));

    expect(screen.getByRole('listitem')).toHaveTextContent('CHAQUETA-01 — Chaqueta ligera');
    expect(screen.getByRole('status')).toHaveTextContent('Existencia añadida.');
  });

  it('rechaza un SKU duplicado sin añadir otra fila', () => {
    render(<App />);
    const sku = screen.getByLabelText('SKU');
    const name = screen.getByLabelText('Nombre');
    const button = screen.getByRole('button', { name: 'Añadir existencia' });

    fireEvent.change(sku, { target: { value: 'cable-01' } });
    fireEvent.change(name, { target: { value: 'Cable de montaña' } });
    fireEvent.click(button);
    fireEvent.change(sku, { target: { value: 'CABLE-01' } });
    fireEvent.change(name, { target: { value: 'Cable duplicado' } });
    fireEvent.click(button);

    expect(screen.getAllByRole('listitem')).toHaveLength(1);
    expect(screen.getByRole('status')).toHaveTextContent('El SKU CABLE-01 ya existe.');
  });
});
