# Arquitetura Técnica — Minha Jornada

---

## Stack Tecnológica

### Frontend (Mobile)

| Tecnologia | Justificativa |
|------------|---------------|
| **Flutter** | Codebase único para iOS e Android; excelente performance; UI rica |
| **Dart** | Linguagem do Flutter; tipagem forte; produtiva |
| **flutter_riverpod** | Gerenciamento de estado reativo e testável |
| **go_router** | Navegação declarativa e deep linking |
| **drift** (SQLite) | Banco de dados local offline-first com suporte a streams reativos |
| **just_audio / record** | Gravação e reprodução de áudio |
| **speech_to_text** | Transcrição de áudio para texto (on-device quando possível) |
| **fl_chart** | Gráficos e visualizações de dados |
| **home_widget** | Widget na tela inicial (iOS e Android) |
| **local_auth** | Biometria e PIN |
| **flutter_local_notifications** | Notificações locais e agendadas |
| **connectivity_plus** | Detecção de estado de conexão |

### Backend

| Tecnologia | Justificativa |
|------------|---------------|
| **Firebase** | BaaS completo: Auth, Firestore, Storage, FCM, Functions |
| **Firebase Auth** | Autenticação segura (e-mail, Google, Apple) |
| **Cloud Firestore** | Banco NoSQL com sync em tempo real e offline |
| **Firebase Storage** | Armazenamento de arquivos de áudio |
| **Firebase Cloud Messaging (FCM)** | Push notifications |
| **Cloud Functions** | Lógica server-side: alertas, relatórios automáticos |

---

## Arquitetura do App (Feature-First + Clean Architecture)

```
lib/
├── core/
│   ├── database/        # Drift - banco local
│   ├── network/         # Sync com Firebase
│   ├── auth/            # Autenticação
│   ├── notifications/   # Notificações locais e push
│   └── utils/
│
├── features/
│   ├── registro/        # Captura ultra-rápida de registros
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   ├── diario/          # Lista e detalhes dos registros
│   ├── tarefas/         # Tarefas terapêuticas
│   ├── insights/        # Gráficos e autoconhecimento
│   ├── relatorio/       # Criação e envio de relatórios
│   ├── pacientes/       # (terapeuta) painel de pacientes
│   ├── alertas/         # Sistema de alertas
│   └── configuracoes/   # Perfil, notificações, privacidade
│
└── shared/
    ├── widgets/         # Componentes reutilizáveis
    ├── theme/           # Design system
    └── constants/
```

**Camadas por feature:**
```
presentation/  →  domain/  →  data/
(UI + Riverpod)   (entities    (repositórios:
                  + usecases)   local + remote)
```

---

## Modelo de Dados

### Entidades principais

```
Usuario
├── id
├── nome
├── email
├── tipo: paciente | terapeuta
├── criadoEm
└── atualizadoEm

Registro (do paciente)
├── id
├── pacienteId
├── humor: 1–10
├── emocoes: List<String>
├── conteudoTexto: String?
├── audioUrl: String?
├── audioTranscricao: String?
├── gatilhos: List<String>
├── tags: List<String>
├── contexto: String?
├── intensidade: 1–10
├── compartilhado: bool
├── relatorioId: String?
├── criadoEm
└── sincronizadoEm

Tarefa
├── id
├── terapeutaId
├── pacienteId
├── titulo
├── descricao
├── tipo: texto | checklist | humor | exercicio
├── prazo: DateTime?
├── tecnicaTerapeutica: String?
├── status: pendente | respondida | expirada
├── resposta: String?
├── criadoEm
└── respondidoEm

Relatorio
├── id
├── pacienteId
├── terapeutaId
├── registroIds: List<String>
├── tarefaIds: List<String>
├── periodoInicio
├── periodoFim
├── resumoAutomatico: String
├── comentarioTerapeuta: String?
├── status: rascunho | enviado | lido | comentado
├── enviadoEm
└── lidoEm

Vinculo
├── id
├── terapeutaId
├── pacienteId
├── codigoVinculo
├── status: pendente | ativo | inativo
└── criadoEm
```

---

## Estratégia Offline-First

```
Ação do usuário
    ↓
Salva no banco LOCAL (Drift/SQLite) — instantâneo
    ↓
UI atualiza imediatamente
    ↓
Background sync queue
    ↓
Quando online: sincroniza com Firestore
    ↓
Resolve conflitos (last-write-wins para registros)
```

**Regras de sincronização:**
- Registros: criados offline, sincronizados quando online
- Tarefas: lidas do cache; respostas salvas offline e enviadas depois
- Relatórios: apenas enviados quando online (notifica usuário)
- Alertas: recebidos apenas quando online (FCM)

---

## Segurança e Privacidade

### Criptografia
- Dados em repouso: SQLite criptografado com SQLCipher
- Dados em trânsito: HTTPS/TLS obrigatório
- Arquivos de áudio: criptografados no Firebase Storage

### Controle de acesso (Firestore Rules)
```
// Paciente só acessa seus próprios dados
match /registros/{id} {
  allow read, write: if request.auth.uid == resource.data.pacienteId;
}

// Terapeuta só acessa relatórios aprovados pelo paciente
match /relatorios/{id} {
  allow read: if request.auth.uid == resource.data.terapeutaId
              && resource.data.status != 'rascunho';
}
```

### Autenticação
- Firebase Auth com e-mail + senha
- Login social: Google e Apple (obrigatório para App Store)
- Biometria local como segunda camada (não substitui auth remota)

---

## Notificações e Alertas

### Fluxo de alerta crítico
```
Paciente salva registro com humor ≤ 2
    ↓
Cloud Function detecta (trigger Firestore)
    ↓
Verifica se terapeuta vinculado existe
    ↓
Envia push notification via FCM
    ↓
Cria alerta no painel do terapeuta
```

### Notificações locais (paciente)
- Agendadas via `flutter_local_notifications`
- Configuráveis por horário e frequência
- Respeita modo não-perturbe do sistema

---

## Dois Apps, Um Codebase

Utilizamos **Flutter Flavors** para gerar dois apps distintos a partir do mesmo código:

```
lib/
├── main_paciente.dart   # entry point do app do paciente
├── main_terapeuta.dart  # entry point do app do terapeuta
└── ...

# Build commands:
flutter run --flavor paciente -t lib/main_paciente.dart
flutter run --flavor terapeuta -t lib/main_terapeuta.dart
```

**Vantagens:**
- Ícones, nomes e cores diferentes por app
- Features exclusivas por flavor
- Publicação como dois apps separados nas stores
- Compartilhamento de toda lógica de negócio, componentes e serviços

---

## Internacionalização

- Suporte inicial: **Português Brasileiro**
- Estrutura preparada para i18n com `flutter_localizations`
- Strings externalizadas desde o início para facilitar tradução futura

---

## Testes

| Tipo | Ferramenta | Cobertura alvo |
|------|-----------|----------------|
| Unitários | `flutter_test` | Domain e Data layers |
| Widget | `flutter_test` | Componentes críticos |
| Integração | `integration_test` | Fluxos principais |
| Golden tests | `golden_toolkit` | Telas principais |
