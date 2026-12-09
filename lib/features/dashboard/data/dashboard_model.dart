class Routes {
  Routes._();

  static const splash = '/splash';
  static const login = '/login';
  static const dashboard = '/dashboard';
  static const leads = '/leads';
  static const leadDetails = '/leads/:id';
  static const editLead = '/leads/:id/edit';
  static const profile = '/profile';
  static const editProfile = '/profile/edit';

  static String leadDetailsPath(String id) => '/leads/$id';
  static String editLeadPath(String id) => '/leads/$id/edit';
}