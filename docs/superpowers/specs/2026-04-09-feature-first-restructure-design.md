# Design: Reestruturação Feature-First

**Data:** 2026-04-09  
**Abordagem:** Feature-first completa (opção B)  
**Objetivo:** Eliminar pastas inúteis, arquivos fora do lugar e violações de Clean Architecture, garantindo zero quebra de imports.

---

## Contexto

O projeto possui camadas mistas: widgets compartilhados dentro de uma "feature" chamada `presenter`, constantes de domínio em `consts/` isoladas da feature que as usa, temas em `main/`, e 27 diretórios completamente vazios. A migração resolve esses problemas sem alterar comportamento.

---

## Estrutura-alvo

```
lib/
├── main.dart                          # Entry point real (conteúdo de main/main.dart)
├── firebase_options.dart              # sem mudança
├── app/
│   ├── app_initializer.dart           # sem mudança
│   ├── app_widget.dart                # movido de lib/main/app_widget.dart
│   ├── coordination/
│   │   └── session_coordinator.dart   # sem mudança
│   └── router/
│       ├── route_names.dart           # sem mudança
│       └── router_provider.dart       # sem mudança
├── core/
│   ├── domain/
│   │   └── failures.dart
│   ├── enums/
│   │   ├── musical_notes_enum.dart
│   │   └── musical_tempo_enum.dart
│   ├── identify_platform/
│   │   └── identify_platform.dart
│   ├── local_storage/                 # sem mudança
│   ├── providers/                     # sem mudança
│   ├── services/
│   │   └── notifications/
│   │       └── alarm_notifier.dart    # movido de core/alarm_notifier/
│   ├── time_service/                  # sem mudança
│   └── utils/                         # sem mudança
├── design_system/
│   ├── colors/                        # sem mudança
│   ├── dimens/                        # sem mudança
│   ├── drawables/                     # sem mudança
│   ├── painters/                      # sem mudança
│   ├── strings/                       # sem mudança
│   ├── themes/                        # NOVO — movido de lib/main/themes/
│   │   ├── app_theme.dart
│   │   └── theme_notifier.dart
│   ├── typography/                    # sem mudança
│   └── widgets/
│       └── background/
│           └── app_background_widget.dart  # consolida os dois widgets de background
├── shared/
│   └── widgets/                       # NOVO — movido de features/presenter/widgets/
│       ├── alert_dialogs/
│       │   └── custom_alert_dialog_widget.dart
│       ├── app_bar/
│       │   └── custom_app_bar_widget.dart
│       ├── bottom_sheet/
│       │   └── custom_bottom_sheet_widget.dart
│       ├── buttons/
│       │   └── pill_button_widget.dart
│       ├── errors/
│       │   └── flutter_error_widget.dart
│       ├── list_wheel_scroll_view/
│       │   └── custom_image_list_wheel_scroll_view_widget.dart
│       ├── menus/
│       │   └── custom_menu_dropdown_button_widget.dart
│       ├── modal_contents/
│       │   ├── custom_bpm_modal_content_widget.dart
│       │   ├── custom_countdown_modal_content_widget.dart
│       │   ├── custom_stopwatch_modal_content_widget.dart
│       │   ├── custom_subdivision_modal_content_widget.dart
│       │   └── custom_time_signature_modal_content_widget.dart
│       └── tabbars/
│           └── custom_tab_bar_widget.dart
└── features/
    ├── metronome/
    │   ├── data/
    │   │   ├── datasources/           # sem mudança
    │   │   ├── providers/             # sem mudança
    │   │   └── repositories/          # sem mudança
    │   ├── domain/
    │   │   ├── constants/             # NOVO — absorve lib/consts/
    │   │   │   ├── metronome_constants.dart
    │   │   │   ├── app_audios.dart
    │   │   │   └── app_musical_signatures.dart
    │   │   ├── entities/              # sem mudança
    │   │   ├── repositories/          # sem mudança
    │   │   └── usecases/              # sem mudança
    │   ├── data/
    │   │   ├── datasources/           # sem mudança
    │   │   ├── providers/             # sem mudança
    │   │   ├── repositories/          # sem mudança
    │   │   └── services/              # NOVO — movido de core/scheduler/
    │   │       └── metronome_scheduler.dart
    │   └── presentation/
    │       ├── pages/                 # sem mudança
    │       ├── providers/             # sem mudança
    │       └── widgets/
    │           └── metronome_*.dart   # sem mudança
    ├── settings/
    │   └── presentation/
    │       └── pages/
    │           └── settings_page.dart # movido de features/presenter/modules/settings/
    └── timer/
        ├── domain/
        │   └── entities/
        │       ├── timer_state.dart
        │       └── timer_state.freezed.dart
        └── presentation/
            └── providers/
                └── timer_notifier.dart
```

---

## Operações por categoria

### Arquivos a mover (com atualização de imports)

| De | Para |
|---|---|
| `lib/main/main.dart` | `lib/main.dart` (substitui o redirect) |
| `lib/main/app_widget.dart` | `lib/app/app_widget.dart` |
| `lib/main/themes/app_theme.dart` | `lib/design_system/themes/app_theme.dart` |
| `lib/main/themes/theme_notifier.dart` | `lib/design_system/themes/theme_notifier.dart` |
| `lib/core/alarm_notifier/alarm_notifier.dart` | `lib/core/services/notifications/alarm_notifier.dart` |
| `lib/core/scheduler/metronome_scheduler.dart` | `lib/features/metronome/data/services/metronome_scheduler.dart` |
| `lib/consts/audios/app_audios.dart` | `lib/features/metronome/domain/constants/app_audios.dart` |
| `lib/consts/musical_signatures/app_musical_signatures.dart` | `lib/features/metronome/domain/constants/app_musical_signatures.dart` |
| `lib/features/presenter/modules/settings/settings_page.dart` | `lib/features/settings/presentation/pages/settings_page.dart` |
| `lib/features/presenter/widgets/` (todos) | `lib/shared/widgets/` |
| `lib/features/metronome/presentation/widgets/buttons/pill_button_widget.dart` | `lib/shared/widgets/buttons/pill_button_widget.dart` |
| `lib/design_system/widgets/background_widget/background_widget.dart` | consolidado em `lib/design_system/widgets/background/app_background_widget.dart` |

### Arquivos a deletar

| Arquivo | Motivo |
|---|---|
| `lib/features/presenter/widgets/styles/app_text_styles.dart` | Deprecated, marcado pelo código para remoção |
| `lib/design_system/widgets/background_widget/background_widget.dart` | Usa `AppColors` obsoleto; versão correta em `shared/` |

### Diretórios vazios a deletar (27)

Todos os diretórios sem arquivos `.dart`, incluindo: `lib/consts/musical_signatures/time_signatures/`, `lib/core/audio_player_service/`, `lib/core/errors/`, `lib/core/network/`, `lib/core/usecases/`, `lib/features/alarm/**`, `lib/features/settings/data/`, `lib/features/settings/domain/`, `lib/features/settings/presentation/providers/`, `lib/features/timer/data/`, `lib/features/timer/domain/repositories/`, `lib/features/timer/domain/usecases/`, `lib/features/timer/presentation/widgets/`, `lib/features/metronome/data/models/`, `lib/features/presenter/` (inteiro após migração).

---

## Protocolo de execução segura

Para garantir zero quebra:

1. **Para cada arquivo movido:** usar `grep -r` para encontrar todos os importadores antes de mover.
2. **Mover o arquivo** para o destino.
3. **Atualizar todos os imports** nos arquivos que o importavam (tanto `lib/` quanto `test/`).
4. **Verificar testes** — a estrutura de `test/` espelha `lib/`, portanto os caminhos de import nos testes também precisam ser atualizados.
5. **Ao final:** rodar `flutter analyze` para confirmar zero erros.

---

## O que NÃO muda

- Lógica de negócio, use cases, entities, repositories — zero alteração de conteúdo
- Providers Riverpod — apenas imports atualizados
- Arquivos de teste — apenas imports atualizados (estrutura `test/` espelha `lib/`)
- `firebase_options.dart` — permanece em `lib/` (convenção Flutter)
- `pubspec.yaml`, `analysis_options.yaml`, configs nativas — sem mudança

---

## Critérios de sucesso

- `flutter analyze` retorna zero erros após a migração
- Estrutura feature-first: cada feature contém seus próprios domain/data/presentation
- `core/` contém apenas infraestrutura agnóstica de feature
- `shared/` contém apenas widgets reutilizáveis entre features
- `design_system/` contém apenas tokens e primitivos de UI
- Zero diretórios vazios
