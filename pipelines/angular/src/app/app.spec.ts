import { TestBed } from '@angular/core/testing';
import { App } from './app';

describe('App', () => {
  beforeEach(async () => {
    delete window.runtimeConfig;
    await TestBed.configureTestingModule({ imports: [App] }).compileComponents();
  });

  it('renderiza el título del inventario', () => {
    const fixture = TestBed.createComponent(App);
    fixture.detectChanges();

    expect(fixture.nativeElement.querySelector('h1')?.textContent).toContain('Existencias');
  });

  it('usa la configuración recibida al arrancar', () => {
    window.runtimeConfig = { apiBaseUrl: 'https://api.ejemplo.test' };
    const fixture = TestBed.createComponent(App);
    fixture.detectChanges();

    expect(fixture.nativeElement.querySelector('code')?.textContent).toContain('https://api.ejemplo.test');
  });
});
