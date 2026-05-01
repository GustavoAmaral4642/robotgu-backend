# 🎨 EXEMPLOS DE CÓDIGO - Importação ChatGPT

Exemplos práticos para diferentes frameworks populares.

---

## 📱 VANILLA JAVASCRIPT

```html
<!DOCTYPE html>
<html>
<head>
  <title>Importar ChatGPT</title>
  <style>
    .modal { display: none; position: fixed; top: 50%; left: 50%; transform: translate(-50%, -50%); 
             background: white; padding: 20px; border-radius: 8px; box-shadow: 0 4px 20px rgba(0,0,0,0.3); }
    .modal.show { display: block; }
    .loading { opacity: 0.5; pointer-events: none; }
  </style>
</head>
<body>
  <h1>Importar Conversas do ChatGPT</h1>
  
  <input type="file" id="file-input" accept=".json" />
  
  <div id="preview-modal" class="modal">
    <h2>Preview da Importação</h2>
    <div id="preview-content"></div>
    <button onclick="confirmImport()">Importar</button>
    <button onclick="closeModal()">Cancelar</button>
  </div>
  
  <div id="result"></div>

  <script>
    let fileContent = null;
    
    document.getElementById('file-input').addEventListener('change', async (e) => {
      const file = e.target.files[0];
      if (!file) return;
      
      // Validar
      if (file.size > 10 * 1024 * 1024) {
        alert('Arquivo muito grande! Máximo: 10 MB');
        return;
      }
      
      // Ler
      fileContent = await file.text();
      
      // Preview
      showPreview();
    });
    
    async function showPreview() {
      try {
        const response = await fetch('http://localhost:8080/chat/debug-import', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json; charset=utf-8' },
          body: fileContent
        });
        
        const preview = await response.json();
        
        document.getElementById('preview-content').innerHTML = `
          <p><strong>Total de conversas:</strong> ${preview.totalConversations}</p>
          <p><strong>Conversas:</strong></p>
          <ul>
            ${preview.conversations.slice(0, 5).map(c => 
              `<li>${c.title} (${c.totalMessages} mensagens)</li>`
            ).join('')}
            ${preview.conversations.length > 5 ? 
              `<li>... e mais ${preview.conversations.length - 5} conversas</li>` : ''}
          </ul>
        `;
        
        document.getElementById('preview-modal').classList.add('show');
        
      } catch (error) {
        alert('Erro ao analisar arquivo: ' + error.message);
      }
    }
    
    async function confirmImport() {
      document.body.classList.add('loading');
      closeModal();
      
      try {
        const response = await fetch('http://localhost:8080/chat/import', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json; charset=utf-8' },
          body: fileContent
        });
        
        const result = await response.json();
        
        if (response.ok) {
          document.getElementById('result').innerHTML = `
            <h3>✅ Importação Concluída!</h3>
            <p>Memórias importadas: <strong>${result.memoriesImported}</strong></p>
            <p>Duplicadas puladas: ${result.duplicatesSkipped}</p>
            <p>Tempo: ${(result.importDurationMs / 1000).toFixed(1)}s</p>
            <p>Assuntos criados: ${result.subjectsCreated.join(', ')}</p>
          `;
        } else {
          throw new Error(result.error);
        }
        
      } catch (error) {
        alert('Erro na importação: ' + error.message);
      } finally {
        document.body.classList.remove('loading');
      }
    }
    
    function closeModal() {
      document.getElementById('preview-modal').classList.remove('show');
    }
  </script>
</body>
</html>
```

---

## ⚛️ REACT

```jsx
import React, { useState } from 'react';

function ChatGPTImporter() {
  const [state, setState] = useState('idle'); // idle, previewing, importing, success, error
  const [preview, setPreview] = useState(null);
  const [result, setResult] = useState(null);
  const [error, setError] = useState(null);
  const [fileContent, setFileContent] = useState(null);

  const handleFileChange = async (event) => {
    const file = event.target.files[0];
    if (!file) return;

    // Validar
    if (file.size > 10 * 1024 * 1024) {
      setError('Arquivo muito grande! Máximo: 10 MB');
      setState('error');
      return;
    }

    try {
      // Ler arquivo
      const content = await file.text();
      setFileContent(content);

      // Preview
      setState('previewing');
      const response = await fetch('http://localhost:8080/chat/debug-import', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=utf-8' },
        body: content
      });

      const previewData = await response.json();
      setPreview(previewData);

    } catch (err) {
      setError(err.message);
      setState('error');
    }
  };

  const handleImport = async () => {
    setState('importing');

    try {
      const response = await fetch('http://localhost:8080/chat/import', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=utf-8' },
        body: fileContent
      });

      const importResult = await response.json();

      if (response.ok) {
        setResult(importResult);
        setState('success');
      } else {
        throw new Error(importResult.error);
      }

    } catch (err) {
      setError(err.message);
      setState('error');
    }
  };

  return (
    <div className="chatgpt-importer">
      <h2>Importar Conversas do ChatGPT</h2>

      {state === 'idle' && (
        <div>
          <input
            type="file"
            accept=".json"
            onChange={handleFileChange}
          />
          <p className="hint">
            Selecione o arquivo <strong>conversations.json</strong> exportado do ChatGPT
          </p>
        </div>
      )}

      {state === 'previewing' && preview && (
        <div className="preview-modal">
          <h3>Preview da Importação</h3>
          <div className="stats">
            <p><strong>Total de conversas:</strong> {preview.totalConversations}</p>
          </div>
          <div className="conversations-list">
            <h4>Conversas encontradas:</h4>
            <ul>
              {preview.conversations.slice(0, 10).map((conv, i) => (
                <li key={i}>
                  {conv.title} ({conv.totalMessages} mensagens)
                </li>
              ))}
              {preview.conversations.length > 10 && (
                <li>... e mais {preview.conversations.length - 10} conversas</li>
              )}
            </ul>
          </div>
          <div className="actions">
            <button onClick={() => setState('idle')}>Cancelar</button>
            <button onClick={handleImport} className="primary">
              Importar Agora
            </button>
          </div>
        </div>
      )}

      {state === 'importing' && (
        <div className="loading">
          <div className="spinner"></div>
          <p>Importando... Isso pode demorar até 1 minuto</p>
        </div>
      )}

      {state === 'success' && result && (
        <div className="success">
          <h3>✅ Importação Concluída!</h3>
          <div className="result-stats">
            <p><strong>Memórias importadas:</strong> {result.memoriesImported}</p>
            <p><strong>Duplicadas puladas:</strong> {result.duplicatesSkipped}</p>
            <p><strong>Tempo:</strong> {(result.importDurationMs / 1000).toFixed(1)}s</p>
          </div>
          <div className="subjects-created">
            <h4>Assuntos criados:</h4>
            <div className="tags">
              {result.subjectsCreated.slice(0, 10).map((subject, i) => (
                <span key={i} className="tag">{subject}</span>
              ))}
            </div>
          </div>
          <button onClick={() => window.location.reload()}>
            Importar Outro Arquivo
          </button>
        </div>
      )}

      {state === 'error' && (
        <div className="error">
          <h3>❌ Erro na Importação</h3>
          <p>{error}</p>
          <button onClick={() => setState('idle')}>Tentar Novamente</button>
        </div>
      )}
    </div>
  );
}

export default ChatGPTImporter;
```

---

## 🟢 VUE 3

```vue
<template>
  <div class="chatgpt-importer">
    <h2>Importar Conversas do ChatGPT</h2>

    <!-- Seleção de arquivo -->
    <div v-if="state === 'idle'">
      <input 
        type="file" 
        accept=".json" 
        @change="handleFileChange"
        ref="fileInput"
      />
      <p class="hint">
        Selecione o arquivo <strong>conversations.json</strong> exportado do ChatGPT
      </p>
    </div>

    <!-- Preview -->
    <div v-if="state === 'previewing' && preview" class="preview-modal">
      <h3>Preview da Importação</h3>
      <div class="stats">
        <p><strong>Total de conversas:</strong> {{ preview.totalConversations }}</p>
      </div>
      <div class="conversations-list">
        <h4>Conversas encontradas:</h4>
        <ul>
          <li v-for="(conv, i) in preview.conversations.slice(0, 10)" :key="i">
            {{ conv.title }} ({{ conv.totalMessages }} mensagens)
          </li>
          <li v-if="preview.conversations.length > 10">
            ... e mais {{ preview.conversations.length - 10 }} conversas
          </li>
        </ul>
      </div>
      <div class="actions">
        <button @click="state = 'idle'">Cancelar</button>
        <button @click="handleImport" class="primary">Importar Agora</button>
      </div>
    </div>

    <!-- Loading -->
    <div v-if="state === 'importing'" class="loading">
      <div class="spinner"></div>
      <p>Importando... Isso pode demorar até 1 minuto</p>
    </div>

    <!-- Sucesso -->
    <div v-if="state === 'success' && result" class="success">
      <h3>✅ Importação Concluída!</h3>
      <div class="result-stats">
        <p><strong>Memórias importadas:</strong> {{ result.memoriesImported }}</p>
        <p><strong>Duplicadas puladas:</strong> {{ result.duplicatesSkipped }}</p>
        <p><strong>Tempo:</strong> {{ (result.importDurationMs / 1000).toFixed(1) }}s</p>
      </div>
      <div class="subjects-created">
        <h4>Assuntos criados:</h4>
        <div class="tags">
          <span v-for="(subject, i) in result.subjectsCreated.slice(0, 10)" :key="i" class="tag">
            {{ subject }}
          </span>
        </div>
      </div>
      <button @click="reset">Importar Outro Arquivo</button>
    </div>

    <!-- Erro -->
    <div v-if="state === 'error'" class="error">
      <h3>❌ Erro na Importação</h3>
      <p>{{ error }}</p>
      <button @click="state = 'idle'">Tentar Novamente</button>
    </div>
  </div>
</template>

<script setup>
import { ref } from 'vue';

const state = ref('idle'); // idle, previewing, importing, success, error
const preview = ref(null);
const result = ref(null);
const error = ref(null);
const fileContent = ref(null);
const fileInput = ref(null);

const handleFileChange = async (event) => {
  const file = event.target.files[0];
  if (!file) return;

  // Validar
  if (file.size > 10 * 1024 * 1024) {
    error.value = 'Arquivo muito grande! Máximo: 10 MB';
    state.value = 'error';
    return;
  }

  try {
    // Ler arquivo
    const content = await file.text();
    fileContent.value = content;

    // Preview
    state.value = 'previewing';
    const response = await fetch('http://localhost:8080/chat/debug-import', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json; charset=utf-8' },
      body: content
    });

    const previewData = await response.json();
    preview.value = previewData;

  } catch (err) {
    error.value = err.message;
    state.value = 'error';
  }
};

const handleImport = async () => {
  state.value = 'importing';

  try {
    const response = await fetch('http://localhost:8080/chat/import', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json; charset=utf-8' },
      body: fileContent.value
    });

    const importResult = await response.json();

    if (response.ok) {
      result.value = importResult;
      state.value = 'success';
    } else {
      throw new Error(importResult.error);
    }

  } catch (err) {
    error.value = err.message;
    state.value = 'error';
  }
};

const reset = () => {
  state.value = 'idle';
  preview.value = null;
  result.value = null;
  error.value = null;
  fileContent.value = null;
  if (fileInput.value) {
    fileInput.value.value = '';
  }
};
</script>

<style scoped>
.chatgpt-importer {
  max-width: 600px;
  margin: 0 auto;
  padding: 20px;
}

.hint {
  color: #666;
  font-size: 0.9em;
}

.preview-modal {
  border: 1px solid #ddd;
  border-radius: 8px;
  padding: 20px;
  background: #f9f9f9;
}

.actions {
  margin-top: 20px;
  display: flex;
  gap: 10px;
  justify-content: flex-end;
}

button.primary {
  background: #007bff;
  color: white;
  border: none;
  padding: 10px 20px;
  border-radius: 4px;
  cursor: pointer;
}

.loading {
  text-align: center;
  padding: 40px;
}

.success {
  background: #d4edda;
  border: 1px solid #c3e6cb;
  border-radius: 8px;
  padding: 20px;
}

.error {
  background: #f8d7da;
  border: 1px solid #f5c6cb;
  border-radius: 8px;
  padding: 20px;
}

.tags {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
}

.tag {
  background: #007bff;
  color: white;
  padding: 4px 12px;
  border-radius: 16px;
  font-size: 0.85em;
}
</style>
```

---

## 🅰️ ANGULAR

```typescript
// chatgpt-importer.component.ts
import { Component } from '@angular/core';
import { HttpClient } from '@angular/common/http';

interface PreviewConversation {
  index: number;
  title: string;
  totalMessages: number;
}

interface PreviewResponse {
  totalConversations: number;
  conversations: PreviewConversation[];
}

interface ImportResult {
  totalConversations: number;
  totalMessages: number;
  memoriesImported: number;
  duplicatesSkipped: number;
  importDurationMs: number;
  subjectsCreated: string[];
  errors: any[];
}

@Component({
  selector: 'app-chatgpt-importer',
  templateUrl: './chatgpt-importer.component.html',
  styleUrls: ['./chatgpt-importer.component.css']
})
export class ChatGptImporterComponent {
  state: 'idle' | 'previewing' | 'importing' | 'success' | 'error' = 'idle';
  preview: PreviewResponse | null = null;
  result: ImportResult | null = null;
  error: string | null = null;
  fileContent: string | null = null;

  constructor(private http: HttpClient) {}

  async onFileChange(event: any) {
    const file = event.target.files[0];
    if (!file) return;

    // Validar
    if (file.size > 10 * 1024 * 1024) {
      this.error = 'Arquivo muito grande! Máximo: 10 MB';
      this.state = 'error';
      return;
    }

    try {
      // Ler arquivo
      this.fileContent = await file.text();

      // Preview
      this.state = 'previewing';
      this.http.post<PreviewResponse>(
        'http://localhost:8080/chat/debug-import',
        this.fileContent,
        { headers: { 'Content-Type': 'application/json; charset=utf-8' } }
      ).subscribe({
        next: (data) => {
          this.preview = data;
        },
        error: (err) => {
          this.error = err.message;
          this.state = 'error';
        }
      });

    } catch (err: any) {
      this.error = err.message;
      this.state = 'error';
    }
  }

  confirmImport() {
    this.state = 'importing';

    this.http.post<ImportResult>(
      'http://localhost:8080/chat/import',
      this.fileContent,
      { headers: { 'Content-Type': 'application/json; charset=utf-8' } }
    ).subscribe({
      next: (data) => {
        this.result = data;
        this.state = 'success';
      },
      error: (err) => {
        this.error = err.error?.error || err.message;
        this.state = 'error';
      }
    });
  }

  cancel() {
    this.state = 'idle';
    this.preview = null;
  }

  reset() {
    this.state = 'idle';
    this.preview = null;
    this.result = null;
    this.error = null;
    this.fileContent = null;
  }
}
```

```html
<!-- chatgpt-importer.component.html -->
<div class="chatgpt-importer">
  <h2>Importar Conversas do ChatGPT</h2>

  <!-- Idle -->
  <div *ngIf="state === 'idle'">
    <input
      type="file"
      accept=".json"
      (change)="onFileChange($event)"
    />
    <p class="hint">
      Selecione o arquivo <strong>conversations.json</strong> exportado do ChatGPT
    </p>
  </div>

  <!-- Preview -->
  <div *ngIf="state === 'previewing' && preview" class="preview-modal">
    <h3>Preview da Importação</h3>
    <div class="stats">
      <p><strong>Total de conversas:</strong> {{ preview.totalConversations }}</p>
    </div>
    <div class="conversations-list">
      <h4>Conversas encontradas:</h4>
      <ul>
        <li *ngFor="let conv of preview.conversations.slice(0, 10)">
          {{ conv.title }} ({{ conv.totalMessages }} mensagens)
        </li>
        <li *ngIf="preview.conversations.length > 10">
          ... e mais {{ preview.conversations.length - 10 }} conversas
        </li>
      </ul>
    </div>
    <div class="actions">
      <button (click)="cancel()">Cancelar</button>
      <button (click)="confirmImport()" class="primary">Importar Agora</button>
    </div>
  </div>

  <!-- Loading -->
  <div *ngIf="state === 'importing'" class="loading">
    <div class="spinner"></div>
    <p>Importando... Isso pode demorar até 1 minuto</p>
  </div>

  <!-- Success -->
  <div *ngIf="state === 'success' && result" class="success">
    <h3>✅ Importação Concluída!</h3>
    <div class="result-stats">
      <p><strong>Memórias importadas:</strong> {{ result.memoriesImported }}</p>
      <p><strong>Duplicadas puladas:</strong> {{ result.duplicatesSkipped }}</p>
      <p><strong>Tempo:</strong> {{ (result.importDurationMs / 1000).toFixed(1) }}s</p>
    </div>
    <div class="subjects-created">
      <h4>Assuntos criados:</h4>
      <div class="tags">
        <span *ngFor="let subject of result.subjectsCreated.slice(0, 10)" class="tag">
          {{ subject }}
        </span>
      </div>
    </div>
    <button (click)="reset()">Importar Outro Arquivo</button>
  </div>

  <!-- Error -->
  <div *ngIf="state === 'error'" class="error">
    <h3>❌ Erro na Importação</h3>
    <p>{{ error }}</p>
    <button (click)="reset()">Tentar Novamente</button>
  </div>
</div>
```

---

## 📝 CSS COMUM (para todos os frameworks)

```css
.chatgpt-importer {
  max-width: 600px;
  margin: 0 auto;
  padding: 20px;
}

.hint {
  color: #666;
  font-size: 0.9em;
  margin-top: 10px;
}

.preview-modal {
  border: 1px solid #ddd;
  border-radius: 8px;
  padding: 20px;
  background: #f9f9f9;
  margin-top: 20px;
}

.stats p {
  font-size: 1.1em;
  margin: 10px 0;
}

.conversations-list {
  margin-top: 20px;
}

.conversations-list ul {
  list-style: none;
  padding: 0;
}

.conversations-list li {
  padding: 8px;
  border-bottom: 1px solid #eee;
}

.actions {
  margin-top: 20px;
  display: flex;
  gap: 10px;
  justify-content: flex-end;
}

button {
  padding: 10px 20px;
  border: 1px solid #ddd;
  border-radius: 4px;
  cursor: pointer;
  background: white;
}

button.primary {
  background: #007bff;
  color: white;
  border: none;
}

button.primary:hover {
  background: #0056b3;
}

.loading {
  text-align: center;
  padding: 40px;
}

.spinner {
  border: 4px solid #f3f3f3;
  border-top: 4px solid #007bff;
  border-radius: 50%;
  width: 40px;
  height: 40px;
  animation: spin 1s linear infinite;
  margin: 0 auto 20px;
}

@keyframes spin {
  0% { transform: rotate(0deg); }
  100% { transform: rotate(360deg); }
}

.success {
  background: #d4edda;
  border: 1px solid #c3e6cb;
  border-radius: 8px;
  padding: 20px;
  margin-top: 20px;
}

.error {
  background: #f8d7da;
  border: 1px solid #f5c6cb;
  border-radius: 8px;
  padding: 20px;
  margin-top: 20px;
}

.result-stats {
  margin: 20px 0;
}

.result-stats p {
  margin: 8px 0;
}

.subjects-created {
  margin-top: 20px;
}

.tags {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  margin-top: 10px;
}

.tag {
  background: #007bff;
  color: white;
  padding: 6px 14px;
  border-radius: 16px;
  font-size: 0.85em;
}
```

---

**Escolha o framework que você está usando e copie o código correspondente!** 🚀

