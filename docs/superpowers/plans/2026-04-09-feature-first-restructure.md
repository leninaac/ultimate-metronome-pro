# Feature-First Restructure Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Reorganizar a estrutura de pastas/arquivos do projeto Flutter para feature-first completo, eliminando 27 diretórios vazios, arquivos fora do lugar e violações de Clean Architecture, sem quebrar imports ou comportamento.

**Architecture:** Cada operação é atômica — mover arquivo, atualizar todos seus importadores, verificar com `flutter analyze`, commitar. A ordem respeita dependências: temas e constantes primeiro (folhas da árvore de imports), widgets compartilhados depois, entry point por último.

**Tech Stack:** Flutter/Dart, Riverpod, `flutter analyze` para verificação contínua.

---

## Mapa de arquivos afetados

| Operação | Arquivo movido | Importadores a atualizar |
|---|---|---|
| Task 1 | `main/themes/app_theme.dart` → `design_system/themes/` | `main/app_widget.dart`, `presenter/widgets/app_bar/custom_app_bar_widget.dart`, `presenter/modules/settings/settings_page.dart` |
| Task 1 | `main/themes/theme_notifier.dart` → `design_system/themes/` | mesmos 3 acima |
| Task 2 | `consts/audios/app_audios.dart` → `metronome/domain/constants/` | `settings_page.dart`, `metronome_page.dart`, `metronome_settings_datasource_impl.dart`, `metronome_state.dart`, `metronome_settings.dart` + 2 testes |
| Task 2 | `consts/musical_signatures/app_musical_signatures.dart` → `metronome/domain/constants/` | `custom_subdivision_modal_content_widget.dart` |
| Task 3 | `core/alarm_notifier/alarm_notifier.dart` → `core/services/notifications/` | `app/coordination/session_coordinator.dart` |
| Task 4 | `core/scheduler/metronome_scheduler.dart` → `metronome/data/services/` | nenhum importador externo encontrado |
| Task 5 | `features/presenter/widgets/**` → `shared/widgets/` | `main/main.dart`, `metronome_page.dart`, `metronome_bottom_row.dart`, `settings_page.dart` |
| Task 6 | `metronome/presentation/widgets/buttons/pill_button_widget.dart` → `shared/widgets/buttons/` | verificar com grep no momento |
| Task 7 | `presenter/modules/settings/settings_page.dart` → `settings/presentation/pages/` | `app/router/router_provider.dart` + mover teste |
| Task 8 | `main/app_widget.dart` → `app/app_widget.dart` | `main/main.dart` |
| Task 9 | Dissolve `lib/main/` + reescreve `lib/main.dart` | nenhum importador externo |
| Task 10 | Deleta `background_widget.dart` (obsoleto) + `AppTextStyles` + dirs vazios | nenhum |

---

## Task 1: Mover temas para design_system/themes/

**Files:**
- Create: `lib/design_system/themes/app_theme.dart`
- Create: `lib/design_system/themes/theme_notifier.dart`
- Modify: `lib/main/app_widget.dart`
- Modify: `lib/features/presenter/widgets/app_bar/custom_app_bar_widget.dart`
- Modify: `lib/features/presenter/modules/settings/settings_page.dart`
- Delete: `lib/main/themes/app_theme.dart`
- Delete: `lib/main/themes/theme_notifier.dart`

- [ ] **Step 1: Criar o diretório de destino e copiar os arquivos**

```bash
mkdir -p lib/design_system/themes
cp lib/main/themes/app_theme.dart lib/design_system/themes/app_theme.dart
cp lib/main/themes/theme_notifier.dart lib/design_system/themes/theme_notifier.dart
```

- [ ] **Step 2: Atualizar imports nos 3 arquivos importadores**

```bash
# app_widget.dart
sed -i '' \
  's|package:ultimate_metronome_pro/main/themes/app_theme.dart|package:ultimate_metronome_pro/design_system/themes/app_theme.dart|g' \
  lib/main/app_widget.dart

sed -i '' \
  's|package:ultimate_metronome_pro/main/themes/theme_notifier.dart|package:ultimate_metronome_pro/design_system/themes/theme_notifier.dart|g' \
  lib/main/app_widget.dart

# custom_app_bar_widget.dart
sed -i '' \
  's|package:ultimate_metronome_pro/main/themes/|package:ultimate_metronome_pro/design_system/themes/|g' \
  lib/features/presenter/widgets/app_bar/custom_app_bar_widget.dart

# settings_page.dart
sed -i '' \
  's|package:ultimate_metronome_pro/main/themes/theme_notifier.dart|package:ultimate_metronome_pro/design_system/themes/theme_notifier.dart|g' \
  lib/features/presenter/modules/settings/settings_page.dart
```

- [ ] **Step 3: Deletar arquivos originais e pasta vazia**

```bash
rm lib/main/themes/app_theme.dart
rm lib/main/themes/theme_notifier.dart
rmdir lib/main/themes
```

- [ ] **Step 4: Verificar com flutter analyze**

```bash
flutter analyze lib/design_system/themes/ lib/main/app_widget.dart lib/features/presenter/widgets/app_bar/custom_app_bar_widget.dart lib/features/presenter/modules/settings/settings_page.dart
```

Esperado: zero erros nos arquivos listados.

- [ ] **Step 5: Commit**

```bash
git add lib/design_system/themes/ lib/main/app_widget.dart lib/features/presenter/widgets/app_bar/custom_app_bar_widget.dart lib/features/presenter/modules/settings/settings_page.dart
git rm lib/main/themes/app_theme.dart lib/main/themes/theme_notifier.dart
git commit -m "refactor(design_system): move themes from main/ to design_system/themes/"
```

---

## Task 2: Mover consts/ para metronome/domain/constants/

**Files:**
- Create: `lib/features/metronome/domain/constants/app_audios.dart`
- Create: `lib/features/metronome/domain/constants/app_musical_signatures.dart`
- Modify (lib): `settings_page.dart`, `metronome_page.dart`, `metronome_settings_local_storage_datasource_impl.dart`, `metronome_state.dart`, `metronome_settings.dart`, `custom_subdivision_modal_content_widget.dart`
- Modify (test): `metronome_settings_datasource_test.dart`, `metronome_settings_test.dart`
- Delete: `lib/consts/` (inteira)

- [ ] **Step 1: Copiar arquivos para o destino**

O diretório `lib/features/metronome/domain/constants/` já existe com `metronome_constants.dart`.

```bash
cp lib/consts/audios/app_audios.dart lib/features/metronome/domain/constants/app_audios.dart
cp lib/consts/musical_signatures/app_musical_signatures.dart lib/features/metronome/domain/constants/app_musical_signatures.dart
```

- [ ] **Step 2: Atualizar imports em lib/ (6 arquivos)**

```bash
# Substitui todos os imports de consts/ para o novo caminho em lib/
find lib -name "*.dart" -exec sed -i '' \
  's|package:ultimate_metronome_pro/consts/audios/app_audios.dart|package:ultimate_metronome_pro/features/metronome/domain/constants/app_audios.dart|g' {} \;

find lib -name "*.dart" -exec sed -i '' \
  's|package:ultimate_metronome_pro/consts/musical_signatures/app_musical_signatures.dart|package:ultimate_metronome_pro/features/metronome/domain/constants/app_musical_signatures.dart|g' {} \;
```

- [ ] **Step 3: Atualizar imports em test/ (2 arquivos)**

```bash
find test -name "*.dart" -exec sed -i '' \
  's|package:ultimate_metronome_pro/consts/audios/app_audios.dart|package:ultimate_metronome_pro/features/metronome/domain/constants/app_audios.dart|g' {} \;

find test -name "*.dart" -exec sed -i '' \
  's|package:ultimate_metronome_pro/consts/musical_signatures/app_musical_signatures.dart|package:ultimate_metronome_pro/features/metronome/domain/constants/app_musical_signatures.dart|g' {} \;
```

- [ ] **Step 4: Deletar lib/consts/ inteira**

```bash
rm -rf lib/consts/
```

- [ ] **Step 5: Verificar com flutter analyze**

```bash
flutter analyze lib/features/metronome/domain/constants/
```

Esperado: zero erros.

- [ ] **Step 6: Commit**

```bash
git add lib/features/metronome/domain/constants/app_audios.dart lib/features/metronome/domain/constants/app_musical_signatures.dart
git rm -r lib/consts/
git add -u
git commit -m "refactor(metronome): move domain constants from lib/consts/ into feature"
```

---

## Task 3: Mover AlarmNotifier para core/services/notifications/

**Files:**
- Create: `lib/core/services/notifications/alarm_notifier.dart`
- Modify: `lib/app/coordination/session_coordinator.dart`
- Delete: `lib/core/alarm_notifier/alarm_notifier.dart`

- [ ] **Step 1: Criar destino e copiar arquivo**

```bash
mkdir -p lib/core/services/notifications
cp lib/core/alarm_notifier/alarm_notifier.dart lib/core/services/notifications/alarm_notifier.dart
```

- [ ] **Step 2: Atualizar import em session_coordinator.dart**

```bash
sed -i '' \
  's|package:ultimate_metronome_pro/core/alarm_notifier/alarm_notifier.dart|package:ultimate_metronome_pro/core/services/notifications/alarm_notifier.dart|g' \
  lib/app/coordination/session_coordinator.dart
```

- [ ] **Step 3: Deletar arquivo original**

```bash
rm lib/core/alarm_notifier/alarm_notifier.dart
rmdir lib/core/alarm_notifier/
```

- [ ] **Step 4: Verificar**

```bash
flutter analyze lib/core/services/notifications/ lib/app/coordination/session_coordinator.dart
```

Esperado: zero erros.

- [ ] **Step 5: Commit**

```bash
git add lib/core/services/notifications/alarm_notifier.dart lib/app/coordination/session_coordinator.dart
git rm lib/core/alarm_notifier/alarm_notifier.dart
git commit -m "refactor(core): move AlarmNotifier to core/services/notifications/"
```

---

## Task 4: Mover MetronomeScheduler para metronome/data/services/

**Files:**
- Create: `lib/features/metronome/data/services/metronome_scheduler.dart`
- Delete: `lib/core/scheduler/metronome_scheduler.dart`

Nota: o grep não encontrou importadores externos. Verificar antes de mover.

- [ ] **Step 1: Confirmar que não há importadores externos**

```bash
grep -r "MetronomeScheduler\|metronome_scheduler" lib/ --include="*.dart" -l
```

Esperado: apenas `lib/core/scheduler/metronome_scheduler.dart` aparece. Se outros arquivos aparecerem, atualizar seus imports com sed antes do Step 3.

- [ ] **Step 2: Criar destino e copiar arquivo**

```bash
mkdir -p lib/features/metronome/data/services
cp lib/core/scheduler/metronome_scheduler.dart lib/features/metronome/data/services/metronome_scheduler.dart
```

- [ ] **Step 3: Se Step 1 encontrou outros importadores, atualizá-los**

```bash
# Executar apenas se Step 1 encontrou importadores além do próprio arquivo
find lib test -name "*.dart" -exec sed -i '' \
  's|package:ultimate_metronome_pro/core/scheduler/metronome_scheduler.dart|package:ultimate_metronome_pro/features/metronome/data/services/metronome_scheduler.dart|g' {} \;
```

- [ ] **Step 4: Deletar arquivo original**

```bash
rm lib/core/scheduler/metronome_scheduler.dart
rmdir lib/core/scheduler/
```

- [ ] **Step 5: Verificar**

```bash
flutter analyze lib/features/metronome/data/services/
```

Esperado: zero erros.

- [ ] **Step 6: Commit**

```bash
git add lib/features/metronome/data/services/metronome_scheduler.dart
git rm lib/core/scheduler/metronome_scheduler.dart
git commit -m "refactor(metronome): move MetronomeScheduler to metronome/data/services/"
```

---

## Task 5: Criar shared/widgets/ movendo todos de presenter/widgets/

**Files:**
- Create: `lib/shared/widgets/**` (todos os arquivos abaixo de `features/presenter/widgets/`)
- Modify: `lib/main/main.dart`, `lib/features/metronome/presentation/pages/metronome_page.dart`, `lib/features/metronome/presentation/widgets/metronome_bottom_row.dart`, `lib/features/presenter/modules/settings/settings_page.dart`
- Delete: `lib/features/presenter/widgets/` (inteira, exceto `styles/app_text_styles.dart` que será deletado separadamente na Task 10)

- [ ] **Step 1: Criar estrutura de destino e copiar todos os arquivos**

```bash
mkdir -p lib/shared/widgets/alert_dialogs
mkdir -p lib/shared/widgets/app_bar
mkdir -p lib/shared/widgets/background
mkdir -p lib/shared/widgets/bottom_sheet
mkdir -p lib/shared/widgets/errors
mkdir -p lib/shared/widgets/list_wheel_scroll_view
mkdir -p lib/shared/widgets/menus
mkdir -p lib/shared/widgets/modal_contents
mkdir -p lib/shared/widgets/tabbars

cp lib/features/presenter/widgets/alert_dialogs/custom_alert_dialog_widget.dart lib/shared/widgets/alert_dialogs/
cp lib/features/presenter/widgets/app_bar/custom_app_bar_widget.dart lib/shared/widgets/app_bar/
cp lib/features/presenter/widgets/background/app_background_widget.dart lib/shared/widgets/background/
cp lib/features/presenter/widgets/bottom_sheet/custom_bottom_sheet_widget.dart lib/shared/widgets/bottom_sheet/
cp lib/features/presenter/widgets/errors/flutter_error_widget.dart lib/shared/widgets/errors/
cp lib/features/presenter/widgets/list_wheel_scroll_view/custom_image_list_wheel_scroll_view_widget.dart lib/shared/widgets/list_wheel_scroll_view/
cp lib/features/presenter/widgets/menus/custom_menu_dropdown_button_widget.dart lib/shared/widgets/menus/
cp lib/features/presenter/widgets/modal_contents/custom_bpm_modal_content_widget.dart lib/shared/widgets/modal_contents/
cp lib/features/presenter/widgets/modal_contents/custom_countdown_modal_content_widget.dart lib/shared/widgets/modal_contents/
cp lib/features/presenter/widgets/modal_contents/custom_stopwatch_modal_content_widget.dart lib/shared/widgets/modal_contents/
cp lib/features/presenter/widgets/modal_contents/custom_subdivision_modal_content_widget.dart lib/shared/widgets/modal_contents/
cp lib/features/presenter/widgets/modal_contents/custom_time_signature_modal_content_widget.dart lib/shared/widgets/modal_contents/
cp lib/features/presenter/widgets/tabbars/custom_tab_bar_widget.dart lib/shared/widgets/tabbars/

# Copiar também app_text_styles.dart para shared/ (para manter imports válidos durante a migração)
# Será deletado na Task 10 após remover seus usos
mkdir -p lib/shared/widgets/styles
cp lib/features/presenter/widgets/styles/app_text_styles.dart lib/shared/widgets/styles/
```

- [ ] **Step 2: Atualizar imports nos widgets copiados (auto-referências internas)**

Alguns widgets dentro de `presenter/widgets/` importam outros widgets do mesmo diretório. Atualizar:

```bash
find lib/shared/widgets -name "*.dart" -exec sed -i '' \
  's|package:ultimate_metronome_pro/features/presenter/widgets/|package:ultimate_metronome_pro/shared/widgets/|g' {} \;
```

- [ ] **Step 3: Atualizar imports nos consumidores externos**

```bash
# Atualizar em todos os arquivos de lib/ e test/
find lib test -name "*.dart" -exec sed -i '' \
  's|package:ultimate_metronome_pro/features/presenter/widgets/|package:ultimate_metronome_pro/shared/widgets/|g' {} \;
```

- [ ] **Step 4: Verificar**

```bash
flutter analyze lib/shared/widgets/
```

Esperado: zero erros.

- [ ] **Step 5: Commit parcial (arquivos novos e updates)**

```bash
git add lib/shared/
git add -u lib/ test/
git commit -m "refactor(shared): create shared/widgets/ from features/presenter/widgets/"
```

---

## Task 6: Mover pill_button_widget para shared/widgets/buttons/

**Files:**
- Create: `lib/shared/widgets/buttons/pill_button_widget.dart`
- Modify: importadores (verificar com grep)
- Delete: `lib/features/metronome/presentation/widgets/buttons/pill_button_widget.dart`

- [ ] **Step 1: Verificar importadores**

```bash
grep -r "pill_button_widget\|PillButton" lib/ test/ --include="*.dart" -l
```

- [ ] **Step 2: Copiar para shared/widgets/buttons/**

```bash
mkdir -p lib/shared/widgets/buttons
cp lib/features/metronome/presentation/widgets/buttons/pill_button_widget.dart lib/shared/widgets/buttons/
```

- [ ] **Step 3: Atualizar imports nos importadores encontrados no Step 1**

```bash
find lib test -name "*.dart" -exec sed -i '' \
  's|package:ultimate_metronome_pro/features/metronome/presentation/widgets/buttons/pill_button_widget.dart|package:ultimate_metronome_pro/shared/widgets/buttons/pill_button_widget.dart|g' {} \;
```

- [ ] **Step 4: Deletar arquivo original**

```bash
rm lib/features/metronome/presentation/widgets/buttons/pill_button_widget.dart
rmdir lib/features/metronome/presentation/widgets/buttons/
```

- [ ] **Step 5: Verificar**

```bash
flutter analyze lib/shared/widgets/buttons/pill_button_widget.dart
```

Esperado: zero erros.

- [ ] **Step 6: Commit**

```bash
git add lib/shared/widgets/buttons/pill_button_widget.dart
git rm lib/features/metronome/presentation/widgets/buttons/pill_button_widget.dart
git add -u
git commit -m "refactor(shared): move PillButtonWidget to shared/widgets/buttons/"
```

---

## Task 7: Mover SettingsPage para features/settings/presentation/pages/

**Files:**
- Create: `lib/features/settings/presentation/pages/settings_page.dart`
- Modify: `lib/app/router/router_provider.dart`
- Move test: `test/features/presenter/modules/settings/settings_page_test.dart` → `test/features/settings/presentation/pages/settings_page_test.dart`
- Delete: `lib/features/presenter/modules/settings/settings_page.dart`

- [ ] **Step 1: Criar diretório e copiar o arquivo**

```bash
mkdir -p lib/features/settings/presentation/pages
cp lib/features/presenter/modules/settings/settings_page.dart lib/features/settings/presentation/pages/settings_page.dart
```

- [ ] **Step 2: Atualizar import em router_provider.dart**

```bash
sed -i '' \
  's|package:ultimate_metronome_pro/features/presenter/modules/settings/settings_page.dart|package:ultimate_metronome_pro/features/settings/presentation/pages/settings_page.dart|g' \
  lib/app/router/router_provider.dart
```

- [ ] **Step 3: Mover o arquivo de teste**

```bash
mkdir -p test/features/settings/presentation/pages
cp test/features/presenter/modules/settings/settings_page_test.dart test/features/settings/presentation/pages/settings_page_test.dart
```

- [ ] **Step 4: Atualizar o import dentro do arquivo de teste**

```bash
sed -i '' \
  's|package:ultimate_metronome_pro/features/presenter/modules/settings/settings_page.dart|package:ultimate_metronome_pro/features/settings/presentation/pages/settings_page.dart|g' \
  test/features/settings/presentation/pages/settings_page_test.dart
```

- [ ] **Step 5: Deletar arquivos originais**

```bash
rm lib/features/presenter/modules/settings/settings_page.dart
rm test/features/presenter/modules/settings/settings_page_test.dart
```

- [ ] **Step 6: Verificar**

```bash
flutter analyze lib/features/settings/presentation/pages/settings_page.dart lib/app/router/router_provider.dart
flutter test test/features/settings/presentation/pages/settings_page_test.dart
```

Esperado: zero erros no analyze; testes passando.

- [ ] **Step 7: Commit**

```bash
git add lib/features/settings/presentation/pages/settings_page.dart
git add test/features/settings/presentation/pages/settings_page_test.dart
git add lib/app/router/router_provider.dart
git rm lib/features/presenter/modules/settings/settings_page.dart
git rm test/features/presenter/modules/settings/settings_page_test.dart
git commit -m "refactor(settings): move SettingsPage into settings feature layer"
```

---

## Task 8: Mover AppWidget para app/

**Files:**
- Create: `lib/app/app_widget.dart`
- Modify: `lib/main/main.dart` (import relativo → package import)
- Delete: `lib/main/app_widget.dart`

- [ ] **Step 1: Copiar arquivo para app/**

```bash
cp lib/main/app_widget.dart lib/app/app_widget.dart
```

- [ ] **Step 2: Atualizar o import relativo em main/main.dart**

O arquivo `lib/main/main.dart` usa `import 'app_widget.dart'` (relativo). Substituir por package import:

```bash
sed -i '' \
  "s|import 'app_widget.dart';|import 'package:ultimate_metronome_pro/app/app_widget.dart';|g" \
  lib/main/main.dart
```

- [ ] **Step 3: Deletar arquivo original**

```bash
rm lib/main/app_widget.dart
```

- [ ] **Step 4: Verificar**

```bash
flutter analyze lib/app/app_widget.dart lib/main/main.dart
```

Esperado: zero erros.

- [ ] **Step 5: Commit**

```bash
git add lib/app/app_widget.dart lib/main/main.dart
git rm lib/main/app_widget.dart
git commit -m "refactor(app): move AppWidget from main/ to app/"
```

---

## Task 9: Substituir lib/main.dart e dissolver lib/main/

**Files:**
- Modify: `lib/main.dart` (substituir redirect pelo entry point real)
- Delete: `lib/main/main.dart`
- Delete: `lib/main/` (pasta vazia)

- [ ] **Step 1: Substituir o conteúdo de lib/main.dart**

O `lib/main.dart` atual é só um redirect. Substituir pelo conteúdo real de `lib/main/main.dart`, com imports atualizados:

```dart
// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_metronome_pro/app/app_initializer.dart';
import 'package:ultimate_metronome_pro/core/providers/storage_providers.dart';
import 'package:ultimate_metronome_pro/app/app_widget.dart';
import 'package:ultimate_metronome_pro/shared/widgets/errors/flutter_error_widget.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.dumpErrorToConsole(details);
    runApp(FlutterErrorWidget(details));
  };

  final deps = await AppInitializer.initialize();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(deps.sharedPreferences),
        hiveBoxProvider.overrideWithValue(deps.hiveBox),
      ],
      child: const AppWidget(),
    ),
  );
}
```

Sobrescrever `lib/main.dart` com esse conteúdo exato usando a ferramenta Write (ou `cat > lib/main.dart << 'EOF' ... EOF` no terminal).

- [ ] **Step 2: Deletar lib/main/ inteira**

```bash
rm lib/main/main.dart
rmdir lib/main/
```

- [ ] **Step 3: Verificar**

```bash
flutter analyze lib/main.dart
```

Esperado: zero erros.

- [ ] **Step 4: Commit**

```bash
git add lib/main.dart
git rm lib/main/main.dart
git commit -m "refactor(app): dissolve lib/main/ — main.dart is now the real entry point"
```

---

## Task 10: Deletar arquivos obsoletos e todos os diretórios vazios

**Files:**
- Delete: `lib/design_system/widgets/background_widget/background_widget.dart` (usa AppColors obsoleto; `AppBackgroundWidget` em `shared/` é a versão correta)
- Delete: `lib/features/presenter/widgets/styles/app_text_styles.dart` (deprecated, marcado para remoção)
- Delete: todos os diretórios vazios restantes
- Delete: `lib/features/presenter/` (esqueleto vazio após Tasks 5 e 7)

- [ ] **Step 1: Confirmar que ninguém importa background_widget.dart (versão obsoleta)**

```bash
grep -r "design_system/widgets/background_widget/background_widget" lib/ test/ --include="*.dart" -l
```

Esperado: nenhum resultado. Se algum arquivo aparecer, substituir o import por `shared/widgets/background/app_background_widget.dart`.

- [ ] **Step 2: Remover import de AppTextStyles de todos os arquivos que o usam**

Verificar quem ainda importa AppTextStyles:

```bash
grep -r "app_text_styles\|AppTextStyles" lib/ test/ --include="*.dart" -l
```

Para cada arquivo encontrado (exceto o próprio `app_text_styles.dart`):
- Remover a linha de import
- Verificar se o arquivo usa métodos de `AppTextStyles` no código
- Se usar, substituir pelo equivalente de `Theme.of(context).textTheme`:
  - `AppTextStyles.appBarTitleTextStyle(color: c)` → `Theme.of(context).textTheme.bodyMedium?.copyWith(color: c)`
  - `AppTextStyles.titleTextStyle(color: c)` → `Theme.of(context).textTheme.displaySmall?.copyWith(color: c)`
  - `AppTextStyles.subTitleTextStyle(color: c)` → `Theme.of(context).textTheme.headlineMedium?.copyWith(color: c)`
  - `AppTextStyles.regularTextStyle(color: c)` → `Theme.of(context).textTheme.bodyMedium?.copyWith(color: c)`
  - `AppTextStyles.regularTextStyleSizeCustomized(color: c, size: s)` → `Theme.of(context).textTheme.bodyMedium?.copyWith(color: c, fontSize: s)`

- [ ] **Step 3: Deletar arquivos obsoletos**

```bash
rm lib/design_system/widgets/background_widget/background_widget.dart
rmdir lib/design_system/widgets/background_widget/
rm lib/shared/widgets/styles/app_text_styles.dart
rmdir lib/shared/widgets/styles/
```

- [ ] **Step 3: Deletar todos os diretórios vazios restantes**

```bash
# Remove todos os diretórios vazios recursivamente
find lib/ test/ -type d -empty -delete

# Se lib/features/presenter/ ainda tiver arquivos remanescentes, verificar:
find lib/features/presenter/ -type f -name "*.dart" 2>/dev/null
# Se a lista estiver vazia, remover:
rm -rf lib/features/presenter/
```

- [ ] **Step 4: Verificar**

```bash
flutter analyze lib/
```

Esperado: zero erros em todo o projeto.

- [ ] **Step 5: Commit**

```bash
git rm lib/design_system/widgets/background_widget/background_widget.dart
git rm lib/features/presenter/widgets/styles/app_text_styles.dart
git add -u
git commit -m "refactor: delete obsolete files and all empty directories"
```

---

## Task 11: Verificação final completa

**Files:** nenhum arquivo modificado — apenas verificação.

- [ ] **Step 1: flutter analyze completo**

```bash
flutter analyze
```

Esperado: `No issues found!`

- [ ] **Step 2: Rodar todos os testes**

```bash
flutter test
```

Esperado: todos os testes passando, zero falhas.

- [ ] **Step 3: Confirmar que não sobrou nenhum diretório vazio**

```bash
find lib/ test/ -type d -empty
```

Esperado: nenhuma saída.

- [ ] **Step 4: Confirmar estrutura feature-first**

```bash
find lib/ -type f -name "*.dart" | sort
```

Verificar visualmente que:
- `lib/consts/` não existe mais
- `lib/main/` não existe mais
- `lib/features/presenter/` não existe mais
- `lib/shared/widgets/` existe com os widgets compartilhados
- `lib/design_system/themes/` existe
- `lib/features/metronome/domain/constants/` tem os 3 arquivos de constantes
- `lib/core/services/notifications/alarm_notifier.dart` existe
- `lib/features/metronome/data/services/metronome_scheduler.dart` existe

- [ ] **Step 5: Commit final se tudo estiver ok**

```bash
git commit --allow-empty -m "refactor: feature-first restructure complete — flutter analyze clean"
```
