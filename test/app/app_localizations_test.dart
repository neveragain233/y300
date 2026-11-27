import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:y300/l10n/app_localizations.dart';

void main() {
  test('generated localizations expose both Chinese variants', () async {
    final simplified = await AppLocalizations.delegate.load(const Locale('zh'));
    final traditional = await AppLocalizations.delegate.load(
      const Locale('zh', 'TW'),
    );

    expect(simplified.appLanguageSectionTitle, '简繁转换');
    expect(traditional.appLanguageSectionTitle, '簡繁轉換');
    expect(simplified.appLanguageTraditionalChinese, '简转繁');
    expect(traditional.appLanguageTraditionalChinese, '簡轉繁');
  });
}
