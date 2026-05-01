# 🔧 DEBUG 503 - PASSO A PASSO

## ✅ **MUDANÇAS APLICADAS**

1. ✅ Timeout aumentado: 30s → **60s**
2. ✅ Logs detalhados de erro adicionados
3. ✅ Log de tamanho do payload
4. ✅ Script de diagnóstico criado

---

## 🚀 **EXECUTE AGORA (PASSO A PASSO)**

### **Passo 1: Diagnóstico da API Gemini**

```powershell
.\diagnostico-gemini.ps1
```

**O que vai testar:**
- ✅ Chave API válida?
- ✅ Requisição simples funciona?
- ✅ Prompt médio funciona?
- ✅ Status da quota

**Se TODOS passarem** → Problema no código Spring  
**Se ALGUM falhar** → Problema na API/Chave/Quota

---

### **Passo 2: Iniciar aplicação com logs**

```powershell
# Parar qualquer instância antiga
Stop-Process -Name "java" -Force

# Iniciar aplicação
cd D:\Desenvolvimento\Projetos\Freelancer\RobotGu
.\mvnw.cmd spring-boot:run
```

**Aguarde aparecer:**
```
Started RobotGuApplication in X seconds
```

---

### **Passo 3: Fazer POST e OBSERVAR LOGS**

**Em OUTRA janela PowerShell:**

```powershell
$body = '{"subject":"teste","question":"olá"}'
Invoke-RestMethod -Uri "http://localhost:8080/chat" `
    -Method POST `
    -Body $body `
    -ContentType "application/json" `
    -TimeoutSec 90
```

---

## 📋 **LOGS QUE VOCÊ VAI VER**

### **✅ SUCESSO:**
```
Recebendo pergunta sobre 'teste': olá...
Memórias encontradas: 0
Tamanho do prompt: 245 caracteres (contexto: 0 chars, pergunta: 4 chars)
Chamando IA...
URL Gemini: https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=***
Enviando requisição para Gemini... Payload size: 89 bytes
Gemini API respondeu em 1234ms
Resposta recebida da IA.
Memória salva com sucesso
```

### **❌ ERRO 503:**
```
Chamando IA...
URL Gemini: ...
Enviando requisição para Gemini... Payload size: XXX bytes
Erro ao chamar Gemini API: 503 Service Unavailable
Classe do erro: org.springframework.web.client.HttpServerErrorException$ServiceUnavailable
Causa raiz: ...
```

---

## 🔍 **POSSÍVEIS CAUSAS DO 503**

### **1. Quota excedida (429 disfarçado de 503)**
```
Causa raiz: insufficient_quota
```
**Solução:** Aguarde 1 minuto ou gere nova chave

### **2. Timeout real (> 60s)**
```
Causa raiz: Read timed out
```
**Solução:** Reduza mais o contexto (limit(1) ao invés de 3)

### **3. Modelo indisponível temporariamente**
```
Causa raiz: model temporarily unavailable
```
**Solução:** Tente outro modelo (gemini-flash-latest)

### **4. Payload muito grande**
```
Tamanho do prompt: 50000 caracteres...
```
**Solução:** Prompt > 30k = problema! Reduza limite de memórias

---

## 🛠️ **AJUSTES RÁPIDOS**

### **Se prompt > 30k caracteres:**

**ChatController.java linha 56:**
```java
// De:
.limit(3)

// Para:
.limit(1)  // Só 1 memória
```

### **Se timeout mesmo com 60s:**

**application.properties - adicione:**
```properties
# Trocar para modelo mais leve
gemini.model=gemini-flash-latest
```

### **Se quota excedida:**

1. Gere nova chave: https://aistudio.google.com/apikey
2. Delete a antiga
3. Atualize `application.properties`

---

## 📊 **CHECKLIST DE DEBUG**

```
[ ] Executei .\diagnostico-gemini.ps1
[ ] Todos os testes do diagnóstico passaram
[ ] Parei aplicações antigas (Stop-Process)
[ ] Iniciei aplicação nova
[ ] Vi "Started RobotGuApplication"
[ ] Fiz POST em OUTRA janela PowerShell
[ ] Vi logs detalhados no console
[ ] Copiei mensagem de erro completa (se houver)
```

---

## 🎯 **PRÓXIMOS PASSOS**

**Execute nesta ordem:**

1. **`.\diagnostico-gemini.ps1`** ← COMECE AQUI!
2. **Veja resultado** (tudo passou? falhou algo?)
3. **Me avise** o que aconteceu

**Com base no resultado do diagnóstico, vou saber:**
- Se é problema na API (chave/quota)
- Se é problema no código (timeout/payload)
- Qual a solução exata

---

## ✅ **RESUMO DAS MELHORIAS**

| Item | Antes | Depois |
|------|-------|--------|
| Timeout | 30s | 60s ✅ |
| Logs de erro | Básicos | Detalhados ✅ |
| Log de payload | Não tinha | Adicionado ✅ |
| Diagnóstico | Manual | Script automatizado ✅ |

---

**EXECUTE: `.\diagnostico-gemini.ps1` E ME MOSTRE O RESULTADO!** 🔍

