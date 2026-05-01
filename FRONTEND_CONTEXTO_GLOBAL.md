# 🎯 RESUMO PARA IMPLEMENTAÇÃO FRONTEND - Contexto Global

## ✅ O QUE MUDOU NO BACKEND

O endpoint POST /chat agora aceita um parâmetro opcional `useGlobalContext`:

```
POST /chat                          → IA vê apenas conversas do mesmo subject
POST /chat?useGlobalContext=true    → IA vê TODAS as conversas (todos os subjects)
```

**Nada mais mudou!** O body continua igual: `{ subject, question }`

---

## 🎨 O QUE VOCÊ PRECISA FAZER NO FRONTEND

### **1. Adicionar checkbox/toggle no formulário de nova pergunta**

```
┌─────────────────────────────────────┐
│ Nova Pergunta                       │
├─────────────────────────────────────┤
│ Assunto: [java         ▼]          │
│                                     │
│ Pergunta:                           │
│ ┌─────────────────────────────────┐ │
│ │ Compare Java e Python           │ │
│ └─────────────────────────────────┘ │
│                                     │
│ ☑ Usar contexto global             │ ← ADICIONE ISSO!
│   (IA verá todas as conversas)     │
│                                     │
│ [Enviar]                            │
└─────────────────────────────────────┘
```

---

### **2. Modificar a função que envia POST**

**ANTES:**
```javascript
const response = await fetch('http://localhost:8080/chat', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({ subject, question })
});
```

**DEPOIS:**
```javascript
// Adicionar parâmetro se checkbox marcado
const url = useGlobalContext
  ? 'http://localhost:8080/chat?useGlobalContext=true'
  : 'http://localhost:8080/chat';

const response = await fetch(url, {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({ subject, question })
});
```

---

## 📋 CÓDIGO PRONTO - COPIAR E COLAR

### **OPÇÃO 1: React**

```jsx
import { useState } from 'react';

function NewQuestionForm() {
  const [subject, setSubject] = useState('');
  const [question, setQuestion] = useState('');
  const [useGlobalContext, setUseGlobalContext] = useState(false); // ← NOVO
  const [answer, setAnswer] = useState('');
  const [loading, setLoading] = useState(false);

  const handleSubmit = async (e) => {
    e.preventDefault();
    setLoading(true);

    // ← MODIFICADO: URL condicional
    const url = useGlobalContext
      ? 'http://localhost:8080/chat?useGlobalContext=true'
      : 'http://localhost:8080/chat';

    try {
      const response = await fetch(url, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ subject, question })
      });

      const data = await response.json();
      setAnswer(data.answer);
    } catch (error) {
      console.error('Erro:', error);
      alert('Erro ao enviar pergunta');
    } finally {
      setLoading(false);
    }
  };

  return (
    <form onSubmit={handleSubmit}>
      <input
        type="text"
        value={subject}
        onChange={(e) => setSubject(e.target.value)}
        placeholder="Assunto (ex: java)"
        required
      />

      <textarea
        value={question}
        onChange={(e) => setQuestion(e.target.value)}
        placeholder="Sua pergunta..."
        required
      />

      {/* ← NOVO: Checkbox */}
      <label style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
        <input
          type="checkbox"
          checked={useGlobalContext}
          onChange={(e) => setUseGlobalContext(e.target.checked)}
        />
        <span>
          Usar contexto global (IA verá todas as conversas, não só sobre "{subject}")
        </span>
      </label>

      <button type="submit" disabled={loading}>
        {loading ? 'Enviando...' : 'Enviar pergunta'}
      </button>

      {answer && (
        <div className="answer">
          <h3>Resposta:</h3>
          <p>{answer}</p>
        </div>
      )}
    </form>
  );
}

export default NewQuestionForm;
```

---

### **OPÇÃO 2: Vue 3**

```vue
<template>
  <form @submit.prevent="handleSubmit">
    <input
      v-model="subject"
      type="text"
      placeholder="Assunto (ex: java)"
      required
    />

    <textarea
      v-model="question"
      placeholder="Sua pergunta..."
      required
    />

    <!-- NOVO: Checkbox -->
    <label style="display: flex; align-items: center; gap: 8px">
      <input
        v-model="useGlobalContext"
        type="checkbox"
      />
      <span>
        Usar contexto global (IA verá todas as conversas, não só sobre "{{ subject }}")
      </span>
    </label>

    <button type="submit" :disabled="loading">
      {{ loading ? 'Enviando...' : 'Enviar pergunta' }}
    </button>

    <div v-if="answer" class="answer">
      <h3>Resposta:</h3>
      <p>{{ answer }}</p>
    </div>
  </form>
</template>

<script setup>
import { ref } from 'vue';

const subject = ref('');
const question = ref('');
const useGlobalContext = ref(false); // ← NOVO
const answer = ref('');
const loading = ref(false);

const handleSubmit = async () => {
  loading.value = true;

  // ← MODIFICADO: URL condicional
  const url = useGlobalContext.value
    ? 'http://localhost:8080/chat?useGlobalContext=true'
    : 'http://localhost:8080/chat';

  try {
    const response = await fetch(url, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        subject: subject.value,
        question: question.value
      })
    });

    const data = await response.json();
    answer.value = data.answer;
  } catch (error) {
    console.error('Erro:', error);
    alert('Erro ao enviar pergunta');
  } finally {
    loading.value = false;
  }
};
</script>
```

---

### **OPÇÃO 3: JavaScript Vanilla**

```html
<form id="questionForm">
  <input
    id="subject"
    type="text"
    placeholder="Assunto (ex: java)"
    required
  />

  <textarea
    id="question"
    placeholder="Sua pergunta..."
    required
  ></textarea>

  <!-- NOVO: Checkbox -->
  <label style="display: flex; align-items: center; gap: 8px">
    <input id="useGlobalContext" type="checkbox" />
    <span>Usar contexto global (IA verá todas as conversas)</span>
  </label>

  <button type="submit">Enviar pergunta</button>
</form>

<div id="answer"></div>

<script>
document.getElementById('questionForm').addEventListener('submit', async (e) => {
  e.preventDefault();

  const subject = document.getElementById('subject').value;
  const question = document.getElementById('question').value;
  const useGlobalContext = document.getElementById('useGlobalContext').checked; // ← NOVO

  // ← MODIFICADO: URL condicional
  const url = useGlobalContext
    ? 'http://localhost:8080/chat?useGlobalContext=true'
    : 'http://localhost:8080/chat';

  try {
    const response = await fetch(url, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ subject, question })
    });

    const data = await response.json();
    document.getElementById('answer').textContent = data.answer;
  } catch (error) {
    console.error('Erro:', error);
    alert('Erro ao enviar pergunta');
  }
});
</script>
```

---

### **OPÇÃO 4: Angular**

```typescript
// component.ts
import { Component } from '@angular/core';
import { HttpClient } from '@angular/common/http';

@Component({
  selector: 'app-new-question',
  templateUrl: './new-question.component.html'
})
export class NewQuestionComponent {
  subject = '';
  question = '';
  useGlobalContext = false; // ← NOVO
  answer = '';
  loading = false;

  constructor(private http: HttpClient) {}

  onSubmit() {
    this.loading = true;

    // ← MODIFICADO: URL condicional
    const url = this.useGlobalContext
      ? 'http://localhost:8080/chat?useGlobalContext=true'
      : 'http://localhost:8080/chat';

    this.http.post<{ answer: string }>(url, {
      subject: this.subject,
      question: this.question
    }).subscribe({
      next: (data) => {
        this.answer = data.answer;
        this.loading = false;
      },
      error: (error) => {
        console.error('Erro:', error);
        alert('Erro ao enviar pergunta');
        this.loading = false;
      }
    });
  }
}
```

```html
<!-- component.html -->
<form (ngSubmit)="onSubmit()">
  <input
    [(ngModel)]="subject"
    name="subject"
    type="text"
    placeholder="Assunto (ex: java)"
    required
  />

  <textarea
    [(ngModel)]="question"
    name="question"
    placeholder="Sua pergunta..."
    required
  ></textarea>

  <!-- NOVO: Checkbox -->
  <label style="display: flex; align-items: center; gap: 8px">
    <input
      [(ngModel)]="useGlobalContext"
      name="useGlobalContext"
      type="checkbox"
    />
    <span>
      Usar contexto global (IA verá todas as conversas, não só sobre "{{ subject }}")
    </span>
  </label>

  <button type="submit" [disabled]="loading">
    {{ loading ? 'Enviando...' : 'Enviar pergunta' }}
  </button>

  <div *ngIf="answer" class="answer">
    <h3>Resposta:</h3>
    <p>{{ answer }}</p>
  </div>
</form>
```

---

## 💡 QUANDO ORIENTAR O USUÁRIO A USAR?

### **Dica visual/tooltip ao lado do checkbox:**

```
☑ Usar contexto global
   ℹ️ Marque esta opção quando sua pergunta envolver comparações
      entre assuntos diferentes (ex: "Compare Java e Python").
      Deixe desmarcado para perguntas focadas em um único assunto.
```

### **Ou mensagem condicional:**

```javascript
// Detectar palavras-chave na pergunta
const suggestGlobalContext = question.toLowerCase().includes('compar') ||
                             question.toLowerCase().includes('diferenç') ||
                             question.toLowerCase().includes('qual é melhor');

{suggestGlobalContext && (
  <div className="suggestion">
    💡 Dica: Sua pergunta parece envolver comparação.
       Considere marcar "contexto global" para uma resposta mais precisa.
  </div>
)}
```

---

## ✅ CHECKLIST DE IMPLEMENTAÇÃO

- [ ] Adicionar state/variável para `useGlobalContext` (boolean)
- [ ] Adicionar checkbox no formulário
- [ ] Modificar URL do fetch para condicional
- [ ] Testar com checkbox desmarcado (comportamento antigo)
- [ ] Testar com checkbox marcado (contexto global)
- [ ] (Opcional) Adicionar tooltip/dica de quando usar
- [ ] (Opcional) Estilizar checkbox

---

## 🎨 ESTILIZAÇÃO SUGERIDA (CSS)

```css
.global-context-checkbox {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 12px;
  background: #f5f5f5;
  border-radius: 8px;
  margin: 16px 0;
  cursor: pointer;
  transition: background 0.2s;
}

.global-context-checkbox:hover {
  background: #e0e0e0;
}

.global-context-checkbox input[type="checkbox"] {
  width: 18px;
  height: 18px;
  cursor: pointer;
}

.global-context-checkbox label {
  cursor: pointer;
  user-select: none;
}

.global-context-info {
  font-size: 12px;
  color: #666;
  margin-top: 4px;
  font-style: italic;
}
```

---

## 🧪 COMO TESTAR

### **Teste 1: Contexto isolado (padrão)**
1. Deixe checkbox **desmarcado**
2. Assunto: "java"
3. Pergunta: "O que é herança?"
4. Enviar
5. ✅ Deve funcionar normalmente

### **Teste 2: Contexto global**
1. **Marque** o checkbox
2. Assunto: "java"
3. Pergunta: "Compare Java e Python"
4. Enviar
5. ✅ Resposta deve considerar conversas sobre Java E Python

### **Teste 3: Verificar URL no DevTools**
1. Abra Network (F12)
2. Envie pergunta com checkbox marcado
3. Veja requisição POST
4. ✅ URL deve ser: `http://localhost:8080/chat?useGlobalContext=true`

---

## 📊 COMPARAÇÃO VISUAL

```
SEM checkbox (antes):
┌────────────────────────┐
│ Subject: java          │
│ Question: Compare...   │
│ [Enviar]              │
└────────────────────────┘
        ↓
POST /chat
→ IA vê só "java"


COM checkbox (agora):
┌────────────────────────┐
│ Subject: java          │
│ Question: Compare...   │
│ ☑ Contexto global     │  ← NOVO!
│ [Enviar]              │
└────────────────────────┘
        ↓
POST /chat?useGlobalContext=true
→ IA vê TUDO (java, python, etc.)
```

---

## 🎯 RESUMO EXECUTIVO

**O QUE FAZER:**
1. Adicionar 1 checkbox no formulário
2. Adicionar 1 variável boolean (`useGlobalContext`)
3. Modificar a URL do fetch (if ternário)

**PRONTO!** São literalmente **3 linhas de código** (+ checkbox no HTML).

**BENEFÍCIO:**
- Resolve problema do ChatGPT (contexto limitado por assunto)
- Usuário controla se quer contexto focado ou amplo
- Útil para comparações e análises cruzadas

---

## 📚 EXEMPLO COMPLETO MINIMALISTA

```javascript
// Estado
const [useGlobalContext, setUseGlobalContext] = useState(false);

// HTML
<input type="checkbox" onChange={e => setUseGlobalContext(e.target.checked)} />

// Fetch
const url = useGlobalContext ? '/chat?useGlobalContext=true' : '/chat';
fetch(url, { method: 'POST', body: JSON.stringify({ subject, question }) });
```

**ISSO É TUDO!** 🚀

---

**Escolha a opção do seu framework, copie, cole e ajuste os estilos!** ✅

