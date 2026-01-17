import 'package:css_flutter/Blocs/Ads/ad_bloc.dart';
import 'package:css_flutter/Blocs/Authentication/auth_bloc.dart';
import 'package:css_flutter/Blocs/DayBreakOutAnd52Wk/day_break_out_bloc.dart';
import 'package:css_flutter/Blocs/GapUpDown/gap_up_down_bloc.dart';
import 'package:css_flutter/Blocs/Notification/notification_bloc.dart';
import 'package:css_flutter/Blocs/Pattern/pattern_bloc.dart';
import 'package:css_flutter/Blocs/PriceAlerts/price_alerts_bloc.dart';
import 'package:css_flutter/Blocs/TopGainerLoser/top_gainer_loser_bloc.dart';
import 'package:css_flutter/Repositories/Auth/AuthRepo.dart';
import 'package:css_flutter/Repositories/Auth/AuthRepoImpl.dart';
import 'package:css_flutter/Repositories/DayBreakOutAnd52Wk/DayBreakOutRepo.dart';
import 'package:css_flutter/Repositories/DayBreakOutAnd52Wk/DayBreakOutRepoImpl.dart';
import 'package:css_flutter/Repositories/GapUpDown/GapUpDownRepo.dart';
import 'package:css_flutter/Repositories/GapUpDown/GapUpDownRepoImpl.dart';
import 'package:css_flutter/Repositories/Notification/NotificationRepo.dart';
import 'package:css_flutter/Repositories/Notification/NotificationRepoImpl.dart';
import 'package:css_flutter/Repositories/Pattern/PatternRepo.dart';
import 'package:css_flutter/Repositories/Pattern/PatternRepoImpl.dart';
import 'package:css_flutter/Repositories/PriceAlert/PriceAlertRepo.dart';
import 'package:css_flutter/Repositories/PriceAlert/PriceAlertRepoImpl.dart';
import 'package:css_flutter/Repositories/TopGainerLoser/TopGainerLoserRepo.dart';
import 'package:css_flutter/Repositories/TopGainerLoser/TopGainerLoserRepoImpl.dart';
import 'package:css_flutter/Services/AdService.dart';
import 'package:get_it/get_it.dart';

GetIt getIt = GetIt.instance;

void registerDependencies() {
  getIt.registerSingleton<AdService>(AdService());

  getIt.registerFactory<AdBloc>(() => AdBloc());
  getIt.registerFactory<AuthBloc>(() => AuthBloc());
  getIt.registerFactory<PriceAlertsBloc>(() => PriceAlertsBloc());
  getIt.registerFactory<DayBreakOutBloc>(() => DayBreakOutBloc());
  getIt.registerFactory<NotificationBloc>(() => NotificationBloc());
  getIt.registerFactory<TopGainerLoserBloc>(() => TopGainerLoserBloc());
  getIt.registerFactory<GapUpDownBloc>(() => GapUpDownBloc());
  getIt.registerFactory<PatternBloc>(() => PatternBloc());

  getIt.registerFactory<AuthRepo>(() => AuthRepoImpl());
  getIt.registerFactory<PriceAlertRepo>(() => PriceAlertRepoImpl());
  getIt.registerFactory<DayBreakOutRepo>(() => DayBreakOutRepoImpl());
  getIt.registerFactory<NotificationRepo>(() => NotificationRepoImpl());
  getIt.registerFactory<TopGainerLoserRepo>(() => TopGainerLoserRepoImpl());
  getIt.registerFactory<GapUpDownRepo>(() => GapUpDownRepoImpl());
  getIt.registerFactory<PatternRepo>(() => PatternRepoImpl());
}