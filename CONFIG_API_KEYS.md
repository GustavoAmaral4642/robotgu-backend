# 🔐 Configuração das Chaves de API

## ⚠️ IMPORTANTE

O arquivo `application.properties` **NÃO** está no Git por segurança (contém chaves de API).

---

## 🚀 Como Configurar (Primeira Vez)

### 1. Copie o template
```bash
cd src/main/resources
cp application.properties.example application.properties
```

### 2. Edite o arquivo `application.properties`

Substitua os placeholders pelas suas chaves reais:

```properties
# OpenAI (PAGO - opcional)
openai.api.key=sk-proj-XXXXXXXX  # Sua chave real aqui

# Gemini (GRATUITO - recomendado)
gemini.api.key=AIzaSyXXXXXXXX  # Sua chave real aqui
```

### 3. Escolha o provider

```properties
# Use gemini (gratuito) ou openai (pago)
ai.provider=gemini
```

---

## 🔑 Como Obter as Chaves

### OpenAI (PAGO)
1. Acesse: https://platform.openai.com/api-keys
2. Faça login
3. Clique em "Create new secret key"
4. Copie e cole no `application.properties`

### Gemini (GRATUITO) ✅ Recomendado
1. Acesse: https://aistudio.google.com/apikey
2. Faça login com Google
3. Clique em "Create API key"
4. Copie e cole no `application.properties`

**Quota:** 1500 requisições/dia (grátis)

---

## ✅ Verificar Configuração

Execute a aplicação:
```bash
./mvnw spring-boot:run
```

Se aparecer:
```
Started RobotGuApplication in X.X seconds
```

✅ Tudo certo!

---

## 🚫 NUNCA Faça

- ❌ **NUNCA** faça commit do `application.properties` com chaves reais
- ❌ **NUNCA** compartilhe suas chaves em chat/email/Slack
- ❌ **NUNCA** exponha as chaves publicamente

---

## 🔄 Se Acidentalmente Expôs a Chave

1. **Revogue imediatamente** a chave no site do provider
2. Gere uma **nova chave**
3. Atualize o `application.properties`

---

## 📝 Arquivo no .gitignore

O `.gitignore` já está configurado para **NÃO** rastrear:
```
src/main/resources/application.properties
```

✅ Suas chaves estão seguras!

