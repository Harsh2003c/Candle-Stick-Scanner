part of 'ad_bloc.dart';

sealed class AdState extends Equatable {
  const AdState();
}

final class AdInitial extends AdState {
  @override
  List<Object> get props => [];
}

class AdLoading extends AdState {
  @override
  List<Object> get props => [];
}

class AdLoaded extends AdState {
  final BannerAd bannerAd;

  const AdLoaded({required this.bannerAd});

  @override
  List<Object> get props => [bannerAd];
}

class AdLoadingFailed extends AdState {
  final String? message;

  const AdLoadingFailed({this.message});

  @override
  List<Object> get props => [?message];
}