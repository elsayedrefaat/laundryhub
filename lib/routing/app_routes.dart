/// Path constants for every route, so route names are never typed as raw
/// string literals at call sites.
abstract final class AppRoutes {
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const signup = '/signup';
  static const home = '/';
  static const orders = '/orders';
  static const orderDetail = '/orders/detail';
  static const profile = '/profile';
  static const editProfile = '/profile/edit';
  static const language = '/profile/language';
  static const security = '/profile/security';
  static const helpSupport = '/profile/help';
  static const notifications = '/notifications';

  static const createOrderSelectService = '/create-order/select-service';
  static const createOrderBagItems = '/create-order/bag-items';
  static const createOrderSchedule = '/create-order/schedule';
  static const createOrderReview = '/create-order/review';

  static const savedAddresses = '/addresses';
  static const addAddress = '/addresses/new';
}
