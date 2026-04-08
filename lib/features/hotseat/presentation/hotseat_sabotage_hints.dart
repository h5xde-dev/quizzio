import '../domain/hotseat_models.dart';

/// Тексты подсказок по подставам (для атакующего и для отвечающего).
abstract final class HotseatSabotageHints {
  /// Как начисляются заряды и кого можно подставить.
  static const String chargesRule =
      'За каждые 3 очка — +1 заряд. Подставу можно использовать не в своём раунде; '
      'цель — игрок в горячем кресле (кто сейчас отвечает).';

  /// Кратко: что такое подставы (для раскрывающегося блока).
  static const String overviewTitle = 'Как работают подставы';

  static const String overviewBody =
      'Иконки запускают эффект на отвечающего. Пока эффект не снят, выбрать вариант нельзя.';

  static String attackerLine(HotseatSabotageType type) {
    return switch (type) {
      HotseatSabotageType.grime =>
        'Грязюка: по экрану появляются пятна — отвечающий тапает по каждому, пока не уберёт все.',
      HotseatSabotageType.freeze =>
        'Заморозка: варианты под «льдом». Нужно тапать по каждому, чтобы разогреть до конца, затем выбрать ответ.',
      HotseatSabotageType.shake =>
        'Тряска: варианты съезжают вниз. Нужно встряхнуть телефон или нажать «имитацию» на эмуляторе, затем ответить.',
    };
  }

  /// Что делать жертве (отвечающему) прямо сейчас.
  static String victimAction(HotseatSabotageType type) {
    return switch (type) {
      HotseatSabotageType.grime =>
        'Твоё действие: тапни по всем коричневым пятнам на экране. Потом нажми на букву ответа.',
      HotseatSabotageType.freeze =>
        'Твоё действие: тапай по каждому варианту, пока полоска не заполнится на всех. Затем выбери ответ.',
      HotseatSabotageType.shake =>
        'Твоё действие: встряхни устройство, пока варианты не вернутся на место. Затем выбери ответ.',
    };
  }

  static String tooltip(HotseatSabotageType type) {
    return switch (type) {
      HotseatSabotageType.grime => 'Грязюка — пятна на экране',
      HotseatSabotageType.freeze => 'Заморозка — отогреть все варианты',
      HotseatSabotageType.shake => 'Тряска — встряхнуть, чтобы вернуть варианты',
    };
  }

  static String shortLabel(HotseatSabotageType type) {
    return switch (type) {
      HotseatSabotageType.grime => 'грязюка',
      HotseatSabotageType.freeze => 'заморозка',
      HotseatSabotageType.shake => 'тряска',
    };
  }

  static const String grimeBannerTitle = 'Грязюка';
  static const String grimeBannerBody =
      'Сотри все пятна тапами. После этого можно выбрать вариант ответа.';

  static const String freezeBannerTitle = 'Заморозка';
  static const String freezeBannerBody =
      'Тапай по вариантам, чтобы снять лёд. Когда все разогреты — нажми на нужный ответ.';

  static const String shakeBannerTitle = 'Тряска';
  static const String shakeBannerBody =
      'Встряхни телефон или используй кнопку ниже на эмуляторе. Когда варианты на месте — выбери ответ.';
}
