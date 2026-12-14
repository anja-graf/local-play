// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get settings => 'Ayarlar';

  @override
  String get language => 'Dil';

  @override
  String get systemDefault => 'Sistem dili';

  @override
  String get appearance => 'Görünüm';

  @override
  String get light => 'Açık';

  @override
  String get dark => 'Koyu';

  @override
  String get system => 'Sistem';

  @override
  String get soundVibration => 'Ses ve titreşim';

  @override
  String get sound => 'Ses';

  @override
  String get vibration => 'Titreşim';

  @override
  String get profile => 'Profil';

  @override
  String get playerName => 'Oyuncu adı';

  @override
  String get avatar => 'Avatar';

  @override
  String get gamePreferences => 'Oyun tercihleri';

  @override
  String get cardBack => 'Kart arkası';

  @override
  String get classic => 'Klasik';

  @override
  String get blue => 'Mavi';

  @override
  String get red => 'Kırmızı';

  @override
  String get green => 'Yeşil';

  @override
  String get accessibility => 'Erişilebilirlik';

  @override
  String get textSize => 'Yazı boyutu';

  @override
  String get highContrast => 'Yüksek kontrast';

  @override
  String get privacy => 'Gizlilik';

  @override
  String get camera => 'Kamera';

  @override
  String get cameraAccess => 'QR kodları taranırken kamera erişimi istenir.';

  @override
  String get cameraInfo => 'Kamera bilgisi';

  @override
  String get ok => 'Tamam';

  @override
  String get about => 'Hakkında';

  @override
  String get version => 'Sürüm 1.0.0';

  @override
  String get licenses => 'Lisanslar';

  @override
  String get aboutApp => 'Uygulama hakkında';

  @override
  String get appDescription =>
      'Biz, insanları bir araya getiren eğlenceli bir şey geliştirmek isteyen üç bilgisayar bilimi öğrencisiyiz. Local Play, İsveç’teki Örebro Üniversitesinde bir üniversite projesi kapsamında geliştirildi.\n\nUmarız siz oynarken, bizim geliştirirken aldığımız kadar keyif alırsınız! Geri bildirimleriniz, önerileriniz veya fikirleriniz varsa bizimle iletişime geçmekten çekinmeyin.\n\nİyi eğlenceler!';

  @override
  String get enterName => 'Adınızı girin';

  @override
  String get cancel => 'İptal';

  @override
  String get save => 'Kaydet';

  @override
  String get hostGame => 'Oyun kur';

  @override
  String get selectGame => 'Bir oyun seçin';

  @override
  String get playOffline => 'İnternet olmadan birlikte oynayın.';

  @override
  String get serverRunning => 'Sunucu çalışıyor';

  @override
  String get roomOpen => 'Odanız açık kalır';

  @override
  String get stopServer => 'Sunucuyu durdur';

  @override
  String get stopServerDisconnectInfo =>
      'Sunucuyu durdurmak bağlı tüm oyuncuların bağlantısını kesecektir.';

  @override
  String get includingBots => '(botlar dahil)';

  @override
  String get keepServerQuestion => 'Sunucu çalışmaya devam etsin mi?';

  @override
  String get keepServerInfo =>
      'Bağlı oyuncular yeniden bağlanmadan bir sonraki oyununuza katılabilir.';

  @override
  String get keepServer => 'Sunucuyu açık tut';

  @override
  String get joinLocalPlay => 'LocalPlay’e katıl';

  @override
  String get pleaseWait => 'Lütfen bekleyin…';

  @override
  String get startServer => 'Sunucuyu başlat';

  @override
  String get scanWifi => '1. Wi-Fi ağına katılmak için tarayın';

  @override
  String get openBrowser => '2. Oyunu tarayıcınızda açın';

  @override
  String get websiteQr => 'Web sitesi QR kodu';

  @override
  String get mdnsError => 'mDNS başlatılamadı; IP adresini kullanın.';

  @override
  String get noInternet => '“İnternet bağlantısı yok” uyarısı normaldir.';

  @override
  String get youHost => 'Oyun sahibi sizsiniz';

  @override
  String get removePlayer => 'Oyuncuyu kaldır';

  @override
  String get startGame => 'Oyunu başlat';

  @override
  String get endGame => 'Oyun sonlandırılsın mı?';

  @override
  String get endGameInfo => 'Bu işlem mevcut turu herkes için sonlandırır.';

  @override
  String get endRound => 'Turu bitir';

  @override
  String get backSelection => 'Oyun seçimine dön';

  @override
  String get freePlayDescription => 'Zorunlu oyun kuralları yok';

  @override
  String get freePlayLobby =>
      'Serbest oyunda otomatik rakip yoktur. Tek başınıza deneyebilirsiniz.';

  @override
  String get presidentDescription =>
      'Klasik kartlar · kartlarınızı elden çıkarın';

  @override
  String get blackjackDescription =>
      'Krupiyeye karşı kart çekin veya pas geçin';

  @override
  String get blackjackLobby =>
      'Krupiye otomatik oynar. Tek başınıza oynayabilirsiniz.';

  @override
  String get werewolfDescription => 'Gizli roller ve sosyal çıkarım';

  @override
  String get unoDescription => 'Renkleri ve sayıları eşleştirin.';

  @override
  String get unoLobby => 'Botlar masayı iki oyuncuya tamamlar.';

  @override
  String get ludoDescription => 'Zar atın ve bitişe ilk ulaşan olun.';

  @override
  String get ludoLobby => 'Botlar tahtayı iki oyuncuya tamamlar.';

  @override
  String get kittensDescription =>
      'Patlayan yavru kediden kaçının ve hayatta kalan son oyuncu olun.';

  @override
  String get kittensLobby => 'Gerekirse botlar otomatik olarak eklenir.';

  @override
  String errorMessage(String message) {
    return 'Hata: $message';
  }

  @override
  String networkName(String name) {
    return 'Ağ: $name';
  }

  @override
  String networkPassword(String password) {
    return 'Parola: $password';
  }

  @override
  String ipFallback(String url) {
    return 'Alternatif IP adresi: $url';
  }

  @override
  String playersCount(int current, int max) {
    return 'Oyuncular ($current/$max)';
  }

  @override
  String playersSingle(int count) {
    return '$count oyuncu';
  }

  @override
  String playersRange(int min, int max) {
    return '$min–$max oyuncu';
  }

  @override
  String botsAdded(int count) {
    return 'Başlangıçta $count bot eklenecek.';
  }

  @override
  String startingCards(int count) {
    return 'Oyuncu başına başlangıç kartı: $count';
  }

  @override
  String presidentLobby(int count) {
    return 'Botlar masayı $count oyuncuya tamamlar.';
  }

  @override
  String werewolfLobby(int count) {
    return 'Botlar köyü $count oyuncuya tamamlar.';
  }

  @override
  String get chooseColour => 'Bir renk seçin';

  @override
  String get close => 'Kapat';

  @override
  String get deselect => 'Seçimi kaldır';

  @override
  String get selectCard => 'Seç';

  @override
  String get howToPlay => 'Nasıl oynanır?';

  @override
  String get howToPlayTooltip => 'Nasıl oynanır?';

  @override
  String get gotIt => 'Anladım!';

  @override
  String get botDifficulty => 'Bot zorluğu';

  @override
  String get emptyPile => 'Boş';

  @override
  String get noCards => 'Kart yok';

  @override
  String get drawPileHit => 'Deste · Kart çek';

  @override
  String get drawPile => 'Çekme destesi';

  @override
  String get yourHand => 'Elinizdeki kartlar';

  @override
  String get swipeCard => 'Oynamak için bir kartı yukarı kaydırın';

  @override
  String get waitingPlayers => 'Diğer oyuncular bekleniyor…';

  @override
  String cardsCount(int count) {
    return '$count kart';
  }

  @override
  String cardsSelected(int count) {
    return '$count kart seçildi';
  }

  @override
  String get you => 'siz';

  @override
  String get galleryBots => 'Botlar';

  @override
  String get galleryAddBot => 'Bot ekle';

  @override
  String get galleryRemoveBot => 'Bot kaldır';

  @override
  String get galleryHumanPlayers => 'İnsan oyuncular';

  @override
  String get galleryOtherNames => 'Diğer adları';

  @override
  String get lobbyTitle => 'Oyun lobisi';

  @override
  String get lobbyPlayers => 'Oyuncular';

  @override
  String get lobbyInvite => 'Oyuncu davet et';

  @override
  String get lobbyServerOffline => 'Sunucu çevrimdışı';

  @override
  String get lobbyConnectionDetails => 'Bağlantı ayrıntıları';

  @override
  String get lobbyConnected => 'Bağlandı';

  @override
  String get lobbyReconnecting => 'Yeniden bağlanıyor…';

  @override
  String get lobbyDisconnected => 'Bağlantı kesildi';

  @override
  String get lobbyReady => 'Oynamaya hazır';

  @override
  String get lobbyCopied => 'Kopyalandı';

  @override
  String get lobbyShowPassword => 'Şifreyi göster';

  @override
  String get lobbyHidePassword => 'Şifreyi gizle';

  @override
  String get lobbySameAddress =>
      'Yeniden bağlanmak için daha önce kullandığın adresi aç.';

  @override
  String lobbyNeedsPlayers(int count) {
    return 'En az $count oyuncu gerekli.';
  }

  @override
  String lobbyTooManyPlayers(int count) {
    return 'En fazla $count oyuncu. Fazla oyuncuları çıkar.';
  }

  @override
  String get lobbyAddressUnavailable =>
      'Web adresi mevcut değil. Sunucuyu yeniden başlat.';
}
