import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:css_flutter/Api/ResponseModels/Subscription/SubscriptionModels.dart';
import 'package:css_flutter/Utils/InjectPackageName.dart';
import 'package:event/event.dart' as value;
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:intl/intl.dart';

class SubscriptionManager {
  static final SubscriptionManager _instance = SubscriptionManager._internal();
  factory SubscriptionManager() => _instance;
  SubscriptionManager._internal();

  final InAppPurchase iap = InAppPurchase.instance;

  bool _isAvailable = false;
  bool _isFromBuySubscription = false;
  List<ProductDetails> _products = [];
  List<PurchaseDetails> _purchases = [];
  String? _subscriptionProductId; // set this via constructor or setter
  PurchaseDetails? purchaseDetails;

  final StreamController<List<PurchaseDetails>> _purchaseController = StreamController.broadcast();
  Stream<List<PurchaseDetails>> get purchaseUpdates => _purchaseController.stream;
  StreamSubscription<List<PurchaseDetails>>? subscription;

  final ValueNotifier<bool> isSubscribed = ValueNotifier(false);

  static bool get isPurchased => _instance.isSubscribed.value;

  /// Call this in your app startup (main or SplashBloc)
  Future<void> init({required String subscriptionProductId}) async {
    _subscriptionProductId = subscriptionProductId;

    _isAvailable = await iap.isAvailable();
    printLog(tag: '_isAvailable', msg: '$_isAvailable');
    if (!_isAvailable) return;

    _listenToPurchases(); // Listen first

    await iap.restorePurchases(); // Restore previously bought products

    // Manually trigger verification after restore in case purchaseStream doesn't emit
    // Give some buffer to allow stream time to push events
    Future.delayed(const Duration(seconds: 1), () {
      _verifyPurchases();
    });

    await _loadProducts();
  }

  /// Load products from the store
  Future<void> _loadProducts() async {
    if (_subscriptionProductId == null) return;

    final ProductDetailsResponse response = await iap.queryProductDetails({_subscriptionProductId!}.toSet());
    if (response.error != null) {
      debugPrint("IAP Error: ${response.error}");
      return;
    }
    Constant.subscriptionDetails = response.productDetails.firstWhereOrNull(
      (product) => product.id == _subscriptionProductId
    );
    _products = response.productDetails;
    /*for (var product in _products) {
      printLog(tag: 'ProductDetails',
          msg: 'ID: ${product.id}, Price: ${product.price}, Description: ${product.description}, Title: ${product.title}, Raw Price: ${product.rawPrice}, Currency Code: ${product.currencyCode}, Currency Symbol: ${product.currencySymbol}'
      );
    }*/
  }

  void printJson(PurchaseDetails product) {
    final Map<String, dynamic> productJson = {
      'purchaseID': product.purchaseID,
      'productID': product.productID,
      'localVerificationData': jsonDecode(product.verificationData.localVerificationData), // decode to remove escapes
      'serverVerificationData': product.verificationData.serverVerificationData,
      'source': product.verificationData.source,
      'transactionDate': product.transactionDate,
      'status': product.status.toString(),
    };
    printLongJson(productJson);
  }

  void printLongJson(Map<String, dynamic> jsonMap) {
    const encoder = JsonEncoder.withIndent('  ');
    final prettyString = encoder.convert(jsonMap);

    const chunkSize = 800;
    for (var i = 0; i < prettyString.length; i += chunkSize) {
      if (kDebugMode) {
        print(prettyString.substring(i, i + chunkSize > prettyString.length
          ? prettyString.length
          : i + chunkSize));
      }
    }
  }

  /// Purchase subscription
  Future<void> buySubscription() async {
    _isFromBuySubscription = true;
    try {
      final product = _products.firstWhere(
        (p) => p.id == _subscriptionProductId,
        orElse: () => throw Exception("Product not found")
      );

      final PurchaseParam purchaseParam = PurchaseParam(productDetails: product);
      await iap.buyNonConsumable(purchaseParam: purchaseParam);
    } catch (e) {
      debugPrint("Purchase error: $e");
    }
  }

  /// Restore previous purchases
  Future<void> restore() async {
    try {
      await iap.restorePurchases();
    } catch (e, st) {
      printLog(tag: "restore purchase catch", msg: "$e $st");
    }
  }

  /// Listen for purchase updates
  void _listenToPurchases() {
    subscription = iap.purchaseStream.listen((List<PurchaseDetails> purchaseDetailsList) async {
      _purchaseController.add(purchaseDetailsList);
      Constant.subscriptionChangesEvent.broadcast(value.Value(Random().nextInt(900000) + 100000));
      _purchases = purchaseDetailsList;
      _verifyPurchases();
    },
    onDone: () {
      subscription!.cancel();
    },
    );
  }

  bool isSubscriptionExpired(PurchaseDetails purchase, Duration planDuration) {
    if (purchase.transactionDate == null) return true; // invalid
    var localData = jsonDecode(purchase.verificationData.localVerificationData);

    final DateTime purchaseDate;

    // iOS uses 'purchaseDate'
    if ((localData['purchaseDate'] != null) && (localData['purchaseDate'] ?? '').toString().isNotEmpty) {
      purchaseDate = DateTime.fromMillisecondsSinceEpoch(localData['purchaseDate']);
      final expiryDate = purchaseDate.add(planDuration);
      return DateTime.now().isAfter(expiryDate);
    }
    // Android uses 'purchaseTime'
    else if ((localData['purchaseTime'] != null) && (localData['purchaseTime'] ?? '').toString().isNotEmpty) {
      purchaseDate = DateTime.fromMillisecondsSinceEpoch((localData['purchaseTime']));
      final expiryDate = purchaseDate.add(planDuration);
      return DateTime.now().isAfter(expiryDate);
    }
    return false;
  }

  /// Verify if subscription is active
  void _verifyPurchases() {
    PurchaseDetails? purchaseDetails = _purchases.firstWhereOrNull((element) {
      return element.productID == _subscriptionProductId &&
          (element.status == PurchaseStatus.purchased ||
              element.status == PurchaseStatus.restored);
    });
    if (purchaseDetails != null) {
      // printLog(tag: "", msg: "purchase time log");
      // printJson(purchaseDetails);
      this.purchaseDetails = purchaseDetails;
      if (isSubscriptionExpired(purchaseDetails, Duration(days: (Constant.subscriptionPlanDetails?.duration ?? 30).toInt()))) {
        // printLog(tag: "isSubscriptionExpired", msg: "");
        // Subscription expired
        isSubscribed.value = false;
        Constant.isAdBlocked = false;
        return;
      }

      //purchase done

      // TODO : Call "completePurchase" function only after verifying the purchase with your backend server
      var localData = jsonDecode(purchaseDetails.verificationData.localVerificationData);
      var isAcknowledged = localData['acknowledged'];
      // TODO : No need to check for "acknowledged" in iOS
      if(Platform.isAndroid && !isAcknowledged) {
        //use for acknowledged purchase
        iap.completePurchase(purchaseDetails);
      }

      isSubscribed.value = true;
      Constant.isAdBlocked = true;
      if (_isFromBuySubscription) {
        AppController.createSubscriptionPlanApi(reqData: getPurchaseSubscriptionReq());
      }
    } else {
      //Not Purchase
      isSubscribed.value = false;
      Constant.isAdBlocked = false;
    }
    printLog(tag: 'isSubscribed.value', msg: '${isSubscribed.value}');
  }

  /// Expose product for UI (e.g., price, description)
  ProductDetails? get subscriptionProduct {
    return _products.firstWhereOrNull((p) => p.id == _subscriptionProductId);
  }

  /// Cleanup
  void dispose() {
    isSubscribed.dispose();
  }

  PurchaseSubscriptionReq getPurchaseSubscriptionReq() {
    var localData = jsonDecode(purchaseDetails!.verificationData.localVerificationData);
    String orderId = '';
    String purchaseToken = '';
    DateTime? purchaseDate;
    bool isAcknowledged = false;
    bool isAutoRenewing = true;

    if (Platform.isIOS && (localData['purchaseDate'] ?? '').toString().isNotEmpty) {
      purchaseDate = DateTime.fromMillisecondsSinceEpoch(localData['purchaseDate']);
      isAcknowledged = true;
      isAutoRenewing = true;
    }
    if (Platform.isAndroid) {
      orderId = localData['orderId'] ?? '';
      purchaseDate = DateTime.fromMillisecondsSinceEpoch((localData['purchaseTime'] ?? ''));
      purchaseToken = localData['purchaseToken'] ?? '';
      isAcknowledged = localData['acknowledged'] ?? false;
      isAutoRenewing = localData['autoRenewing'] ?? false;
    }

    final reqData = PurchaseSubscriptionReq(
      userId: Constant.currentUser?.userId ?? '',
      subscriptionPlanId: Constant.subscriptionPlanDetails?.subscriptionPlanId ?? '',
      orderId: orderId,
      productId: purchaseDetails?.productID ?? '',
      purchaseTime: purchaseDate?.millisecondsSinceEpoch ?? 0,
      purchaseState: purchaseDetails?.status.toString() ?? '',
      source: purchaseDetails?.verificationData.source ?? '',
      purchaseToken: purchaseToken,
      acknowledged: isAcknowledged,
      autoRenewing: isAutoRenewing,
      platform: Platform.isAndroid ? 'android' : (Platform.isIOS ? 'ios' : 'unknown'),
      amount: subscriptionProduct?.rawPrice ?? 0.0,
      currency: subscriptionProduct?.currencyCode ?? '',
    );
    // printLog(tag: "", msg: "printLongJson");
    // printLongJson(reqData.toJson());
    return reqData;
  }

  static String getPlanPurchaseDate() {
    try {
      if (SubscriptionManager().purchaseDetails?.transactionDate == null) {
        return '';
      }

      DateTime purchaseDate;
      var localData = jsonDecode(
        SubscriptionManager().purchaseDetails?.verificationData.localVerificationData ?? '{}',
      );

      if (Platform.isIOS && (localData['purchaseDate'] ?? '').toString().isNotEmpty) {
        // iOS purchaseDate is already in milliseconds
        purchaseDate = DateTime.fromMillisecondsSinceEpoch(localData['purchaseDate']);
      } else {
        // Android uses purchaseTime
        purchaseDate = DateTime.fromMillisecondsSinceEpoch(localData['purchaseTime'] ?? 0);
      }
      purchaseDate.add(Duration(days: 365));

      return DateFormat('dd MMM’yy').format(purchaseDate);
    } catch (e) {
      return '';
    }
  }

}
