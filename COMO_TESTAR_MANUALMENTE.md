# 🚀 COMO EXECUTAR OS TESTES MANUALMENTE

## ⚠️ PROBLEMA IDENTIFICADO

Os scripts de teste estão travando porque a aplicação pode não estar rodando ou demora para iniciar.

---

## ✅ SOLUÇÃO: Execute manualmente em 2 passos

### **PASSO 1: Inicie a aplicação** (Terminal 1)

```powershell
cd D:\Desenvolvimento\Projetos\Freelancer\RobotGu
.\mvnw.cmd spring-boot:run
```

**Aguarde até ver:**
```
Started RobotGuApplication in X.X seconds
```

---

### **PASSO 2: Execute os testes** (Terminal 2 - NOVO terminal!)

Abra um NOVO terminal Powershell e execute:

```powershell
cd D:\Desenvolvimento\Projetos\Freelancer\RobotGu
.\test-simples.ps1
```

---

## 🧪 TESTE MANUAL (sem script)

Se os scripts não funcionarem, teste diretamente:

### **Teste 1: COM keywords**
```powershell
$body = '{"subject":"java","question":"Como aplicar?","keywords":"SOLID design"}'

Invoke-RestMethod -Uri "http://localhost:8080/chat" `
    -Method POST `
    -Body $body `
    -ContentType "application/json"
```

### **Teste 2: SEM keywords**
```powershell
$body = '{"subject":"python","question":"O que e list comprehension?"}'

Invoke-RestMethod -Uri "http://localhost:8080/chat" `
    -Method POST `
    -Body $body `
    -ContentType "application/json"
```

---

## 🔍 VERIFICAR SE APLICAÇÃO ESTÁ RODANDO

Execute em um terminal:
```powershell
Invoke-RestMethod -Uri "http://localhost:8080/chat/subjects"
```

**Se retornar erro:** Aplicação NÃO está rodando - execute PASSO 1 primeiro  
**Se retornar lista:** Aplicação está rodando ✅ - pode fazer os testes

---

## 📊 O QUE VERIFICAR NOS LOGS

Quando você fizer um teste COM keywords, procure esta linha no terminal da aplicação:

```
INFO : Busca inteligente com keywords fornecidas: [SOLID, design] → X memórias encontradas
```

Quando fizer teste SEM keywords:

```
INFO : Busca normal (sem keywords): X memórias encontradas
```

---

## 🎯 RESUMO

1. **Terminal 1:** `.\mvnw.cmd spring-boot:run` (deixe rodando)
2. **Terminal 2:** Execute os testes
3. **Verifique logs** no Terminal 1

---

## ❓ PROBLEMAS COMUNS

### **Problema: "Conexão recusada"**
- **Causa:** Aplicação não está rodando
- **Solução:** Execute PASSO 1 e aguarde até aparecer "Started RobotGuApplication"

### **Problema: "Timeout"**
- **Causa:** Aplicação está demorando para responder
- **Solução:** Aguarde mais tempo ou use menos memórias (banco grande)

### **Problema: Script trava**
- **Causa:** Aplicação não está respondendo
- **Solução:** Use os comandos manuais acima (sem script)

---

**Criado em:** 2026-05-01  
**Status:** Testes prontos - execute manualmente conforme instruções acima

