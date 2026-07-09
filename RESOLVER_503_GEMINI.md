# 🔧 RESOLVER ERRO 503 - Chave Gemini Inválida

**Data:** 2026-05-06  
**Problema:** Erro 503 Service Unavailable  
**Causa:** Chave Gemini retornou 403 Proibido (expirada/revogada)

---

## ✅ SOLUÇÃO (2 minutos)

### **1. Gere uma NOVA chave do Gemini**

Acesse: **https://aistudio.google.com/apikey**

**Passos:**
1. Faça login com sua conta Google
2. Clique em **"Create API key"**
3. Escolha **"Create API key in new project"**
4. **COPIE** a chave gerada (começa com `AIza...`)

---

### **2. Cole a nova chave no projeto**

Abra: `src/main/resources/application.properties`

Encontre esta linha:
```properties
gemini.api.key=COLE_SUA_NOVA_CHAVE_AQUI
```

Substitua por:
```properties
gemini.api.key=AIzaSua_Nova_Chave_Aqui
```

---

### **3. Reinicie a aplicação**

```powershell
# Se estiver rodando, pressione Ctrl+C primeiro
.\mvnw.cmd spring-boot:run
```

---

### **4. Teste**

```powershell
# Teste rápido
$body = '{"subject":"teste","question":"Ola"}' 
Invoke-RestMethod -Uri "http://localhost:8080/chat" -Method POST -Body $body -ContentType "application/json"
```

Se retornar uma resposta com texto → **FUNCIONOU!** ✅

---

## 🔍 VERIFICAR SE A CHAVE ESTÁ VÁLIDA

Teste DIRETO na API do Gemini (antes de usar no projeto):

```powershell
$body = '{"contents":[{"parts":[{"text":"Teste"}]}]}'
$key = "SUA_CHAVE_AQUI"
Invoke-RestMethod -Uri "https://generativelanguage.googleapis.com/v1beta/models/gemini-flash-latest:generateContent?key=$key" -Method POST -Body $body -ContentType "application/json"
```

**Resultados:**
- ✅ **Retorna JSON com resposta** → Chave válida!
- ❌ **Erro 403** → Chave inválida, gere outra
- ❌ **Erro 429** → Quota excedida, aguarde ou gere nova chave

---

## 📊 POR QUE ACONTECEU?

Chaves do Gemini podem expirar por:
1. **Revogação manual** (você deletou no console)
2. **Inatividade prolongada** (mais de 90 dias sem uso)
3. **Violação de termos** (uso suspeito/abuso)
4. **Projeto deletado** (projeto Google Cloud foi removido)

---

## 🔄 ALTERNATIVA: Usar OpenAI

Se preferir, pode trocar para OpenAI:

**application.properties:**
```properties
ai.provider=openai
openai.api.key=sk-proj-SUA_CHAVE_OPENAI
```

⚠️ OpenAI é **PAGO** (cobra por token usado)

---

## ⚠️ QUOTA DO GEMINI (FREE)

Limites do plano gratuito:
- **15 requests/minuto**
- **1.500 requests/dia**

Se você fez muitas requests hoje:
- Aguarde até amanhã (quota reseta às 00:00 UTC)
- OU gere uma nova chave em outro projeto Google

---

## ✅ CHECKLIST

- [ ] Gerei nova chave em https://aistudio.google.com/apikey
- [ ] Copiei a chave completa (AIza...)
- [ ] Colei no application.properties
- [ ] Salvei o arquivo
- [ ] Reiniciei a aplicação
- [ ] Testei com request POST /chat
- [ ] Funcionou! 🎉

---

## 📞 SUPORTE

Se o problema persistir:
1. Verifique se a chave está completa (sem espaços)
2. Teste direto na API (comando acima)
3. Verifique logs da aplicação
4. Tente gerar chave em OUTRO projeto Google

---

**Criado em:** 2026-05-06  
**Tempo estimado:** 2 minutos  
**Dificuldade:** Fácil ✅

