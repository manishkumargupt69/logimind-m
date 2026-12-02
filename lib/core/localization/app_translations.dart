import 'package:get/get.dart';
import 'translations/en_us.dart';
import 'translations/hi_in.dart';
import 'translations/gu_in.dart';
import 'translations/ta_in.dart';
import 'translations/te_in.dart';
import 'translations/ml_in.dart';
import 'translations/mr_in.dart';
import 'translations/fr_fr.dart';
import 'translations/de_de.dart';
import 'translations/tl_ph.dart';
import 'translations/ms_my.dart';
import 'translations/id_id.dart';
import 'translations/ar_sa.dart';

class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
    'en': enUs,
    'hi': hiIn,
    'gu': guIn,
    'ta': taIn,
    'te': teIn,
    'ml': mlIn,
    'mr': mrIn,
    'fr': frFr,
    'de': deDe,
    'tl': tlPh,
    'ms': msMy,
    'id': idId,
    'ar': arSa,
  };
}
