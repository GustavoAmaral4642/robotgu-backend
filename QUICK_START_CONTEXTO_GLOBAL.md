# ⚡ QUICK START - Contexto Global

## ✅ O que mudou

Adicionado parâmetro opcional `useGlobalContext` no POST /chat.

---

## 🚀 Como usar

### **Modo normal (padrão):**
```http
POST /chat
{ "subject": "java", "question": "O que é herança?" }
```
→ IA vê apenas conversas sobre "java"

---

### **Modo global (novo):**
```http
POST /chat?useGlobalContext=true
{ "subject": "java", "question": "Compare Java e Python" }
```
→ IA vê TODAS as conversas (java, python, etc.)

---

## 📋 Frontend (JavaScript)

```javascript
// Sem contexto global
fetch('http://localhost:8080/chat', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({ subject: 'java', question: 'O que é herança?' })
});

// COM contexto global
fetch('http://localhost:8080/chat?useGlobalContext=true', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({ subject: 'java', question: 'Compare Java e Python' })
});
```

---

## 🎨 Frontend (React checkbox)

```jsx
const [useGlobalContext, setUseGlobalContext] = useState(false);

const url = useGlobalContext
  ? 'http://localhost:8080/chat?useGlobalContext=true'
  : 'http://localhost:8080/chat';

// JSX
<label>
  <input
    type="checkbox"
    checked={useGlobalContext}
    onChange={e => setUseGlobalContext(e.target.checked)}
  />
  Usar contexto global (todas as conversas)
</label>
```

---

## 💡 Quando usar

| Contexto Isolado | Contexto Global |
|------------------|-----------------|
| Perguntas sobre um assunto | Comparações entre assuntos |
| Foco em um tópico | Análises cruzadas |
| Performance (menos tokens) | Resposta mais contextualizada |

---

## 🧪 Testar agora

```powershell
# Garantir que está rodando
.\mvnw.cmd spring-boot:run

# Rodar teste automático
.\test-global-context.ps1
```

---

## 📚 Documentação completa

- **CONTEXTO_GLOBAL.md** → Explicação detalhada + exemplos
- **PROMPT_RAPIDO.txt** → Atualizado com novo parâmetro

---

**Pronto para usar!** Adicione um checkbox no frontend e resolva o problema do ChatGPT! ✅

