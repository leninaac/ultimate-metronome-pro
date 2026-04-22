class AppStringsPortuguese {
  AppStringsPortuguese._();

  static const String appName = 'Ultimate Metronome Pro';

  //Shared Preferences
  static const String storageTypeLocal = 'Local Storage';

  //Andamentos Musicais
  static const String largoTempoString = 'Largo';
  static const String adagioTempoString = 'Adagio';
  static const String andanteTempoString = 'Andante';
  static const String moderatoTempoString = 'Moderato';
  static const String allegroTempoString = 'Allegro';
  static const String prestoTempoString = 'Presto';
  static const String prestissimoTempoString = 'Prestissimo';

  // Metronome
  static const String playing = 'TOCANDO';

  // Auto BPM Card
  static const String autoBpm = 'Auto BPM';
  static const String autoBpmSubtitle = 'Incremento automático por compasso';
  static const String measuresToChange = 'Compassos antes da mudança';
  static const String bpmIncrement = 'Incremento de BPM';

  // HomePage
  static const String undefined = 'Indefinido';
  static const String bpmControl = 'CONTROLE DE BPM';
  static const String bpmSliderHint =
      'deslize ou toque no círculo para ajustar';
  static const String decrementBpm = '-5';
  static const String incrementBpm = '+5';
  static const String changeBpmLabel = 'Mudar BPM: ';
  static const String measuresToChangeLabel = 'Compassos antes da mudança: ';
  static const String bpmIncrementLabel = 'Incremento de BPM: ';
  static const String stopwatch = 'Cronômetro';
  static const String countdown = 'Countdown';

  // Modals
  static const String musicalSignature = 'Assinatura Musical';
  static const String subdivision = 'Subdivisão';
  static const String save = 'Salvar';
  static const String bpmLabel = 'BPM';

  // Settings
  static const String settings = 'Configurações';
  static const String menu = 'Menu';
  static const String appearance = 'Aparência';
  static const String sounds = 'Sons';
  static const String accentBeat = 'Batida de acento (tempo 1)';
  static const String normalBeat = 'Batidas normais';
  static const String themeSystem = 'Sistema';
  static const String themeLight = 'Claro';
  static const String themeDark = 'Escuro';
  static const String themeLightTooltip = 'Modo Claro (Clique para Escuro)';
  static const String themeDarkTooltip = 'Modo Escuro (Clique para Sistema)';
  static const String themeSystemTooltip = 'Modo Sistema (Clique para Claro)';

  // Stopwatch modal
  static const String dragToClose = 'arraste para fechar';
  static const String previousLap = 'Volta anterior: ';
  static const String pause = 'pausar';
  static const String stop = 'parar';
  static const String lap = 'volta';
  static const String start = 'iniciar';

  // Countdown modal
  static const String countdownTitle = 'Contagem Regressiva';
  static const String hours = 'Horas';
  static const String minutes = 'Minutos';
  static const String seconds = 'Segundos';
  static const String swipeToAdjust = 'deslize para cima/baixo para ajustar';

  // Router / Error
  static const String pageNotFound = 'Página não encontrada: ';

  // App Widget
  static const String appTitle = 'Metrônomo';

  // Bottom Row / BPM Toggle Menu
  static const String timer = 'Timer';
  static const String toggleBpm = 'Alternar BPM';
  static const String byMeasure = 'Por Compasso';
  static const String byTime = 'Por Tempo';
  static const String changeBpmAfterSeconds = 'Alterar X BPM após X segundos';
  static const String changeBpmAfterMeasures = 'Alterar X BPM após X Compassos';
  static String afterNMeasures(int n) => 'Após $n Compassos';

  // BPM Change Card
  static const String changeBpmAutomatically = 'Mudar BPM automaticamente';

  // Sound selection
  static const String tick = 'Tick';

  // Legal
  static const String legal = 'Legal';
  static const String privacyPolicy = 'Política de Privacidade';

  // Error Widget
  static const String errorAppTitle = 'Erro na Aplicação';
  static const String errorWidgetTitle = 'Erro';
  static const String errorWidgetBody = 'Ocorreu um erro: ';

  // Alarm
  static const String alarmTitle = 'Alarme';
  static const String alarmBody = 'Tempo finalizado';
}
