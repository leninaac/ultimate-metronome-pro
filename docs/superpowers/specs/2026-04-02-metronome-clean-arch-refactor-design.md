# Metronome Clean Architecture Refactor — Design Spec

**Data:** 2026-04-02  
**Branch:** refactor/claude-refactor-project  
**Escopo:** Refatoração da MetronomePage + reorganização arquitetural para Feature-First + Clean Architecture + SOLID

---

## 1. Problema

O projeto possui 8 violações críticas de Clean Architecture identificadas em varredura completa:

1. `presentation/providers/` importando `data/` layer diretamente (viola separação de camadas)
2. Widgets feature-specific em `presenter/widgets/modal_contents/` (viola coesão)
3. `MetronomePage` duplicada — existe em `presenter/modules/` e deveria estar em `features/metronome/presentation/pages/`
4. Widgets privados (`_MetronomeAppBar`, `_MetronomeFooterNav`, `_MetronomeSignatureRow`, `_PillButton`, `_FooterNavButton`) embutidos em `metronome_page.dart` (viola SRP)
5. `_PillButton` e `_FooterNavButton` duplicam responsabilidade visual
6. `AppFooterNavWidget` não existe como widget genérico reutilizável
7. `CustomAppBarWidget` não suporta o layout fixo do metrônomo
8. Diretórios vazios acumulados (`alarm/`, `settings/`, `shared/`, etc.)

---

## 2. Decisões de Design

| Questão                            | Decisão                                                                                                      |
|------------------------------------|--------------------------------------------------------------------------------------------------------------|
| `_PillButton` + `_FooterNavButton` | Unificar em `design_system/buttons/pill_button.dart`                                                         |
| `_MetronomeAppBar`                 | Expandir `CustomAppBarWidget` com `AppBarType.metronome`                                                     |
| `_MetronomeFooterNav`              | Promover a `presenter/widgets/footer_nav/app_footer_nav_widget.dart` (shared)                                |
| Providers de wiring DI             | Mover para `app/providers/metronome_providers.dart` (composition root)                                       |
| Modais feature-specific            | Mover para `features/metronome/presentation/widgets/modals/` e `features/timer/presentation/widgets/modals/` |

---

## 3. Arquitetura Alvo

### Cadeia Clean Architecture (Metronome)

```
Domain Layer
  entities/         MetronomeState, MetronomeSettings, BeatEvent
  repositories/     MetronomeRepository (abstração)
                    MetronomeSettingsRepository (abstração)
  usecases/         StartMetronomeUseCase, StopMetronomeUseCase,
                    PauseMetronomeUseCase, ResumeMetronomeUseCase,
                    InitializeMetronomeUseCase, UpdateBpmUseCase,
                    UpdateSoundsUseCase, IncrementBpmOnMeasureUseCase

Data Layer
  datasources/      MetronomeNativeDataSource (abstração)
                    MetronomeNativeDataSourceImpl (implementação)
                    MetronomeSettingsDataSource (abstração)
                    MetronomeSettingsLocalStorageDatasourceImpl (implementação)
  repositories/     MetronomeRepositoryImpl
                    MetronomeSettingsRepositoryImpl

App Layer  ← COMPOSITION ROOT
  providers/
    metronome_providers.dart
      metronomeNativeDatasourceProvider
      metronomeRepositoryProvider
      beatEventsProvider
      metronomeSettingsDataSourceProvider
      metronomeSettingsRepositoryProvider
      metronomeInitialSettingsProvider

Presentation Layer
  providers/        metronome_notifier.dart  (só UI state, lê de app/providers/)
  pages/            metronome_page.dart      (só composição)
  widgets/          MetronomeBeatIndicators, MetronomeCircularDisplay,
                    MetronomePlayControls, MetronomeBpmControlCard,
                    MetronomeAutoBpmCard, MetronomeSignatureRow (novo)
                    modals/ (movidos de presenter/)
```

---

## 4. Estrutura de Arquivos Final

### Criados

| Arquivo                                                                                       | Conteúdo                                                                |
|-----------------------------------------------------------------------------------------------|-------------------------------------------------------------------------|
| `lib/app/providers/metronome_providers.dart`                                                  | Composition root: todos os providers de wiring DI do metrônomo          |
| `lib/design_system/buttons/pill_button.dart`                                                  | `PillButton` — widget genérico de botão pill com borda cyan             |
| `lib/features/metronome/presentation/pages/metronome_page.dart`                               | `MetronomePage` limpa — apenas composição de widgets                    |
| `lib/features/metronome/presentation/widgets/metronome_signature_row.dart`                    | `MetronomeSignatureRow` — botões de compasso e subdivisão               |
| `lib/features/presenter/widgets/footer_nav/app_footer_nav_widget.dart`                        | `AppFooterNavWidget` — footer nav genérico com `List<AppFooterNavItem>` |
| `lib/features/metronome/presentation/widgets/modals/bpm_modal_content_widget.dart`            | Movido de `presenter/`                                                  |
| `lib/features/metronome/presentation/widgets/modals/time_signature_modal_content_widget.dart` | Movido de `presenter/`                                                  |
| `lib/features/metronome/presentation/widgets/modals/subdivision_modal_content_widget.dart`    | Movido de `presenter/`                                                  |
| `lib/features/timer/presentation/widgets/modals/countdown_modal_content_widget.dart`          | Movido de `presenter/`                                                  |
| `lib/features/timer/presentation/widgets/modals/stopwatch_modal_content_widget.dart`          | Movido de `presenter/`                                                  |

### Modificados

| Arquivo                                                                 | Mudança                                                                                                                      |
|-------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------------------------------|
| `lib/features/presenter/widgets/app_bar/custom_app_bar_widget.dart`     | Adiciona `AppBarType.metronome` (cor fixa #141414, height 52, hamburger + settings)                                          |
| `lib/features/metronome/presentation/providers/metronome_notifier.dart` | Atualiza imports: `metronome_datasource_provider` + `metronome_settings_provider` → `app/providers/metronome_providers.dart` |
| `lib/app/router/router_provider.dart`                                   | Atualiza import de `MetronomePage` para novo path                                                                            |

### Deletados

| Arquivo                                                                                         | Motivo                                                            |
|-------------------------------------------------------------------------------------------------|-------------------------------------------------------------------|
| `lib/features/presenter/modules/metronome/metronome_page.dart`                                  | Substituído pelo novo em `features/metronome/presentation/pages/` |
| `lib/features/metronome/presentation/providers/metronome_datasource_provider.dart`              | Conteúdo movido para `app/providers/metronome_providers.dart`     |
| `lib/features/metronome/presentation/providers/metronome_settings_provider.dart`                | Conteúdo movido para `app/providers/metronome_providers.dart`     |
| `lib/features/presenter/widgets/modal_contents/custom_bpm_modal_content_widget.dart`            | Movido para feature                                               |
| `lib/features/presenter/widgets/modal_contents/custom_time_signature_modal_content_widget.dart` | Movido para feature                                               |
| `lib/features/presenter/widgets/modal_contents/custom_subdivision_modal_content_widget.dart`    | Movido para feature                                               |
| `lib/features/presenter/widgets/modal_contents/custom_countdown_modal_content_widget.dart`      | Movido para feature                                               |
| `lib/features/presenter/widgets/modal_contents/custom_stopwatch_modal_content_widget.dart`      | Movido para feature                                               |

### Diretórios removidos

```
features/alarm/
features/settings/
features/shared/
features/timer/data/
features/timer/domain/repositories/
features/timer/domain/usecases/
features/presenter/modules/
core/audio_player_service/
core/errors/
core/network/
core/usecases/
```

---

## 5. Contratos de Widget

### `PillButton`
```dart
PillButton({
  required Widget child,
  required VoidCallback onTap,
  double height = 28,
  double horizontalPadding = 16,
  double borderOpacity = 0.6,
})
```

### `AppFooterNavItem` + `AppFooterNavWidget`
```dart
AppFooterNavItem({
  required String icon,
  required String label,
  required bool isActive,
  required VoidCallback onTap,
})

AppFooterNavWidget({
  required List<AppFooterNavItem> items,
})
```

### `CustomAppBarWidget` — Novo tipo
```dart
AppBarType.metronome
// backgroundColor: Color(0xFF141414), height: 52
// leading: hamburger → Scaffold.of(context).openDrawer()
// title: centered text (AppFonts.modernSansFont, 14, w600, neonCyan)
// trailing: settings icon → context.push('/settings')
// titleText: String (parâmetro já existente)
```

### `MetronomeSignatureRow`
```dart
MetronomeSignatureRow()  // ConsumerWidget, sem parâmetros
// Lê: metronomeNotifierProvider (timeSignature, subdivision)
// Abre: Dialog(TimeSignatureModalContentWidget), Dialog(SubdivisionModalContentWidget)
// Usa: PillButton
```

### `MetronomePage` (resultado)
```dart
MetronomePage()  // ConsumerWidget
// Scaffold sem AppBar nativo
// body: Column com:
//   CustomAppBarWidget(type: AppBarType.metronome, title: 'Ultimate Metronome Pro')
//   Expanded > SingleChildScrollView:
//     MetronomeBeatIndicators
//     MetronomeSignatureRow
//     MetronomeCircularDisplay(onTap: → TimeSignatureModal)
//     MetronomePlayControls
//     MetronomeBpmControlCard
//     MetronomeAutoBpmCard
//   Divider
//   AppFooterNavWidget(items: [cronômetro, countdown])
// Zero widgets privados inline
```

---

## 6. Grafo de Dependência Riverpod

```
app/providers/metronome_providers.dart
  metronomeNativeDatasourceProvider
      └─► MetronomeNativeDataSourceImpl()

  metronomeRepositoryProvider
      └─► MetronomeRepositoryImpl(datasource)
              └─► metronomeNativeDatasourceProvider

  beatEventsProvider
      └─► metronomeRepositoryProvider.beatEvents

  metronomeSettingsDataSourceProvider
      └─► MetronomeSettingsLocalStorageDatasourceImpl(storage)
              └─► localStorageProvider  [core/providers]

  metronomeSettingsRepositoryProvider
      └─► MetronomeSettingsRepositoryImpl(datasource)
              └─► metronomeSettingsDataSourceProvider

  metronomeInitialSettingsProvider
      └─► metronomeSettingsRepositoryProvider.load()

features/metronome/presentation/providers/metronome_notifier.dart
  metronomeNotifierProvider
      └─► ref.watch(metronomeRepositoryProvider)
      └─► ref.watch(metronomeSettingsRepositoryProvider)
      └─► ref.listen(metronomeInitialSettingsProvider)
      └─► ref.listen(beatEventsProvider)
      └─► instancia use cases com repositórios injetados
```

---

## 7. Critérios de Sucesso

- [ ] `flutter analyze` sem erros após refatoração
- [ ] Nenhum arquivo em `presentation/` importa de `data/`
- [ ] `MetronomePage` tem zero widgets privados inline
- [ ] `presenter/widgets/modal_contents/` não existe mais
- [ ] `presenter/modules/` não existe mais
- [ ] `app/providers/metronome_providers.dart` contém todos os providers de wiring DI
- [ ] `PillButton` usado em `MetronomeSignatureRow` e `AppFooterNavWidget`
- [ ] App compila e metrônomo funciona normalmente
