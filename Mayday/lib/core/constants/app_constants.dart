class AppConstants {
  AppConstants._();

  static const appName = 'Mayday';
  // 默认指向本地开发服务器。
  // Android 模拟器需传 --dart-define=API_BASE_URL=http://10.0.2.2:8000/v1
  // 生产环境传 --dart-define=API_BASE_URL=https://api.mayday.app/v1
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8000/v1',
  );

  // 平台标识
  static const platformXhs = 'xhs';
  static const platformDouyin = 'douyin';
  static const platformWeibo = 'weibo';
  static const platformWechat = 'wechat';
  static const platformManual = 'manual';

  // 帖子分类
  static const categoryFood = 'food';
  static const categoryTravel = 'travel';
  static const categoryLifestyle = 'lifestyle';

  static const allCategories = [categoryFood, categoryTravel, categoryLifestyle];
  static const categoryLabels = {
    categoryFood: '美食',
    categoryTravel: '旅游',
    categoryLifestyle: '生活方式',
  };
}
