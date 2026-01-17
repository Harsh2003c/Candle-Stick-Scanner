part of 'ad_bloc.dart';

sealed class AdEvent extends Equatable {
  const AdEvent();
}

class LoadAdEvent extends AdEvent {
  final String adUnitId;
  final BannerAdSize bannerAdSize;

  const LoadAdEvent({
    required this.adUnitId,
    required this.bannerAdSize,
  });

  @override
  List<Object> get props => [adUnitId];
}