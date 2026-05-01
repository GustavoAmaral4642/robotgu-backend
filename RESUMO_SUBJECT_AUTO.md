# ⚡ RESUMO - Subject Automático

## ✅ IMPLEMENTADO

Subject agora é **OPCIONAL**! Se vazio, a IA sugere automaticamente.

---

## 🚀 COMO USAR

### **Opção 1: Subject manual (como antes)**
```json
POST /chat
{
  "subject": "java",
  "question": "O que é herança?"
}
```
→ Usa "java", busca contexto, salva com "java"

---

### **Opção 2: Subject automático (NOVO!)**
```json
POST /chat
{
  "subject": "",
  "question": "Como usar hooks no React?"
}
```
→ IA sugere "react hooks", salva com isso

---

## 📋 REGRAS

| Configuração | Valor |
|--------------|-------|
| Máximo de palavras | 10 palavras |
| Formato | Minúsculas, descritivo |
| Fallback | "geral" se falhar |

---

## 🧪 TESTE

```powershell
# Subject vazio
Invoke-RestMethod -Uri "http://localhost:8080/chat" -Method POST `
  -ContentType "application/json" `
  -Body '{"subject":"","question":"Como criar API REST com Spring?"}'

# IA vai sugerir algo como: "spring boot rest api"
```

---

## 💡 FRONTEND

Agora você pode:

**1. Deixar subject opcional:**
```jsx
<input 
  value={subject} 
  onChange={e => setSubject(e.target.value)}
  placeholder="Assunto (opcional - deixe vazio para auto-detectar)"
/>
```

**2. Adicionar checkbox "Auto":**
```jsx
<label>
  <input type="checkbox" onChange={e => setSubject(e.target.checked ? "" : subject)} />
  Detectar automaticamente
</label>
```

---

## ✅ VANTAGENS

- 🎯 UX melhor (menos atrito)
- 🤖 IA classifica melhor que usuário
- 📝 Até 10 palavras (descritivo)
- 💰 Zero custo extra (mesma chamada)
- 🔄 100% backward compatible

---

## 📚 EXEMPLOS DE SUBJECTS SUGERIDOS

| Pergunta | Subject sugerido |
|----------|------------------|
| "Como usar async/await em JS?" | javascript async await |
| "Diferença entre List e Set" | java collections list set |
| "Configurar JWT no Spring" | spring security jwt |
| "O que é Redux?" | react redux state management |

---

**Documentação completa:** `SUBJECT_AUTOMATICO.md`  
**Testar:** `.\test-auto-subject.ps1`

**Pronto para usar!** 🚀

