import { Component } from '@angular/core';

declare global {
  interface Window {
    runtimeConfig?: {
      apiBaseUrl: string;
    };
  }
}

@Component({
  imports: [],
  selector: 'app-root',
  styleUrl: './app.css',
  templateUrl: './app.html',
})
export class App {
  readonly titulo = 'Existencias';
  readonly apiBaseUrl = window.runtimeConfig?.apiBaseUrl ?? '/api';
}
