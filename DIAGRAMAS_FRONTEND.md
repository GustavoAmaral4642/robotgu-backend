# 🎨 Diagramas Visuais - Seleção Manual de Contexto

**Para:** Frontend Team  
**Versão:** 2.0  
**Data:** 2026-07-09

---

## 🔄 FLUXO COMPLETO DE DADOS

```
┌─────────────────────────────────────────────────────────────────────────┐
│                          INTERFACE DO USUÁRIO                           │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  [Subject: java        ▼]                                              │
│                                                                         │
│  Modo de Contexto:                                                     │
│  ( ) Automático   (●) Manual                                           │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────┐    │
│  │ 📋 Selecione conversas para usar como contexto:               │    │
│  │                                                                │    │
│  │ [☑] #23 - O que é Singleton Pattern?                         │    │
│  │     "Singleton é um design pattern que garante..."            │    │
│  │     15/01/2026 | 450 caracteres                               │    │
│  │                                                                │    │
│  │ [☑] #45 - Como usar Builder Pattern?                         │    │
│  │     "Builder Pattern permite construir objetos..."            │    │
│  │     14/01/2026 | 532 caracteres                               │    │
│  │                                                                │    │
│  │ [☐] #67 - Diferença entre Abstract Factory...                │    │
│  │     "Abstract Factory cria famílias de objetos..."            │    │
│  │     13/01/2026 | 678 caracteres                               │    │
│  │                                                                │    │
│  │ Total selecionado: 2 conversas (982 caracteres)               │    │
│  └───────────────────────────────────────────────────────────────┘    │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────┐    │
│  │ 💬 Sua pergunta:                                               │    │
│  │ ┌───────────────────────────────────────────────────────────┐ │    │
│  │ │ Como combinar Singleton com Builder em um exemplo real?   │ │    │
│  │ └───────────────────────────────────────────────────────────┘ │    │
│  └───────────────────────────────────────────────────────────────┘    │
│                                                                         │
│  [Enviar Pergunta]                                                     │
│                                                                         │
└────────────────────────────────┬────────────────────────────────────────┘
                                 │
                                 │ 1. Modo alterado para "Manual"
                                 │    → GET /chat/history/java
                                 ▼
                    ┌────────────────────────┐
                    │   BACKEND API          │
                    │   (Spring Boot)        │
                    └────────┬───────────────┘
                             │
                             │ Response:
                             │ {
                             │   "subject": "java",
                             │   "total": 15,
                             │   "conversations": [...]
                             │ }
                             ▼
                    ┌────────────────────────┐
                    │   FRONTEND             │
                    │   Carrega lista        │
                    └────────────────────────┘
                             │
                             │ 2. Usuário seleciona IDs [23, 45]
                             │    → POST /chat
                             │    {
                             │      "subject": "java",
                             │      "question": "...",
                             │      "selectedConversationIds": [23, 45]
                             │    }
                             ▼
                    ┌────────────────────────┐
                    │   BACKEND API          │
                    │   Processa com         │
                    │   contexto manual      │
                    └────────┬───────────────┘
                             │
                             │ Response:
                             │ {
                             │   "id": 124,
                             │   "answer": "...",
                             │   "contextUsed": [
                             │     {"id": 23, "relevance": "manual"},
                             │     {"id": 45, "relevance": "manual"}
                             │   ]
                             │ }
                             ▼
                    ┌────────────────────────┐
                    │   FRONTEND             │
                    │   Exibe resposta       │
                    └────────────────────────┘
```

---

## 🏗️ ARQUITETURA DE COMPONENTES (React)

```
App
│
├── ChatPage
│   │
│   ├── SubjectSelector
│   │   └── <select> para escolher subject
│   │
│   ├── ContextModeSelector ⭐ NOVO
│   │   ├── Button: "Automático"
│   │   └── Button: "Manual"
│   │
│   ├── ManualContextSelector ⭐ NOVO (renderiza se modo = manual)
│   │   │
│   │   ├── ConversationList
│   │   │   ├── SearchFilter (opcional)
│   │   │   └── ConversationItem (múltiplos)
│   │   │       ├── Checkbox
│   │   │       ├── Question (título)
│   │   │       ├── AnswerPreview
│   │   │       └── Metadata (data, caracteres)
│   │   │
│   │   └── ContextSummary
│   │       ├── Total selecionado
│   │       └── Total de caracteres
│   │
│   ├── QuestionInput
│   │   └── <textarea> para pergunta
│   │
│   ├── SubmitButton
│   │   └── Envia para API
│   │
│   └── AnswerDisplay
│       ├── Question
│       ├── Answer
│       └── ContextUsed (badges) ⭐ ATUALIZADO
│
└── Hooks
    ├── useManualContext ⭐ NOVO
    ├── useChatAPI
    └── useConversationHistory ⭐ NOVO
```

---

## 📊 FLUXO DE ESTADOS (State Machine)

```
┌─────────────┐
│   INITIAL   │ (página carrega)
└──────┬──────┘
       │
       │ Usuário seleciona subject
       ▼
┌─────────────┐
│ SUBJECT_    │
│ SELECTED    │
└──────┬──────┘
       │
       ├─────────────────────┬─────────────────────┐
       │                     │                     │
       │ Clica "Auto"        │ Clica "Manual"      │
       ▼                     ▼                     │
┌─────────────┐       ┌─────────────┐             │
│ MODE_AUTO   │       │ LOADING_    │             │
│             │       │ HISTORY     │             │
│ (pronto     │       └──────┬──────┘             │
│  para       │              │                     │
│  digitar)   │              │ GET /chat/history   │
│             │              ▼                     │
│             │       ┌─────────────┐             │
│             │       │ MODE_MANUAL │             │
│             │       │             │             │
│             │       │ (mostra     │             │
│             │       │  lista de   │             │
│             │       │  conversas) │             │
│             │       └──────┬──────┘             │
│             │              │                     │
│             │              │ Usuário seleciona  │
│             │              │ conversas          │
└──────┬──────┘              ▼                     │
       │              ┌─────────────┐             │
       │              │ SELECTED_   │             │
       │              │ ITEMS       │             │
       │              └──────┬──────┘             │
       │                     │                     │
       │                     │                     │
       ├─────────────────────┴─────────────────────┤
       │ Usuário digita pergunta e clica "Enviar" │
       ▼                                           │
┌─────────────┐                                   │
│ SUBMITTING  │                                   │
│ (loading)   │                                   │
└──────┬──────┘                                   │
       │                                           │
       │ POST /chat                                │
       │ (com ou sem selectedConversationIds)      │
       ▼                                           │
┌─────────────┐                                   │
│ SUCCESS     │                                   │
│             │                                   │
│ (mostra     │                                   │
│  resposta)  │                                   │
└──────┬──────┘                                   │
       │                                           │
       │ Nova pergunta ou volta ao início          │
       └───────────────────────────────────────────┘
```

---

## 🎯 HIERARQUIA DE PRIORIDADE DE CONTEXTO

```
                    ┌─────────────────────┐
                    │ Nova Pergunta       │
                    │ chega no backend    │
                    └──────────┬──────────┘
                               │
                               ▼
                    ┌─────────────────────┐
                    │ useGlobalContext    │
           ┌────────│ = true?             │
           │        └──────────┬──────────┘
           │                   │
         SIM                  NÃO
           │                   │
           ▼                   ▼
    ┌─────────────┐   ┌─────────────────────┐
    │ USA         │   │ selectedConversation│
    │ CONTEXTO    │   │ Ids fornecido?      │⭐
    │ GLOBAL      │   └──────────┬──────────┘
    │             │              │
    │ (ignora     │      ┌───────┴───────┐
    │  todo       │     SIM              NÃO
    │  resto)     │      │                │
    └─────────────┘      ▼                ▼
                  ┌─────────────┐  ┌─────────────┐
                  │ USA         │  │ keywords    │
                  │ SELEÇÃO     │  │ fornecido?  │
                  │ MANUAL      │  └──────┬──────┘
                  │             │         │
                  │ (busca      │   ┌─────┴─────┐
                  │  pelos IDs) │  SIM          NÃO
                  └─────────────┘   │            │
                                    ▼            ▼
                             ┌─────────────┐ ┌─────────────┐
                             │ USA         │ │ USA         │
                             │ BUSCA POR   │ │ BUSCA       │
                             │ KEYWORDS    │ │ AUTOMÁTICA  │
                             │             │ │             │
                             │ (busca      │ │ (últimas 5  │
                             │  inteligente)│ │  do subject)│
                             └─────────────┘ └─────────────┘
```

---

## 🗂️ ESTRUTURA DE DADOS

### Request: POST /chat (Modo Manual)
```javascript
{
  subject: String,              // "java"
  question: String,             // "Como usar?"
  keywords: String?,            // null (ignorado se tem selectedIds)
  selectedConversationIds: [    // ⭐ NOVO
    Long,                       // 23
    Long,                       // 45
    Long                        // 67
  ]
}
```

### Response: GET /chat/history/{subject}
```javascript
{
  subject: String,              // "java"
  total: Integer,               // 15
  conversations: [              // Array ordenado por data DESC
    {
      id: Long,                 // 23
      question: String,         // "O que é Singleton?"
      answerPreview: String,    // "Singleton é um..."
      createdAt: DateTime,      // "2026-01-15T10:30:00"
      characterCount: Integer   // 450
    },
    {...},
    {...}
  ]
}
```

### Response: POST /chat (com contexto)
```javascript
{
  id: Long,                     // 124 (novo)
  subject: String,              // "java"
  question: String,             // "Como usar?"
  answer: String,               // "Resposta da IA..."
  createdAt: DateTime,          // "2026-07-09T14:30:00"
  contextUsed: [                // ⭐ Mostra quais foram usadas
    {
      id: Long,                 // 23
      question: String,         // "O que é Singleton?"
      relevance: String         // "manual" | "keyword" | "auto"
    },
    {...}
  ]
}
```

---

## 🎨 WIREFRAME DETALHADO

```
┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
┃ RobotGu - Chat com Memória                                        ┃
┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛

┌────────────────────────────────────────────────────────────────────┐
│ Subject: [java              ▼]                                    │
└────────────────────────────────────────────────────────────────────┘

┌────────────────────────────────────────────────────────────────────┐
│ Modo de Contexto:                                                 │
│                                                                    │
│  ┌──────────────┐  ┌──────────────┐                              │
│  │ 🤖 Automático │  │ 👤 Manual    │ ← Active                    │
│  └──────────────┘  └──────────────┘                              │
│                                                                    │
│  💡 Escolha manualmente quais conversas usar como contexto        │
└────────────────────────────────────────────────────────────────────┘

┌────────────────────────────────────────────────────────────────────┐
│ 📋 Histórico de Conversas (15 disponíveis)                        │
│                                                                    │
│  🔍 [Buscar por palavra-chave...                  ] [Buscar]      │
│                                                                    │
│  ┌──────────────────────────────────────────────────────────────┐ │
│  │ ☑  #23 · O que é Singleton Pattern e quando usar?          │ │
│  │     "Singleton é um design pattern criacional que garante..." │
│  │     📅 15/01/2026 14:30 │ 📏 450 caracteres                  │ │
│  │     [Ver completo ▼]                                         │ │
│  └──────────────────────────────────────────────────────────────┘ │
│                                                                    │
│  ┌──────────────────────────────────────────────────────────────┐ │
│  │ ☑  #45 · Como implementar Builder Pattern em Java?         │ │
│  │     "Builder Pattern é usado para construir objetos complexos"│
│  │     📅 14/01/2026 10:15 │ 📏 532 caracteres                  │ │
│  │     [Ver completo ▼]                                         │ │
│  └──────────────────────────────────────────────────────────────┘ │
│                                                                    │
│  ┌──────────────────────────────────────────────────────────────┐ │
│  │ ☐  #67 · Diferença entre Factory Method e Abstract Factory?│ │
│  │     "Factory Method define uma interface para criar objetos..." │
│  │     📅 13/01/2026 09:45 │ 📏 678 caracteres                  │ │
│  │     [Ver completo ▼]                                         │ │
│  └──────────────────────────────────────────────────────────────┘ │
│                                                                    │
│  ┌──────────────────────────────────────────────────────────────┐ │
│  │ ☐  #89 · Como usar Observer Pattern com eventos?           │ │
│  │     "Observer Pattern estabelece uma dependência um-para-muitos"│
│  │     📅 12/01/2026 16:20 │ 📏 645 caracteres                  │ │
│  │     [Ver completo ▼]                                         │ │
│  └──────────────────────────────────────────────────────────────┘ │
│                                                                    │
│  ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━  │
│                                                                    │
│  📊 Resumo da Seleção:                                            │
│     ✓ 2 conversas selecionadas                                   │
│     📏 982 caracteres (de 2000 max)                               │
│     [Limpar seleção]                                              │
│                                                                    │
└────────────────────────────────────────────────────────────────────┘

┌────────────────────────────────────────────────────────────────────┐
│ 💬 Sua Pergunta:                                                   │
│  ┌──────────────────────────────────────────────────────────────┐ │
│  │ Como posso combinar Singleton com Builder Pattern em um      │ │
│  │ exemplo prático de configuração de aplicação?                │ │
│  │                                                               │ │
│  └──────────────────────────────────────────────────────────────┘ │
│                                              [Limpar] [📤 Enviar] │
└────────────────────────────────────────────────────────────────────┘

┌────────────────────────────────────────────────────────────────────┐
│ 🤖 Resposta:                                                       │
│                                                                    │
│  Baseado nas conversas selecionadas sobre Singleton (#23) e       │
│  Builder (#45), aqui está um exemplo prático...                   │
│                                                                    │
│  [Resposta completa aqui]                                         │
│                                                                    │
│  ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━  │
│  📚 Contexto usado:                                               │
│  [👤 #23] [👤 #45]                                                │
│                                                                    │
└────────────────────────────────────────────────────────────────────┘
```

---

## 🔧 COMPONENTES CSS (Sugestão de Classes)

```css
/* Seletor de Modo */
.context-mode-selector {
  display: flex;
  gap: 1rem;
  margin-bottom: 1rem;
}

.mode-button {
  padding: 0.5rem 1rem;
  border: 2px solid #ddd;
  background: white;
  cursor: pointer;
}

.mode-button.active {
  border-color: #007bff;
  background: #007bff;
  color: white;
}

/* Lista de Conversas */
.conversation-list {
  max-height: 400px;
  overflow-y: auto;
  border: 1px solid #ddd;
  padding: 1rem;
  border-radius: 8px;
}

.conversation-item {
  display: flex;
  gap: 1rem;
  padding: 1rem;
  border: 1px solid #eee;
  border-radius: 4px;
  margin-bottom: 0.5rem;
  cursor: pointer;
  transition: background 0.2s;
}

.conversation-item:hover {
  background: #f8f9fa;
}

.conversation-item.selected {
  border-color: #007bff;
  background: #e7f3ff;
}

.conversation-checkbox {
  flex-shrink: 0;
}

.conversation-content {
  flex-grow: 1;
}

.conversation-question {
  font-weight: bold;
  margin-bottom: 0.5rem;
  color: #333;
}

.conversation-preview {
  color: #666;
  font-size: 0.9rem;
  margin-bottom: 0.5rem;
  font-style: italic;
}

.conversation-metadata {
  font-size: 0.8rem;
  color: #999;
}

/* Resumo da Seleção */
.context-summary {
  background: #f8f9fa;
  padding: 1rem;
  border-radius: 4px;
  margin-top: 1rem;
}

.summary-stat {
  margin-bottom: 0.5rem;
}

.summary-stat.warning {
  color: #ff6b6b;
  font-weight: bold;
}

/* Loading States */
.loading-spinner {
  display: inline-block;
  width: 20px;
  height: 20px;
  border: 2px solid #f3f3f3;
  border-top: 2px solid #007bff;
  border-radius: 50%;
  animation: spin 1s linear infinite;
}

@keyframes spin {
  0% { transform: rotate(0deg); }
  100% { transform: rotate(360deg); }
}
```

---

## 📱 RESPONSIVIDADE

```
Mobile (< 768px):
┌──────────────┐
│ Subject  [▼] │
├──────────────┤
│ [Auto] [Man] │
├──────────────┤
│ Lista (stack)│
│ ☑ Conv 1     │
│ ☑ Conv 2     │
│ ☐ Conv 3     │
├──────────────┤
│ Pergunta     │
│ [Enviar]     │
└──────────────┘

Tablet (768px - 1024px):
┌────────────────────────────┐
│ Subject [▼] [Auto] [Manual]│
├────────────────────────────┤
│ Lista 2 cols               │
│ ☑ Conv 1    ☑ Conv 2      │
│ ☐ Conv 3    ☐ Conv 4      │
├────────────────────────────┤
│ Pergunta + Enviar          │
└────────────────────────────┘

Desktop (> 1024px):
┌─────────────────────────────────────┐
│ Subject [▼] [Auto] [Manual]         │
├────────────────┬────────────────────┤
│ Lista          │ Preview/Details    │
│ ☑ Conv 1       │ Resposta completa │
│ ☑ Conv 2       │ da conversa       │
│ ☐ Conv 3       │ selecionada       │
├────────────────┴────────────────────┤
│ Pergunta + Enviar                   │
└─────────────────────────────────────┘
```

---

## ✅ ACCEPTANCE CRITERIA

### Como Usuário, eu quero:

1. **Ver opção de modo manual**
   - ✅ Toggle visível entre "Automático" e "Manual"
   - ✅ Estado visual claro (qual está ativo)

2. **Ver lista de conversas anteriores**
   - ✅ Carrega ao selecionar modo manual
   - ✅ Mostra pergunta, preview, data, tamanho
   - ✅ Ordenadas por data (mais recente primeiro)

3. **Selecionar múltiplas conversas**
   - ✅ Checkboxes funcionais
   - ✅ Destaque visual das selecionadas
   - ✅ Contador de selecionadas

4. **Ver resumo da seleção**
   - ✅ Número de conversas selecionadas
   - ✅ Total de caracteres
   - ✅ Alerta se exceder limite

5. **Enviar pergunta com contexto manual**
   - ✅ Botão "Enviar" ativo
   - ✅ Loading state durante envio
   - ✅ Resposta usa contexto selecionado

6. **Ver qual contexto foi usado**
   - ✅ Badge/tag indicando "manual"
   - ✅ Lista de IDs usados
   - ✅ Diferenciação visual (auto vs manual)

---

## 🎯 MÉTRICAS DE SUCESSO

- ✅ Tempo de implementação: < 5 horas
- ✅ Performance: Lista com 100+ items sem lag
- ✅ UX: Menos de 3 cliques para selecionar e enviar
- ✅ Acessibilidade: Navegável por teclado
- ✅ Responsividade: Funciona em mobile, tablet, desktop
- ✅ Testes: 100% cobertura dos fluxos principais

---

**Documentação Completa:** ✅  
**Pronto para Implementação:** ✅  
**Data:** 2026-07-09

