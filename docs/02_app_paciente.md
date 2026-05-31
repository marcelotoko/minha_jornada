# App do Paciente — Especificação Detalhada

---

## Visão Geral

O app do paciente é o coração do **Minha Jornada**. Seu objetivo principal é **capturar momentos emocionais com o mínimo de fricção possível**, preservando a autenticidade dos sentimentos antes que se dissipem.

---

## Fluxo de Onboarding

1. Download do app
2. Cadastro com e-mail ou número de telefone
3. Inserção do código de vínculo fornecido pelo terapeuta (ou uso sem terapeuta vinculado)
4. Breve tutorial interativo mostrando o registro rápido
5. Convite para instalar o widget na tela inicial

---

## Funcionalidades

### 1. ⚡ Registro Ultra-Rápido

**Objetivo:** Capturar um momento emocional em menos de 30 segundos.

**Modos de registro:**

| Modo | Descrição | Tempo estimado |
|------|-----------|----------------|
| 😊 Humor rápido | Toque num emoji/escala de humor | 2 segundos |
| 🎤 Voz | Gravação de áudio transcrita automaticamente | 10–30 segundos |
| ✍️ Texto | Campo livre de digitação | Variável |
| 🏷️ Gatilho | Seleção de gatilhos pré-cadastrados + intensidade | 5 segundos |

**Campos opcionais no registro:**
- Contexto (onde estava, o que estava fazendo)
- Tags personalizadas
- Intensidade emocional (escala 1–10)
- Múltiplas emoções simultâneas

**Fluxo padrão de registro:**
```
Abrir app / widget
    ↓
Tela de registro (sem navegação extra)
    ↓
Selecionar humor (obrigatório, 1 toque)
    ↓
Adicionar nota: voz, texto ou gatilho (opcional)
    ↓
SALVAR (1 toque)
    ↓
Confirmação visual + retorno à tela anterior
```

---

### 2. 📱 Widget e Notificações

**Widget na tela inicial:**
- Mostra humor atual (último registro)
- Botão de novo registro com 1 toque
- Botão de registro de voz direto do widget

**Notificações inteligentes:**
- Lembretes configuráveis (manhã, tarde, noite)
- Notificação contextual: "Como você está se sentindo agora?"
- Notificação de tarefa pendente enviada pelo terapeuta
- Notificação de resposta/comentário do terapeuta
- Frequência personalizável pelo paciente
- Opção de modo silencioso (ex: fins de semana)

---

### 3. 📖 Diário Pessoal

**Lista de registros:**
- Ordenados por data/hora
- Filtragem por tipo, humor, tags, período
- Busca textual

**Visualização de um registro:**
- Data, hora e contexto
- Humor com representação visual
- Conteúdo (texto transcrito do áudio ou digitado)
- Gatilhos associados
- Tags
- Status: privado / compartilhado com terapeuta

**Ações por registro:**
- Editar (apenas registros não compartilhados)
- Excluir
- Adicionar ao relatório para o terapeuta
- Marcar como favorito

---

### 4. ✅ Tarefas Terapêuticas

**Recebimento de tarefas:**
- Lista de tarefas enviadas pelo terapeuta
- Cada tarefa tem: título, descrição, prazo opcional, tipo

**Tipos de tarefa:**
- 📝 Texto livre (resposta escrita)
- ✅ Checklist (lista de itens a completar)
- 😊 Registro de humor em horários específicos
- 🧘 Exercício (descrição de prática + confirmação de realização)

**Resposta às tarefas:**
- Paciente responde diretamente na tarefa
- Resposta vai automaticamente para o relatório pendente de aprovação
- Paciente pode aprovar ou editar antes de enviar

---

### 5. 📊 Meus Insights (Autoconhecimento)

Esta é a seção mais poderosa do app — onde o paciente se descobre.

**Gráficos e visualizações:**

| Visualização | Descrição |
|-------------|-----------|
| 📈 Linha do humor | Evolução do humor ao longo do tempo (semana, mês, 3 meses) |
| 🌡️ Mapa de calor | Dias e horários com mais registros negativos/positivos |
| 🏷️ Nuvem de gatilhos | Gatilhos mais frequentes com intensidade |
| 🔄 Padrões semanais | Comparativo entre diferentes semanas |
| 🎯 Sequência de registros | Streak de dias consecutivos com registros |
| 📋 Resumo mensal | Highlights automáticos do mês |

**Insights automáticos (frases contextuais):**
- "Você tende a se sentir mais ansioso nas terças-feiras à tarde"
- "Seu humor melhorou 30% nas últimas 4 semanas"
- "Trabalho aparece como gatilho em 60% dos seus registros negativos"

---

### 6. 📤 Relatório para o Terapeuta

**Como funciona:**
1. Paciente seleciona registros individuais OU um período de tempo
2. App gera preview do relatório
3. Paciente revisa e pode remover itens
4. Paciente aprova e envia

**Conteúdo do relatório:**
- Registros selecionados (texto/áudio transcrito)
- Gráfico de humor do período
- Tarefas respondidas
- Resumo automático gerado pelo app

**Privacidade:**
- Nenhum conteúdo chega ao terapeuta sem aprovação explícita
- Paciente pode excluir itens antes de enviar
- Histórico de relatórios enviados visível ao paciente

---

### 7. 🔒 Privacidade e Segurança

- Acesso ao app protegido por PIN, biometria (Face ID / impressão digital)
- Dados criptografados no dispositivo (offline)
- Sincronização criptografada na nuvem
- Opção de backup local
- Exclusão de conta com remoção total dos dados

---

## Telas do App

```
🏠 Home
├── 📝 Novo Registro (tela principal)
├── 📖 Meu Diário
│   └── 📄 Detalhe do Registro
├── ✅ Minhas Tarefas
│   └── 📄 Detalhe da Tarefa
├── 📊 Meus Insights
├── 📤 Relatório para Terapeuta
└── ⚙️ Configurações
    ├── Perfil
    ├── Notificações
    ├── Privacidade e Segurança
    ├── Meu Terapeuta (vínculo)
    └── Aparência
```

---

## Comportamento Offline

| Ação | Offline | Online |
|------|---------|--------|
| Criar registro | ✅ Funciona | ✅ Funciona |
| Ver diário | ✅ Funciona | ✅ Funciona |
| Ver insights | ✅ (dados locais) | ✅ (dados completos) |
| Ver tarefas | ✅ (cache) | ✅ Funciona |
| Responder tarefas | ✅ (salva local) | ✅ Funciona |
| Enviar relatório | ❌ Aguarda conexão | ✅ Funciona |
| Sincronização | ❌ Pendente | ✅ Automática |

---

## Acessibilidade

- Suporte a tamanhos de fonte do sistema
- Alto contraste
- Compatibilidade com leitores de tela (VoiceOver / TalkBack)
- Haptic feedback em ações importantes
