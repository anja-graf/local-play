// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get settings => '設定';

  @override
  String get language => '言語';

  @override
  String get systemDefault => 'システムの既定値';

  @override
  String get appearance => '外観';

  @override
  String get light => 'ライト';

  @override
  String get dark => 'ダーク';

  @override
  String get system => 'システム';

  @override
  String get soundVibration => 'サウンドと振動';

  @override
  String get sound => 'サウンド';

  @override
  String get vibration => '振動';

  @override
  String get profile => 'プロフィール';

  @override
  String get playerName => 'プレイヤー名';

  @override
  String get avatar => 'アバター';

  @override
  String get gamePreferences => 'ゲーム設定';

  @override
  String get cardBack => 'カードの裏面';

  @override
  String get classic => 'クラシック';

  @override
  String get blue => '青';

  @override
  String get red => '赤';

  @override
  String get green => '緑';

  @override
  String get accessibility => 'アクセシビリティ';

  @override
  String get textSize => '文字サイズ';

  @override
  String get highContrast => 'ハイコントラスト';

  @override
  String get privacy => 'プライバシー';

  @override
  String get camera => 'カメラ';

  @override
  String get cameraAccess => 'QRコードを読み取るときにカメラへのアクセスを求めます。';

  @override
  String get cameraInfo => 'カメラ情報';

  @override
  String get ok => 'OK';

  @override
  String get about => '情報';

  @override
  String get version => 'バージョン 1.0.0';

  @override
  String get licenses => 'ライセンス';

  @override
  String get aboutApp => 'アプリについて';

  @override
  String get appDescription =>
      '私たちは、人と人をつなぐ楽しいものを作りたいと思った、コンピューターサイエンスを学ぶ3人の学生です。Local Playは、スウェーデンのエレブルー大学のプロジェクトの一環として開発されました。\n\n私たちが開発を楽しんだのと同じくらい、皆さんにもゲームを楽しんでいただけたら嬉しいです！ご感想、ご提案、アイデアなどがありましたら、お気軽にご連絡ください。\n\nどうぞ楽しく遊んでください！';

  @override
  String get enterName => '名前を入力';

  @override
  String get cancel => 'キャンセル';

  @override
  String get save => '保存';

  @override
  String get hostGame => 'ゲームを作成';

  @override
  String get selectGame => 'ゲームを選択';

  @override
  String get playOffline => 'インターネットなしで一緒に遊ぼう。';

  @override
  String get serverRunning => 'サーバー稼働中';

  @override
  String get roomOpen => 'ルームは開いたままです';

  @override
  String get stopServer => 'サーバーを停止';

  @override
  String get stopServerDisconnectInfo => 'サーバーを停止すると、接続中のすべてのプレイヤーが切断されます。';

  @override
  String get includingBots => '（ボットを含む）';

  @override
  String get keepServerQuestion => 'サーバーを稼働したままにしますか？';

  @override
  String get keepServerInfo => '接続中のプレイヤーは再接続せず次のゲームに参加できます。';

  @override
  String get keepServer => 'サーバーを維持';

  @override
  String get joinLocalPlay => 'LocalPlay に参加';

  @override
  String get pleaseWait => 'お待ちください…';

  @override
  String get startServer => 'サーバーを開始';

  @override
  String get scanWifi => '1. スキャンして Wi-Fi に接続';

  @override
  String get openBrowser => '2. ブラウザでゲームを開く';

  @override
  String get websiteQr => 'ウェブサイトのQRコード';

  @override
  String get mdnsError => 'mDNS を開始できませんでした。IP アドレスを使用してください。';

  @override
  String get noInternet => 'インターネット未接続の警告が表示されても正常です。';

  @override
  String get youHost => 'あなたがホストです';

  @override
  String get removePlayer => 'プレイヤーを削除';

  @override
  String get startGame => 'ゲーム開始';

  @override
  String get endGame => 'ゲームを終了しますか？';

  @override
  String get endGameInfo => '全員の現在のラウンドが終了します。';

  @override
  String get endRound => 'ラウンド終了';

  @override
  String get backSelection => 'ゲーム選択に戻る';

  @override
  String get freePlayDescription => '強制されるゲームルールなし';

  @override
  String get freePlayLobby => 'フリープレイには自動対戦相手がいません。一人で試せます。';

  @override
  String get presidentDescription => 'クラシックカード · 手札をなくそう';

  @override
  String get blackjackDescription => 'ディーラーに対してヒットまたはスタンド';

  @override
  String get blackjackLobby => 'ディーラーは自動です。一人でも遊べます。';

  @override
  String get werewolfDescription => '秘密の役職と推理';

  @override
  String get unoDescription => '色と数字を合わせよう。';

  @override
  String get unoLobby => 'ボットを追加して2人で遊べるようにします。';

  @override
  String get ludoDescription => 'サイコロを振ってゴールを目指そう。';

  @override
  String get ludoLobby => 'ボットを追加して2人で遊べるようにします。';

  @override
  String get kittensDescription => '爆発する子猫を避けて最後まで生き残ろう。';

  @override
  String get kittensLobby => '必要に応じてボットを自動追加します。';

  @override
  String errorMessage(String message) {
    return 'エラー：$message';
  }

  @override
  String networkName(String name) {
    return 'ネットワーク：$name';
  }

  @override
  String networkPassword(String password) {
    return 'パスワード：$password';
  }

  @override
  String ipFallback(String url) {
    return '代替 IP アドレス：$url';
  }

  @override
  String playersCount(int current, int max) {
    return 'プレイヤー（$current/$max）';
  }

  @override
  String playersSingle(int count) {
    return '$count 人';
  }

  @override
  String playersRange(int min, int max) {
    return '$min–$max 人';
  }

  @override
  String botsAdded(int count) {
    return '開始時にボットを $count 人追加します。';
  }

  @override
  String startingCards(int count) {
    return 'プレイヤーごとの初期手札：$count 枚';
  }

  @override
  String presidentLobby(int count) {
    return 'ボットを追加して $count 人にします。';
  }

  @override
  String werewolfLobby(int count) {
    return 'ボットを追加して村を $count 人にします。';
  }

  @override
  String get chooseColour => '色を選択';

  @override
  String get close => '閉じる';

  @override
  String get deselect => '選択解除';

  @override
  String get selectCard => '選択';

  @override
  String get howToPlay => '遊び方';

  @override
  String get howToPlayTooltip => '遊び方';

  @override
  String get gotIt => '了解！';

  @override
  String get botDifficulty => 'ボットの難易度';

  @override
  String get emptyPile => '空';

  @override
  String get noCards => 'カードなし';

  @override
  String get drawPileHit => '山札 · 引く';

  @override
  String get drawPile => '山札';

  @override
  String get yourHand => 'あなたの手札';

  @override
  String get swipeCard => 'カードを上にスワイプして出す';

  @override
  String get waitingPlayers => '他のプレイヤーを待っています…';

  @override
  String cardsCount(int count) {
    return '$count 枚';
  }

  @override
  String cardsSelected(int count) {
    return '$count 枚選択中';
  }

  @override
  String get you => 'あなた';

  @override
  String get galleryBots => 'ボット';

  @override
  String get galleryAddBot => 'ボットを追加';

  @override
  String get galleryRemoveBot => 'ボットを削除';

  @override
  String get galleryHumanPlayers => '人間のプレイヤー';

  @override
  String get galleryOtherNames => '別名';

  @override
  String get lobbyTitle => 'ゲームロビー';

  @override
  String get lobbyPlayers => 'プレイヤー';

  @override
  String get lobbyInvite => 'プレイヤーを招待';

  @override
  String get lobbyServerOffline => 'サーバーはオフライン';

  @override
  String get lobbyConnectionDetails => '接続情報';

  @override
  String get lobbyConnected => '接続済み';

  @override
  String get lobbyReconnecting => '再接続中…';

  @override
  String get lobbyDisconnected => '未接続';

  @override
  String get lobbyReady => 'プレイ準備完了';

  @override
  String get lobbyCopied => 'コピーしました';

  @override
  String get lobbyShowPassword => 'パスワードを表示';

  @override
  String get lobbyHidePassword => 'パスワードを隠す';

  @override
  String get lobbySameAddress => '再接続するには以前と同じアドレスを開いてください。';

  @override
  String lobbyNeedsPlayers(int count) {
    return '少なくとも $count 人のプレイヤーが必要です。';
  }

  @override
  String lobbyTooManyPlayers(int count) {
    return '最大 $count 人です。余分なプレイヤーを削除してください。';
  }

  @override
  String get lobbyAddressUnavailable => 'ウェブアドレスが利用できません。サーバーを再起動してください。';
}
