---
name: project_design_system_migration
description: Design system refatorado e estado atual da migração de widgets para o novo sistema de tokens
type: project
---

Design system refatorado com camada de tokens semânticos. Migração de widgets em andamento.

**Why:** Padronizar cores, tipografia, espaçamentos e strings para suporte a temas claro/escuro e padrão enterprise.

**How to apply:** Todos os novos widgets e widgets migrados devem usar exclusivamente os tokens abaixo.

## Sistema de Design — Tokens

### Cores
- Acesso: `AppThemeColors.of(context).tokenName`
- Tokens: `background`, `surface`, `card`, `cardExpanded`, `cardExpandedHeader`, `accent`, `border`, `borderAccent`, `sliderTrackActive`, `sliderTrackInactive`, `inputField`, `textPrimary`, `textSecondary`, `textInactive`, `toggleActive`, `toggleInactive`
- **Nunca importar `app_color_palette.dart` em widgets** — somente em `AppThemes`
- `app_colors.dart` está deprecated — não usar

### Tipografia
- Acesso: `Theme.of(context).textTheme.styleToken?.copyWith(color: colors.X)`
- Tokens: `displaySmall`, `headlineMedium`, `titleLarge`, `titleSmall`, `bodyLarge`, `bodyMedium`, `bodySmall`, `labelSmall`
- **Não importar `AppFontWeights`, `AppFontNames` em widgets** — usar textTheme direto
- Se precisar de peso: `FontWeight.w600` (nativo Flutter)

### Espaçamentos
- `AppSpacing.extraSmall/small/medium/large/extraLarge/xxLarge/huge(context)` — responsivo via BuildContext

### Dimensões
- `AppDimens.cardBorderRadius`, `pillBorderRadius`, `thinBorderWidth`, `defaultBorderWidth`
- `AppDimens.iconSizeSmall(16)`, `iconSizeMedium(18)`, `iconSizeDefault(22)`
- **NÃO mais contém constantes de domínio** — foram movidas para `MetronomeConstants`

### Strings
- `AppStringsPortuguese.tokenName`
- Tokens disponíveis: `appName`, `playing`, `autoBpm`, `autoBpmSubtitle`, `measuresToChange`, `bpmIncrement`, `bpmControl`, `bpmSliderHint`, `stopwatch`, `countdown`, `settings`, `bpmLabel`, `decrementBpm`, `incrementBpm`, `musicalSignature`, `subdivision`, `save`

## Domínio do Metrônomo
- `MetronomeConstants` em `lib/features/metronome/domain/metronome_constants.dart`
- Contém: `minBpmSlider(1)`, `maxBpmSlider(300)`, `minBpmPicker(20)`, `maxBpmPicker(300)`, `minMeasuresToChange(1)`, `maxMeasuresToChange(32)`, `minBpmChangeValue(-20)`, `maxBpmChangeValue(20)`

## Tema
- `AppThemes.darkTheme` / `AppThemes.lightTheme` em `lib/main/themes/app_theme.dart`
- `onPrimary` = `accent` (não branco) — para compatibilidade com widgets legados que usam `colorScheme.onPrimary` como cor de texto
- `AppThemeColors.dark` / `AppThemeColors.light` registrados como `ThemeExtension`

## Widgets Migrados (MetronomePage e filhos)

### `MetronomePage` (`lib/features/metronome/presentation/pages/metronome_page.dart`)
- Sem cores/strings/fontes hardcoded
- Usa `AppThemeColors.of(context)`, `textTheme`, `AppSpacing`, `AppDimens`, `AppStringsPortuguese`

### `MetronomeAutoBpmCard`
- Card expansível animado: collapsed (toggle OFF) / expanded (toggle ON)
- Expanded mostra: slider de compassos (1–32) e slider de incremento BPM (1–20)
- Toggle usa `colors.toggleActive` / `colors.toggleInactive`
- Strings: `autoBpm`, `autoBpmSubtitle`, `measuresToChange`, `bpmIncrement`

### `MetronomeBpmControlCard`
- Usa `colors.cardExpanded` + `colors.borderAccent` (mesma cor do AutoBPM expandido)
- Slider com `SliderTheme` usando tokens do tema
- Strings: `bpmControl`, `bpmSliderHint`, `decrementBpm`, `incrementBpm`

### `MetronomeCircularDisplay`
- Arco externo animado controlado por estado local `_autoBpmArcProgress`
- Comportamento do arco:
  - **Nenhum controle**: apenas track estático (`sliderTrackInactive`)
  - **Countdown**: progresso = elapsed/target
  - **Stopwatch**: cicla a cada 60s
  - **Auto BPM**: atualiza no `currentBeat == 1` de cada compasso: `(currentMeasureCount + 1) / measuresToChange`; reseta para 0 quando BPM muda
- Inner circle: `colors.surface`, border: `colors.accent`
- `_CircularProgressPainter` recebe `trackColor` e `arcColor` como parâmetros (sem hardcode)
- String `playing` = 'TOCANDO'

## Widgets Legados (lib/features/presenter/) — SERÃO DELETADOS
- `home_page.dart`, `custom_bpm_modal_content_widget.dart` e todo `lib/features/presenter/` são da versão inicial
- A page principal é `MetronomePage`
- Não migrar nem investir nesses arquivos

## Melhorias Identificadas (não implementadas ainda)
1. ~~SRP: AppDimens misturava tokens visuais com constantes de domínio~~ ✅ RESOLVIDO
2. `AppThemes` não usa `AppDimens` nos `cardTheme` shapes (usa `12` e `1` hardcoded)
3. Sem barrel file `design_system.dart` (Facade pattern ausente)
4. `AppStringsPortuguese` sem interface — não extensível para i18n
5. `BackgroundWidget` usa `AppColors.primaryDeepDarkColor` deprecated
6. `AnimatedArcPainter` tem defaults hardcoded (`Colors.blue`, `Colors.white`)
7. `AppColors` tem constantes órfãs sem equivalente em `AppColorPalette`
8. `AppTextTheme` incompleto — falta `titleMedium`, `labelMedium`, `labelLarge`