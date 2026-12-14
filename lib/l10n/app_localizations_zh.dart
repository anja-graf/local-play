// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get settings => '设置';

  @override
  String get language => '语言';

  @override
  String get systemDefault => '系统默认';

  @override
  String get appearance => '外观';

  @override
  String get light => '浅色';

  @override
  String get dark => '深色';

  @override
  String get system => '系统';

  @override
  String get soundVibration => '声音与振动';

  @override
  String get sound => '声音';

  @override
  String get vibration => '振动';

  @override
  String get profile => '个人资料';

  @override
  String get playerName => '玩家名称';

  @override
  String get avatar => '头像';

  @override
  String get gamePreferences => '游戏偏好';

  @override
  String get cardBack => '牌背';

  @override
  String get classic => '经典';

  @override
  String get blue => '蓝色';

  @override
  String get red => '红色';

  @override
  String get green => '绿色';

  @override
  String get accessibility => '无障碍';

  @override
  String get textSize => '文字大小';

  @override
  String get highContrast => '高对比度';

  @override
  String get privacy => '隐私';

  @override
  String get camera => '相机';

  @override
  String get cameraAccess => '扫描二维码时将请求相机权限。';

  @override
  String get cameraInfo => '相机信息';

  @override
  String get ok => '确定';

  @override
  String get about => '关于';

  @override
  String get version => '版本 1.0.0';

  @override
  String get licenses => '许可证';

  @override
  String get aboutApp => '关于应用';

  @override
  String get appDescription =>
      '我们是三名计算机科学专业的女生，希望做出有趣的东西，让大家聚在一起。Local Play 是我们在瑞典厄勒布鲁大学参与的一个大学项目的成果。\n\n希望你们享受游戏的乐趣，就像我们享受开发它的过程一样！如果有任何反馈、建议或想法，欢迎随时联系我们。\n\n祝大家玩得开心！';

  @override
  String get enterName => '输入你的名字';

  @override
  String get cancel => '取消';

  @override
  String get save => '保存';

  @override
  String get hostGame => '创建游戏';

  @override
  String get selectGame => '选择游戏';

  @override
  String get playOffline => '无需互联网，一起玩游戏。';

  @override
  String get serverRunning => '服务器正在运行';

  @override
  String get roomOpen => '你的房间保持开放';

  @override
  String get stopServer => '停止服务器';

  @override
  String get stopServerDisconnectInfo => '停止服务器将断开所有已连接玩家的连接。';

  @override
  String get includingBots => '（包括机器人）';

  @override
  String get keepServerQuestion => '保持服务器运行？';

  @override
  String get keepServerInfo => '已连接的玩家无需重新连接即可加入下一场游戏。';

  @override
  String get keepServer => '保留服务器';

  @override
  String get joinLocalPlay => '加入 LocalPlay';

  @override
  String get pleaseWait => '请稍候…';

  @override
  String get startServer => '启动服务器';

  @override
  String get scanWifi => '1. 扫码连接 Wi-Fi';

  @override
  String get openBrowser => '2. 在浏览器中打开游戏';

  @override
  String get websiteQr => '网站二维码';

  @override
  String get mdnsError => '无法启动 mDNS，请使用 IP 地址。';

  @override
  String get noInternet => '出现无互联网连接的提示是正常的。';

  @override
  String get youHost => '你是房主';

  @override
  String get removePlayer => '移除玩家';

  @override
  String get startGame => '开始游戏';

  @override
  String get endGame => '结束游戏？';

  @override
  String get endGameInfo => '这将结束所有玩家的当前回合。';

  @override
  String get endRound => '结束回合';

  @override
  String get backSelection => '返回游戏选择';

  @override
  String get freePlayDescription => '没有强制游戏规则';

  @override
  String get freePlayLobby => '自由游戏没有自动对手，你可以独自尝试。';

  @override
  String get presidentDescription => '经典纸牌 · 尽快出完手牌';

  @override
  String get blackjackDescription => '对抗庄家，选择要牌或停牌';

  @override
  String get blackjackLobby => '庄家自动操作，你可以独自游戏。';

  @override
  String get werewolfDescription => '秘密角色与社交推理';

  @override
  String get unoDescription => '匹配颜色和数字。';

  @override
  String get unoLobby => '机器人会将牌桌补足至两名玩家。';

  @override
  String get ludoDescription => '掷骰子，竞速到终点。';

  @override
  String get ludoLobby => '机器人会将棋局补足至两名玩家。';

  @override
  String get kittensDescription => '避开爆炸猫，成为最后幸存的玩家。';

  @override
  String get kittensLobby => '必要时自动添加机器人。';

  @override
  String errorMessage(String message) {
    return '错误：$message';
  }

  @override
  String networkName(String name) {
    return '网络：$name';
  }

  @override
  String networkPassword(String password) {
    return '密码：$password';
  }

  @override
  String ipFallback(String url) {
    return '备用 IP 地址：$url';
  }

  @override
  String playersCount(int current, int max) {
    return '玩家（$current/$max）';
  }

  @override
  String playersSingle(int count) {
    return '$count 名玩家';
  }

  @override
  String playersRange(int min, int max) {
    return '$min–$max 名玩家';
  }

  @override
  String botsAdded(int count) {
    return '开始时将添加 $count 个机器人。';
  }

  @override
  String startingCards(int count) {
    return '每位玩家的起始手牌数：$count';
  }

  @override
  String presidentLobby(int count) {
    return '机器人会将牌桌补足至 $count 名玩家。';
  }

  @override
  String werewolfLobby(int count) {
    return '机器人会将村庄补足至 $count 名玩家。';
  }

  @override
  String get chooseColour => '选择颜色';

  @override
  String get close => '关闭';

  @override
  String get deselect => '取消选择';

  @override
  String get selectCard => '选择';

  @override
  String get howToPlay => '游戏规则';

  @override
  String get howToPlayTooltip => '游戏规则';

  @override
  String get gotIt => '知道了！';

  @override
  String get botDifficulty => '机器人难度';

  @override
  String get emptyPile => '空';

  @override
  String get noCards => '没有牌';

  @override
  String get drawPileHit => '抽牌堆 · 抽牌';

  @override
  String get drawPile => '抽牌堆';

  @override
  String get yourHand => '你的手牌';

  @override
  String get swipeCard => '向上滑动卡牌即可出牌';

  @override
  String get waitingPlayers => '正在等待其他玩家…';

  @override
  String cardsCount(int count) {
    return '$count 张牌';
  }

  @override
  String cardsSelected(int count) {
    return '已选择 $count 张牌';
  }

  @override
  String get you => '你';

  @override
  String get galleryBots => '机器人';

  @override
  String get galleryAddBot => '添加机器人';

  @override
  String get galleryRemoveBot => '移除机器人';

  @override
  String get galleryHumanPlayers => '真人玩家';

  @override
  String get galleryOtherNames => '又称';

  @override
  String get lobbyTitle => '游戏大厅';

  @override
  String get lobbyPlayers => '玩家';

  @override
  String get lobbyInvite => '邀请玩家';

  @override
  String get lobbyServerOffline => '服务器离线';

  @override
  String get lobbyConnectionDetails => '连接详情';

  @override
  String get lobbyConnected => '已连接';

  @override
  String get lobbyReconnecting => '正在重新连接…';

  @override
  String get lobbyDisconnected => '已断开';

  @override
  String get lobbyReady => '准备开始';

  @override
  String get lobbyCopied => '已复制';

  @override
  String get lobbyShowPassword => '显示密码';

  @override
  String get lobbyHidePassword => '隐藏密码';

  @override
  String get lobbySameAddress => '重新连接时，请打开之前使用的同一地址。';

  @override
  String lobbyNeedsPlayers(int count) {
    return '至少需要 $count 名玩家。';
  }

  @override
  String lobbyTooManyPlayers(int count) {
    return '最多 $count 名玩家。请移除多余玩家。';
  }

  @override
  String get lobbyAddressUnavailable => '没有可用的网址。请重启服务器。';
}
