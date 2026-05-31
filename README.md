# Minha Jornada 💜

> Diário terapêutico para autoconhecimento — conectando pacientes e terapeutas.

## Apps

Este projeto contém **dois apps Flutter** gerados a partir do mesmo codebase usando flavors:

| App | Flavor | Entry Point |
|-----|--------|-------------|
| 📱 App do Paciente | `paciente` | `lib/main_paciente.dart` |
| 👩‍⚕️ App do Terapeuta | `terapeuta` | `lib/main_terapeuta.dart` |

## Como executar

```bash
# App do Paciente
flutter run -t lib/main_paciente.dart

# App do Terapeuta
flutter run -t lib/main_terapeuta.dart
```

## Documentação

Toda a especificação do produto está em [`docs/`](docs/):

- [`01_visao_geral.md`](docs/01_visao_geral.md) — Visão do produto
- [`02_app_paciente.md`](docs/02_app_paciente.md) — Especificação do app do paciente
- [`03_app_terapeuta.md`](docs/03_app_terapeuta.md) — Especificação do app do terapeuta
- [`04_arquitetura_tecnica.md`](docs/04_arquitetura_tecnica.md) — Arquitetura e tecnologias
- [`05_roadmap_mvp.md`](docs/05_roadmap_mvp.md) — Roadmap e MVP

## Estrutura do projeto

```
lib/
├── core/              # Lógica compartilhada
│   ├── constants/     # Flavor, constantes globais
│   ├── router/        # Navegação (go_router)
│   ├── theme/         # Design system
│   └── widgets/       # Componentes compartilhados
├── features/          # Features por domínio
│   ├── auth/
│   ├── registro/      # Captura ultra-rápida
│   ├── diario/
│   ├── tarefas/
│   ├── insights/      # Autoconhecimento
│   ├── relatorio/
│   ├── pacientes/     # (terapeuta)
│   ├── alertas/       # (terapeuta)
│   └── configuracoes/
├── main_paciente.dart
├── main_terapeuta.dart
└── main.dart
```

## Stack

- **Flutter** + **Dart**
- **Riverpod** — gerenciamento de estado
- **go_router** — navegação
- **Drift** — banco local offline-first
- **Firebase** — Auth, Firestore, Storage, FCM
