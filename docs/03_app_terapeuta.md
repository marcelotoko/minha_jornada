# App do Terapeuta — Especificação Detalhada

---

## Visão Geral

O app do terapeuta é o painel de acompanhamento profissional. Seu objetivo é dar ao terapeuta **visibilidade da jornada emocional do paciente entre as sessões**, permitindo uma condução mais informada e personalizada do processo terapêutico.

---

## Fluxo de Onboarding

1. Download do app
2. Cadastro profissional (nome, CRP/registro profissional, especialidade)
3. Verificação de e-mail
4. Geração do código de vínculo para compartilhar com pacientes
5. Tour pelas funcionalidades principais

---

## Funcionalidades

### 1. 👥 Painel de Pacientes

**Lista de pacientes:**
- Nome, foto (opcional), data do último registro
- Indicador visual de atividade recente
- Badge de relatório pendente de leitura
- Badge de tarefa respondida
- Indicador de alerta (registro preocupante)
- Ordenação por: último registro, nome, alertas pendentes

**Busca e filtros:**
- Busca por nome
- Filtro por status (ativo, inativo, com alertas)

---

### 2. 📋 Perfil do Paciente

Ao selecionar um paciente, o terapeuta acessa:

**Resumo do paciente:**
- Humor médio dos últimos 7 e 30 dias
- Frequência de registros
- Gatilhos mais recorrentes
- Última tarefa respondida
- Relatórios recebidos

**Abas do perfil:**
- 📊 **Insights** — gráficos e padrões do paciente
- 📤 **Relatórios** — relatórios enviados pelo paciente
- ✅ **Tarefas** — tarefas enviadas e status de resposta
- 📝 **Notas** — anotações privadas do terapeuta sobre o paciente

---

### 3. 📊 Insights do Paciente

**Visualizações disponíveis:**

| Visualização | Descrição |
|-------------|-----------|
| 📈 Linha do humor | Evolução ao longo do tempo |
| 🌡️ Mapa de calor | Dias/horários de maior intensidade emocional |
| 🏷️ Gatilhos frequentes | Ranking dos gatilhos mais registrados |
| 📋 Hábitos | Evolução de sono, alimentação, exercícios |
| 🔄 Comparativo de períodos | Antes e depois de intervenções |
| ⚡ Eventos críticos | Registros de alta intensidade emocional |

**Filtros de período:**
- Última semana
- Último mês
- Últimos 3 meses
- Período personalizado
- Desde o início do acompanhamento

---

### 4. 📤 Relatórios Recebidos

**Lista de relatórios:**
- Data de envio
- Período coberto
- Status: novo / lido / comentado
- Resumo automático gerado pelo app

**Visualização de relatório:**
- Gráfico de humor do período
- Registros enviados pelo paciente (texto/áudio transcrito)
- Tarefas respondidas incluídas no relatório
- Campo para comentários do terapeuta

**Ações do terapeuta no relatório:**
- Marcar como lido
- Adicionar comentário geral ao relatório
- Comentar registros específicos
- Marcar itens para discutir na sessão
- Exportar relatório (PDF) para prontuário

---

### 5. ✅ Gestão de Tarefas

**Criação de tarefa:**
- Título e descrição detalhada
- Tipo: texto livre, checklist, registro de humor, exercício
- Prazo (opcional)
- Associar a técnica terapêutica (TCC, ACT, Mindfulness, etc.)

**Tipos de tarefa detalhados:**

| Tipo | Descrição | Exemplo |
|------|-----------|---------|
| 📝 Texto livre | Paciente responde com texto ou áudio | "Descreva uma situação que te deixou ansioso esta semana" |
| ✅ Checklist | Lista de itens a completar | "Pratique respiração 3x por dia" |
| 😊 Monitoramento | Registrar humor em horários fixos | "Registre seu humor ao acordar e antes de dormir" |
| 🧘 Exercício | Prática + confirmação de realização | "Faça 10 min de mindfulness e descreva como se sentiu" |

**Acompanhamento de tarefas:**
- Status: pendente, em andamento, respondida, expirada
- Notificação quando o paciente responde
- Histórico de todas as tarefas do paciente

---

### 6. 🔔 Alertas

**Tipos de alerta:**
- 🔴 **Crítico:** registro com humor muito negativo (nível 1-2/10) ou palavras-chave de crise
- 🟡 **Atenção:** ausência de registros por período configurável (ex: 5 dias sem registrar)
- 🟢 **Informativo:** nova resposta de tarefa, novo relatório enviado

**Configuração de alertas:**
- Terapeuta define threshold de alerta crítico
- Terapeuta define período de inatividade para alerta
- Notificação push imediata para alertas críticos

**Importante — Protocolo de Crise:**
O app exibe aviso claro: alertas críticos são indicadores que requerem contato direto com o paciente. O app não substitui protocolos de emergência de saúde mental.

---

### 7. 📝 Notas Privadas do Terapeuta

- Campo de anotações livre por paciente
- **Completamente privado** — paciente nunca tem acesso
- Histórico com timestamps
- Útil para registrar hipóteses, observações clínicas, plano terapêutico

---

### 8. 🔗 Gestão de Vínculos

- Geração de código único para cada paciente
- Listar pacientes vinculados
- Convidar novo paciente (envio de código por WhatsApp/e-mail)
- Desvincular paciente (dados do paciente permanecem com ele)
- Definir apelido/nome de exibição para o paciente

---

## Telas do App

```
🏠 Home (Painel de Pacientes)
├── 👤 Perfil do Paciente
│   ├── 📊 Insights
│   ├── 📤 Relatórios
│   │   └── 📄 Detalhe do Relatório
│   ├── ✅ Tarefas
│   │   ├── 📄 Detalhe da Tarefa
│   │   └── ➕ Nova Tarefa
│   └── 📝 Notas Privadas
├── 🔔 Alertas
└── ⚙️ Configurações
    ├── Perfil Profissional
    ├── Notificações e Alertas
    ├── Vínculos com Pacientes
    └── Exportação de Dados
```

---

## Privacidade e Ética

| Regra | Detalhe |
|-------|---------|
| 🔒 Consentimento explícito | Terapeuta só acessa o que o paciente aprovou |
| 📵 Sem acesso ao diário privado | Registros não compartilhados são invisíveis |
| 🗑️ Direito ao esquecimento | Paciente pode desvincular e apagar dados a qualquer momento |
| 📋 Notas são privadas | Anotações do terapeuta nunca aparecem para o paciente |
| 🔐 Dados criptografados | Toda comunicação e armazenamento usa criptografia |
