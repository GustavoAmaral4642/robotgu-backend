# 🎨 SUGESTÕES DE UI - Campo Keywords

## 📋 3 Opções de interface

---

## ✅ OPÇÃO 1: Campo Sempre Visível (Simples)

**Melhor para:** Aplicações que querem máxima funcionalidade visível

```
┌────────────────────────────────────────────────┐
│  CHAT COM IA - Memory Chat                    │
└────────────────────────────────────────────────┘

┌────────────────────────────────────────────────┐
│                                                │
│  Assunto                                       │
│  ┌──────────────────────────────────────────┐ │
│  │ java                             ▼       │ │
│  └──────────────────────────────────────────┘ │
│                                                │
│  Sua pergunta                                  │
│  ┌──────────────────────────────────────────┐ │
│  │ Como aplicar princípios SOLID?           │ │
│  │                                          │ │
│  └──────────────────────────────────────────┘ │
│                                                │
│  Palavras-chave (opcional)                     │
│  ┌──────────────────────────────────────────┐ │
│  │ SOLID design padrões                     │ │
│  └──────────────────────────────────────────┘ │
│  💡 Use termos específicos separados por     │
│     espaço (máx 5)                            │
│                                                │
│                    [  Enviar  ]                │
│                                                │
└────────────────────────────────────────────────┘
```

**Prós:** ✅ Usuário vê a funcionalidade  
**Contras:** ⚠️ Mais espaço na tela

---

## ✅ OPÇÃO 2: Campo Expansível (Avançado)

**Melhor para:** Manter interface limpa, mas com opções avançadas

### **Estado inicial (padrão):**
```
┌────────────────────────────────────────────────┐
│                                                │
│  Assunto                                       │
│  ┌──────────────────────────────────────────┐ │
│  │ java                             ▼       │ │
│  └──────────────────────────────────────────┘ │
│                                                │
│  Sua pergunta                                  │
│  ┌──────────────────────────────────────────┐ │
│  │ Como aplicar princípios SOLID?           │ │
│  │                                          │ │
│  └──────────────────────────────────────────┘ │
│                                                │
│  ⚙️ Busca avançada (opcional) ›             │  ← Clicável
│                                                │
│                    [  Enviar  ]                │
│                                                │
└────────────────────────────────────────────────┘
```

### **Estado expandido:**
```
┌────────────────────────────────────────────────┐
│                                                │
│  Assunto                                       │
│  ┌──────────────────────────────────────────┐ │
│  │ java                             ▼       │ │
│  └──────────────────────────────────────────┘ │
│                                                │
│  Sua pergunta                                  │
│  ┌──────────────────────────────────────────┐ │
│  │ Como aplicar princípios SOLID?           │ │
│  │                                          │ │
│  └──────────────────────────────────────────┘ │
│                                                │
│  ⚙️ Busca avançada (opcional) ∨             │  ← Expandido
│  ┌────────────────────────────────────────────┐ │
│  │                                            │ │
│  │  Palavras-chave para contexto:            │ │
│  │  ┌──────────────────────────────────────┐ │ │
│  │  │ SOLID design                         │ │ │
│  │  └──────────────────────────────────────┘ │ │
│  │  💡 Melhora a relevância da resposta     │ │
│  │                                            │ │
│  └────────────────────────────────────────────┘ │
│                                                │
│                    [  Enviar  ]                │
│                                                │
└────────────────────────────────────────────────┘
```

**Prós:** ✅ Interface limpa  
**Contras:** ⚠️ Funcionalidade "escondida"

---

## ✅ OPÇÃO 3: Sugestão Inteligente (Smart)

**Melhor para:** Máxima UX - sugere keywords automaticamente

### **Passo 1: Usuário digita**
```
┌────────────────────────────────────────────────┐
│                                                │
│  Sua pergunta                                  │
│  ┌──────────────────────────────────────────┐ │
│  │ Como aplicar SOLID em Java?_             │ │
│  └──────────────────────────────────────────┘ │
│                                                │
└────────────────────────────────────────────────┘
```

### **Passo 2: Front-end detecta palavras-chave**
```
┌────────────────────────────────────────────────┐
│                                                │
│  Sua pergunta                                  │
│  ┌──────────────────────────────────────────┐ │
│  │ Como aplicar SOLID em Java?              │ │
│  └──────────────────────────────────────────┘ │
│                                                │
│  ┌────────────────────────────────────────────┐ │
│  │ 💡 Detectamos palavras-chave relevantes:  │ │
│  │                                            │ │
│  │  [SOLID]  [Java]  [aplicar]               │ │  ← Chips
│  │                                            │ │
│  │  [✓ Usar para busca contextual]           │ │  ← Checkbox
│  └────────────────────────────────────────────┘ │
│                                                │
│                    [  Enviar  ]                │
│                                                │
└────────────────────────────────────────────────┘
```

**Prós:** ✅ UX excelente, automático  
**Contras:** ⚠️ Requer lógica no front-end

**Lógica de detecção (simples):**
```javascript
function suggestKeywords(question) {
  // Palavras com mais de 4 letras e maiúsculas
  const words = question.split(' ')
    .filter(w => w.length > 4 || /[A-Z]{2,}/.test(w));
  
  return words.slice(0, 5);
}

// Exemplo:
suggestKeywords('Como aplicar SOLID em Java?')
// Resultado: ['aplicar', 'SOLID', 'Java']
```

---

## ✅ OPÇÃO 4: Chips/Tags Editáveis

**Melhor para:** Controle visual das keywords

```
┌────────────────────────────────────────────────┐
│                                                │
│  Sua pergunta                                  │
│  ┌──────────────────────────────────────────┐ │
│  │ Como aplicar princípios SOLID?           │ │
│  └──────────────────────────────────────────┘ │
│                                                │
│  Palavras-chave (opcional):                    │
│  ┌──────────────────────────────────────────┐ │
│  │                                          │ │
│  │  [SOLID ×]  [design ×]  [padrões ×]  +  │ │  ← Chips
│  │                                          │ │
│  └──────────────────────────────────────────┘ │
│  💡 Clique no + para adicionar (máx 5)        │
│                                                │
│                    [  Enviar  ]                │
│                                                │
└────────────────────────────────────────────────┘
```

**Prós:** ✅ Visual limpo, fácil editar  
**Contras:** ⚠️ Mais código para implementar

---

## 🎨 CÓDIGO EXEMPLO (React)

### **Opção 1: Campo Simples**

```jsx
function ChatForm() {
  const [keywords, setKeywords] = useState('');

  return (
    <>
      <input
        type="text"
        value={keywords}
        onChange={(e) => setKeywords(e.target.value)}
        placeholder="Ex: SOLID design padrões"
        maxLength={100}
      />
      <small>💡 Use termos específicos separados por espaço (máx 5)</small>
    </>
  );
}
```

---

### **Opção 2: Campo Expansível**

```jsx
function ChatForm() {
  const [showAdvanced, setShowAdvanced] = useState(false);
  const [keywords, setKeywords] = useState('');

  return (
    <>
      <button
        type="button"
        onClick={() => setShowAdvanced(!showAdvanced)}
        className="advanced-toggle"
      >
        ⚙️ Busca avançada {showAdvanced ? '∨' : '›'}
      </button>

      {showAdvanced && (
        <div className="advanced-options">
          <label>Palavras-chave para contexto:</label>
          <input
            type="text"
            value={keywords}
            onChange={(e) => setKeywords(e.target.value)}
            placeholder="Ex: SOLID design"
          />
          <small>💡 Melhora a relevância da resposta</small>
        </div>
      )}
    </>
  );
}
```

---

### **Opção 3: Sugestão Inteligente**

```jsx
function ChatForm() {
  const [question, setQuestion] = useState('');
  const [suggestedKeywords, setSuggestedKeywords] = useState([]);
  const [useKeywords, setUseKeywords] = useState(false);

  const detectKeywords = (text) => {
    const words = text.split(' ')
      .filter(w => w.length > 4 || /[A-Z]{2,}/.test(w))
      .slice(0, 5);
    setSuggestedKeywords(words);
  };

  const handleQuestionChange = (e) => {
    const value = e.target.value;
    setQuestion(value);
    detectKeywords(value);
  };

  return (
    <>
      <textarea
        value={question}
        onChange={handleQuestionChange}
        placeholder="Sua pergunta..."
      />

      {suggestedKeywords.length > 0 && (
        <div className="keyword-suggestion">
          <p>💡 Detectamos palavras-chave relevantes:</p>
          <div className="chips">
            {suggestedKeywords.map(kw => (
              <span key={kw} className="chip">{kw}</span>
            ))}
          </div>
          <label>
            <input
              type="checkbox"
              checked={useKeywords}
              onChange={(e) => setUseKeywords(e.target.checked)}
            />
            Usar para busca contextual
          </label>
        </div>
      )}
    </>
  );
}
```

---

### **Opção 4: Chips/Tags**

```jsx
function ChatForm() {
  const [keywords, setKeywords] = useState([]);
  const [inputValue, setInputValue] = useState('');

  const addKeyword = () => {
    if (keywords.length < 5 && inputValue.trim()) {
      setKeywords([...keywords, inputValue.trim()]);
      setInputValue('');
    }
  };

  const removeKeyword = (index) => {
    setKeywords(keywords.filter((_, i) => i !== index));
  };

  return (
    <>
      <label>Palavras-chave (opcional):</label>
      <div className="keyword-input">
        {keywords.map((kw, i) => (
          <span key={i} className="chip">
            {kw}
            <button onClick={() => removeKeyword(i)}>×</button>
          </span>
        ))}
        
        {keywords.length < 5 && (
          <input
            type="text"
            value={inputValue}
            onChange={(e) => setInputValue(e.target.value)}
            onKeyPress={(e) => e.key === 'Enter' && addKeyword()}
            placeholder="+"
          />
        )}
      </div>
      <small>💡 Pressione Enter para adicionar (máx 5)</small>
    </>
  );
}
```

---

## 🎨 CSS (Exemplo)

```css
/* Campo de keywords */
.keyword-input {
  border: 1px solid #ddd;
  border-radius: 8px;
  padding: 8px;
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  align-items: center;
  min-height: 40px;
}

/* Chips/Tags */
.chip {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  padding: 4px 12px;
  background: #e3f2fd;
  color: #1976d2;
  border-radius: 16px;
  font-size: 14px;
}

.chip button {
  background: none;
  border: none;
  color: #1976d2;
  cursor: pointer;
  font-size: 18px;
  padding: 0;
  width: 20px;
  height: 20px;
}

/* Sugestão de keywords */
.keyword-suggestion {
  background: #f5f5f5;
  border-left: 4px solid #2196f3;
  padding: 12px;
  margin: 12px 0;
  border-radius: 4px;
}

.keyword-suggestion .chips {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  margin: 8px 0;
}

/* Opções avançadas */
.advanced-toggle {
  background: none;
  border: none;
  color: #1976d2;
  cursor: pointer;
  font-size: 14px;
  padding: 8px;
  text-align: left;
}

.advanced-options {
  background: #fafafa;
  border: 1px solid #e0e0e0;
  border-radius: 8px;
  padding: 16px;
  margin-top: 8px;
}
```

---

## 🎯 RECOMENDAÇÃO

**Comece com OPÇÃO 1** (campo simples) se:
- Quer implementação rápida (10 minutos)
- Quer funcionalidade sempre visível
- Front-end é simples

**Vá para OPÇÃO 2** (expansível) se:
- Quer interface limpa
- Keywords é funcionalidade avançada
- Usuários não vão usar sempre

**Implemente OPÇÃO 3** (smart) se:
- Quer melhor UX
- Pode investir mais tempo
- Quer impressionar usuários

**Use OPÇÃO 4** (chips) se:
- Quer visual moderno
- Controle visual é importante
- Tem tempo para implementar

---

## ✅ CHECKLIST DE IMPLEMENTAÇÃO

- [ ] Escolher opção de UI
- [ ] Adicionar campo ao formulário
- [ ] Validar máximo 5 keywords
- [ ] Adicionar hint/tooltip
- [ ] Testar com e sem keywords
- [ ] Ajustar CSS/design
- [ ] Testar responsividade mobile

---

**Criado em:** 2026-05-01  
**Recomendação:** Comece com Opção 1, evolua depois

