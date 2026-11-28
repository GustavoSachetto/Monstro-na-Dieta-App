import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monstro_na_dieta/core/config/ia_config.dart';

void main() {
  test('a chave e o modelo vêm do .env', () {
    dotenv.loadFromString(
      envString: 'GEMINI_API_KEY= abc \nGEMINI_MODEL=outro',
    );
    expect(IaConfig.chave, 'abc');
    expect(IaConfig.modelo, 'outro');
  });

  test('sem valores, fica sem chave e usa o modelo padrão', () {
    dotenv.loadFromString(envString: 'GEMINI_API_KEY=', isOptional: true);
    expect(IaConfig.chave, isEmpty);
    expect(IaConfig.modelo, 'gemini-3.6-flash');
  });
}
