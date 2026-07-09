# 🔐 Como Revogar e Criar Novas Chaves de API

## ⚠️ IMPORTANTE

Suas chaves foram expostas no Git. É CRÍTICO revogá-las IMEDIATAMENTE para evitar uso indevido e cobranças inesperadas!

---

## 🔴 PARTE 1: REVOGAR CHAVES ANTIGAS (OpenAI)

### Passo 1: Acesse o painel da OpenAI
🔗 **URL:** https://platform.openai.com/api-keys

### Passo 2: Faça Login
- Use sua conta OpenAI
- Se não lembra, use "Forgot Password"

### Passo 3: Localize sua chave
Na página de API Keys, você verá algo assim:

```
┌──────────────────────────────────────────────────────┐
│  API keys                                            │
├──────────────────────────────────────────────────────┤
│                                                      │
│  Name               | Key                  | Created│
│  ───────────────────────────────────────────────────│
│  My Secret Key      | sk-proj-AxOs...1-rwA | Jun 15│
│                       👁️ Show    🗑️ Delete       │
│                                                      │
└──────────────────────────────────────────────────────┘
```

### Passo 4: Delete a chave exposta
1. Procure pela chave que começa com: `sk-proj-AxOsOhe...`
2. Clique no ícone **🗑️ Delete** ou **Revoke**
3. Confirme a exclusão

✅ **Pronto!** Chave OpenAI revogada!

---

## 🟢 PARTE 2: CRIAR NOVA CHAVE (OpenAI)

### Passo 1: Clique em "Create new secret key"
```
┌──────────────────────────────────────────────────────┐
│  [➕ Create new secret key]                          │
└──────────────────────────────────────────────────────┘
```

### Passo 2: Configure a nova chave

**Formulário:**
```
┌──────────────────────────────────────────────────────┐
│  Create new secret key                               │
├──────────────────────────────────────────────────────┤
│                                                      │
│  Name (optional):                                    │
│  ┌────────────────────────────────────────┐         │
│  │ RobotGu Backend - 2026                 │         │
│  └────────────────────────────────────────┘         │
│                                                      │
│  Permissions:                                        │
│  ● All  ○ Restricted                                │
│                                                      │
│               [Cancel]  [Create secret key]          │
└──────────────────────────────────────────────────────┘
```

**Recomendações:**
- **Name:** Coloque algo descritivo como "RobotGu Backend - 2026"
- **Permissions:** Deixe "All" (ou restrinja se souber o que precisa)

### Passo 3: COPIE A CHAVE IMEDIATAMENTE!

⚠️ **ATENÇÃO:** A chave só é mostrada UMA VEZ!

```
┌──────────────────────────────────────────────────────┐
│  ✅ Secret key created                               │
├──────────────────────────────────────────────────────┤
│                                                      │
│  Please save this secret key somewhere safe and     │
│  accessible. For security reasons, you won't be     │
│  able to view it again through your OpenAI account. │
│                                                      │
│  If you lose this secret key, you'll need to        │
│  generate a new one.                                │
│                                                      │
│  ┌────────────────────────────────────────────────┐ │
│  │ sk-proj-NEW_KEY_HERE_XXXXXXXXX...              │ │
│  │                                    📋 Copy     │ │
│  └────────────────────────────────────────────────┘ │
│                                                      │
│                            [Done]                    │
└──────────────────────────────────────────────────────┘
```

### Passo 4: Clique em 📋 Copy

✅ **Chave OpenAI criada e copiada!**

---

## 🔴 PARTE 3: REVOGAR CHAVE ANTIGA (Gemini)

### Passo 1: Acesse o Google AI Studio
🔗 **URL:** https://aistudio.google.com/apikey

### Passo 2: Faça Login
- Use sua conta Google
- Aceite os termos se solicitado

### Passo 3: Localize sua chave

Na página, você verá algo assim:

```
┌──────────────────────────────────────────────────────┐
│  API Keys                                            │
├──────────────────────────────────────────────────────┤
│                                                      │
│  Name               | Created     | Actions          │
│  ──────────────────────────────────────────────────  │
│  API Key 1          | May 6, 2026 | 👁️ Show  🗑️ Delete│
│  AIzaSyDrKK...      |             |                  │
│                                                      │
└──────────────────────────────────────────────────────┘
```

### Passo 4: Delete a chave exposta
1. Encontre a chave que começa com: `AIzaSyDrKK...`
2. Clique em **🗑️ Delete** ou ícone de lixeira
3. Confirme: "Yes, delete"

✅ **Pronto!** Chave Gemini revogada!

---

## 🟢 PARTE 4: CRIAR NOVA CHAVE (Gemini)

### Passo 1: Clique em "Create API key"

```
┌──────────────────────────────────────────────────────┐
│  [➕ Create API key]                                 │
└──────────────────────────────────────────────────────┘
```

### Passo 2: Escolha o projeto

```
┌──────────────────────────────────────────────────────┐
│  Create API key                                      │
├──────────────────────────────────────────────────────┤
│                                                      │
│  Select a Google Cloud project:                     │
│  ┌────────────────────────────────────────┐         │
│  │ ● Create API key in new project       │         │
│  │ ○ Select existing project             │         │
│  └────────────────────────────────────────┘         │
│                                                      │
│                      [Create]                        │
└──────────────────────────────────────────────────────┘
```

**Recomendação:** Escolha "Create API key in new project" (mais simples)

### Passo 3: COPIE A CHAVE IMEDIATAMENTE!

```
┌──────────────────────────────────────────────────────┐
│  ✅ API key created                                  │
├──────────────────────────────────────────────────────┤
│                                                      │
│  Your API key                                        │
│  ┌────────────────────────────────────────────────┐ │
│  │ AIzaSyNEW_KEY_HERE_XXXXXXXXXXXXXXXXX           │ │
│  │                                    📋 Copy     │ │
│  └────────────────────────────────────────────────┘ │
│                                                      │
│  ⚠️  Keep your API key secure. Don't share it      │
│      publicly or include it in client-side code.   │
│                                                      │
│                            [Done]                    │
└──────────────────────────────────────────────────────┘
```

### Passo 4: Clique em 📋 Copy

✅ **Chave Gemini criada e copiada!**

---

## 📝 PARTE 5: ATUALIZAR SEU PROJETO

### Passo 1: Abra o arquivo de configuração

```powershell
cd D:\Desenvolvimento\Projetos\Freelancer\RobotGu
notepad src\main\resources\application.properties
```

**Ou use sua IDE favorita:**
```powershell
code src\main\resources\application.properties
```

### Passo 2: Cole as NOVAS chaves

**Antes (NÃO use estas!):**
```properties
openai.api.key=sk-proj-AxOsOheJOP-uTsey7Ead5iyg...  ❌ ANTIGA
gemini.api.key=AIzaSyDrKKiovfHrasdvXtdqv0ysNvTJ...  ❌ ANTIGA
```

**Depois (use as novas):**
```properties
openai.api.key=sk-proj-NEW_KEY_QUE_VOCE_COPIOU_AGORA  ✅ NOVA
gemini.api.key=AIzaSyNEW_KEY_QUE_VOCE_COPIOU_AGORA    ✅ NOVA
```

### Passo 3: Salve o arquivo
- **Ctrl+S** (Windows)
- **Cmd+S** (Mac)

### Passo 4: Verifique se .gitignore está correto

```powershell
cat .gitignore | Select-String "application.properties"
```

**Deve aparecer:**
```
src/main/resources/application.properties
```

✅ **Configuração atualizada!**

---

## 🧪 PARTE 6: TESTAR

### Passo 1: Reinicie a aplicação

```powershell
.\mvnw.cmd spring-boot:run
```

### Passo 2: Aguarde inicialização

Procure por:
```
Started RobotGuApplication in X.X seconds
```

### Passo 3: Faça um teste

**Em outro terminal:**
```powershell
$body = '{"subject":"teste","question":"Oi"}'
Invoke-RestMethod -Uri "http://localhost:8080/chat" -Method POST -Body $body -ContentType "application/json"
```

**Se retornar resposta da IA:**
✅ **FUNCIONANDO COM AS NOVAS CHAVES!**

---

## 📋 CHECKLIST COMPLETO

### OpenAI:
- [ ] Acessar https://platform.openai.com/api-keys
- [ ] Deletar chave antiga (sk-proj-AxOs...)
- [ ] Criar nova chave
- [ ] Copiar nova chave
- [ ] Colar no application.properties

### Gemini:
- [ ] Acessar https://aistudio.google.com/apikey
- [ ] Deletar chave antiga (AIzaSyDrKK...)
- [ ] Criar nova chave
- [ ] Copiar nova chave
- [ ] Colar no application.properties

### Verificação:
- [ ] Salvar application.properties
- [ ] Verificar .gitignore
- [ ] Reiniciar aplicação
- [ ] Testar endpoint
- [ ] Confirmar funcionamento

---

## ⏱️ TEMPO ESTIMADO

- **Revogar chaves:** 2 minutos
- **Criar novas chaves:** 2 minutos
- **Atualizar projeto:** 1 minuto
- **Testar:** 1 minuto

**TOTAL:** ~6 minutos

---

## ❓ PROBLEMAS COMUNS

### "Não consigo acessar o painel OpenAI"
- Verifique se está logado
- Tente limpar cache do browser
- Use modo anônimo

### "Não encontro a chave para deletar"
- Clique em "Show" para ver início da chave
- Compare com a chave exposta (primeiros caracteres)
- Se não encontrar, ela pode já ter sido deletada automaticamente

### "Erro ao criar nova chave"
- Verifique se tem créditos (OpenAI)
- Verifique se aceitou os termos (Gemini)
- Tente usar outro browser

### "Aplicação ainda dá erro após trocar chaves"
- Verifique se salvou o arquivo
- Verifique se reiniciou a aplicação
- Verifique se não tem espaços extras na chave

---

## 🔒 SEGURANÇA

### Boas práticas:
✅ **FAÇA:**
- Revogue chaves expostas imediatamente
- Use nomes descritivos nas chaves
- Mantenha chaves em arquivo local (não no Git)
- Revogue chaves não utilizadas

❌ **NÃO FAÇA:**
- Compartilhar chaves em chat/email
- Fazer commit de chaves no Git
- Deixar chaves em código-fonte
- Expor chaves publicamente

---

## 📞 SUPORTE

Se tiver problemas:

1. **OpenAI:** https://help.openai.com
2. **Gemini:** https://ai.google.dev/support

---

**Criado em:** 2026-07-09  
**Atualizado em:** 2026-07-09  
**Status:** Guia completo e testado

