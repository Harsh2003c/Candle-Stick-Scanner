import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:css_flutter/Services/AdService.dart';
import 'package:css_flutter/Utils/Constant.dart';
import 'package:css_flutter/service_locator.dart';
import 'package:equatable/equatable.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

part 'ad_event.dart';
part 'ad_state.dart';

class AdBloc extends Bloc<AdEvent, AdState> {

  final _adService = getIt<AdService>();

  AdBloc() : super(AdInitial()) {
    on<LoadAdEvent>(_onLoadAdEvent);
  }

  FutureOr<void> _onLoadAdEvent(LoadAdEvent event, Emitter<AdState> emit) async {
    emit(AdLoading());
    try {
      BannerAd bannerAd = await _adService.loadBannerAd(
        adUnitId: event.adUnitId,
        bannerAdSize: event.bannerAdSize,
        request: AdRequest()
      );
      emit(AdLoaded(bannerAd: bannerAd));
    } catch (e) {
      emit(AdLoadingFailed(message: e.toString()));
    }
  }

}
