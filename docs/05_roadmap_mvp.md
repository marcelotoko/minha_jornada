# Roadmap e MVP — Minha Jornada

---

## Princípio de Priorização

> **"A funcionalidade mais importante é capturar um registro em menos de 30 segundos e o terapeuta poder visualizá-lo."**

Tudo o que não serve a esse núcleo é Fase 2 ou posterior.

---

## Fase 1 — MVP (Produto Mínimo Viável)

**Objetivo:** Validar o núcleo da proposta de valor — captura rápida e compartilhamento aprovado pelo paciente.

**Duração estimada:** 8–12 semanas

### App do Paciente — MVP

- [x] Cadastro e login
- [x] Vínculo com terapeuta via código
- [x] Registro rápido: humor (emoji/escala) + texto livre
- [x] Lista do diário (visualização simples)
- [x] Tarefas: receber e responder com texto
- [x] Relatório: selecionar registros e enviar ao terapeuta
- [x] Notificações de lembrete (horários fixos)
- [x] Funcionamento offline básico (criar e ver registros)
- [x] Proteção por biometria/PIN

### App do Terapeuta — MVP

- [x] Cadastro e login profissional
- [x] Painel de pacientes vinculados
- [x] Receber e visualizar relatórios
- [x] Enviar tarefas de texto livre
- [x] Visualizar gráfico de humor (linha temporal)
- [x] Alertas críticos via push notification

### O que fica de fora no MVP

| Funcionalidade | Fase |
|---------------|------|
| Registro por voz + transcrição | Fase 2 |
| Widget na tela inicial | Fase 2 |
| Notificações inteligentes contextuais | Fase 2 |
| Insights avançados (mapa de calor, padrões) | Fase 2 |
| Múltiplos tipos de tarefa (checklist, exercício) | Fase 2 |
| Exportação de relatório em PDF | Fase 2 |
| Notas privadas do terapeuta | Fase 2 |
| Login social (Google/Apple) | Fase 2 |
| Comentários por registro específico | Fase 3 |
| Técnicas terapêuticas (TCC, ACT) | Fase 3 |
| Versão web do terapeuta | Fase 4 |

---

## Fase 2 — Experiência Completa

**Objetivo:** Elevar a experiência a um produto polido e diferenciado.

**Duração estimada:** 8–10 semanas

### Novas funcionalidades

**Captura:**
- Registro por voz com transcrição automática
- Widget na tela inicial (iOS e Android)
- Registro de gatilhos com categorias pré-definidas
- Registro de hábitos (sono, alimentação, exercícios)
- Múltiplas emoções por registro

**Insights:**
- Mapa de calor (dias/horários)
- Nuvem de gatilhos
- Padrões semanais comparativos
- Frases de insight automático
- Streak de dias com registros

**Tarefas:**
- Checklist
- Monitoramento de humor em horários específicos
- Exercício com confirmação de realização

**Terapeuta:**
- Tipos de tarefa avançados
- Comentários em registros específicos do relatório
- Notas privadas por paciente
- Exportação de relatório em PDF
- Filtros avançados no painel

**Experiência:**
- Notificações inteligentes e contextuais
- Login social (Google e Apple)
- Temas (claro/escuro)
- Onboarding interativo

---

## Fase 3 — Profundidade Clínica

**Objetivo:** Tornar o app uma ferramenta clínica de referência.

**Duração estimada:** 6–8 semanas

### Novas funcionalidades

- Técnicas terapêuticas associadas às tarefas (TCC, ACT, Mindfulness)
- Templates de tarefas por abordagem terapêutica
- Linha do tempo terapêutica (desde a primeira sessão)
- Comparativo antes/depois de intervenções
- Relatórios automáticos pré-sessão
- Resumo semanal automático para o terapeuta
- Anotações ricas do terapeuta (com formatação)
- Múltiplos terapeutas (para casos de supervisão ou co-terapia)

---

## Fase 4 — Expansão de Plataforma

**Objetivo:** Alcançar novos contextos de uso.

### Novas plataformas

- 💻 **Versão web para o terapeuta** — tela maior para análise e gestão
- ⌚ **Apple Watch / Wear OS** — registro de humor ultra-rápido no pulso
- 🖥️ **Dashboard clínico web** — para clínicas com múltiplos terapeutas

---

## Critérios de Sucesso do MVP

| Métrica | Meta |
|---------|------|
| Tempo médio de registro | < 30 segundos |
| Retenção após 7 dias | > 60% |
| Retenção após 30 dias | > 40% |
| Registros por paciente/semana | > 3 |
| Relatórios enviados/mês por paciente | > 1 |
| Avaliação nas stores | ≥ 4,5 estrelas |

---

## Estrutura de Projeto Sugerida

```
minha_jornada/
├── apps/
│   ├── paciente/          # App flavor do paciente
│   └── terapeuta/         # App flavor do terapeuta
├── packages/
│   ├── core/              # Lógica compartilhada, modelos, utils
│   ├── ui/                # Design system e componentes compartilhados
│   └── firebase_services/ # Integração Firebase
├── docs/                  # Esta documentação
└── README.md
```

---

## Próximos Passos Imediatos

1. **Criar repositório** no GitHub com estrutura monorepo
2. **Configurar projeto Flutter** com flavors (paciente / terapeuta)
3. **Configurar Firebase** (Auth, Firestore, Storage, FCM)
4. **Configurar CI/CD** (GitHub Actions → TestFlight + Google Play Internal)
5. **Criar design system** base no Figma
6. **Implementar feature de registro** (núcleo do MVP)
7. **Implementar feature de relatório** (fechamento do loop)
8. **Teste com usuários reais** (1 terapeuta + 3 pacientes piloto)
