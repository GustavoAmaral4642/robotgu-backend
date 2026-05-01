# ⚡ RESUMO ULTRA-RÁPIDO - Frontend Contexto Global

## 🎯 MUDANÇA NO BACKEND

```
POST /chat                          → contexto isolado (padrão)
POST /chat?useGlobalContext=true    → contexto global (NOVO!)
```

---

## ✅ O QUE FAZER

### **1. Adicionar checkbox**
```html
<input 
  type="checkbox" 
  onChange={e => setUseGlobalContext(e.target.checked)}
/>
Usar contexto global
```

### **2. Modificar URL do POST**
```javascript
// ANTES
fetch('http://localhost:8080/chat', { ... })

// DEPOIS
const url = useGlobalContext
  ? 'http://localhost:8080/chat?useGlobalContext=true'
  : 'http://localhost:8080/chat';

fetch(url, { ... })
```

---

## 📋 CÓDIGO COMPLETO (React)

```jsx
const [useGlobalContext, setUseGlobalContext] = useState(false);

const handleSubmit = async (e) => {
  e.preventDefault();
  
  const url = useGlobalContext
    ? 'http://localhost:8080/chat?useGlobalContext=true'
    : 'http://localhost:8080/chat';
  
  const response = await fetch(url, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ subject, question })
  });
  
  const data = await response.json();
  setAnswer(data.answer);
};

return (
  <form onSubmit={handleSubmit}>
    <input value={subject} onChange={e => setSubject(e.target.value)} />
    <textarea value={question} onChange={e => setQuestion(e.target.value)} />
    
    <label>
      <input
        type="checkbox"
        checked={useGlobalContext}
        onChange={e => setUseGlobalContext(e.target.checked)}
      />
      Usar contexto global
    </label>
    
    <button type="submit">Enviar</button>
  </form>
);
```

---

## 💡 QUANDO USAR

| Checkbox | Quando usar |
|----------|-------------|
| ❌ Desmarcado | Perguntas focadas em 1 assunto |
| ✅ Marcado | Comparações entre assuntos |

---

**PRONTO! São só 3 mudanças:**
1. State `useGlobalContext`
2. Checkbox no JSX
3. URL condicional no fetch

**Documentação completa:** `FRONTEND_CONTEXTO_GLOBAL.md` 🚀

