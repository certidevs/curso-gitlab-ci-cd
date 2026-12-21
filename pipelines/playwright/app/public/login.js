const form = document.querySelector('#login-form');
const status = document.querySelector('#login-status');

if (localStorage.getItem('brujula-user')) {
  window.location.replace('/inventario.html');
}

form.addEventListener('submit', (event) => {
  event.preventDefault();
  const email = document.querySelector('#email').value.trim();
  const password = document.querySelector('#password').value;

  if (email === 'ana@brujula.invalid' && password === 'brujula-demo') {
    localStorage.setItem('brujula-user', email);
    window.location.assign('/inventario.html');
    return;
  }

  status.textContent = 'Correo o clave no válidos.';
});
