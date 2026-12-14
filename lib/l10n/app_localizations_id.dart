// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get settings => 'Pengaturan';

  @override
  String get language => 'Bahasa';

  @override
  String get systemDefault => 'Bawaan sistem';

  @override
  String get appearance => 'Tampilan';

  @override
  String get light => 'Terang';

  @override
  String get dark => 'Gelap';

  @override
  String get system => 'Sistem';

  @override
  String get soundVibration => 'Suara dan getaran';

  @override
  String get sound => 'Suara';

  @override
  String get vibration => 'Getaran';

  @override
  String get profile => 'Profil';

  @override
  String get playerName => 'Nama pemain';

  @override
  String get avatar => 'Avatar';

  @override
  String get gamePreferences => 'Preferensi permainan';

  @override
  String get cardBack => 'Bagian belakang kartu';

  @override
  String get classic => 'Klasik';

  @override
  String get blue => 'Biru';

  @override
  String get red => 'Merah';

  @override
  String get green => 'Hijau';

  @override
  String get accessibility => 'Aksesibilitas';

  @override
  String get textSize => 'Ukuran teks';

  @override
  String get highContrast => 'Kontras tinggi';

  @override
  String get privacy => 'Privasi';

  @override
  String get camera => 'Kamera';

  @override
  String get cameraAccess => 'Akses kamera diminta saat memindai kode QR.';

  @override
  String get cameraInfo => 'Info kamera';

  @override
  String get ok => 'OK';

  @override
  String get about => 'Tentang';

  @override
  String get version => 'Versi 1.0.0';

  @override
  String get licenses => 'Lisensi';

  @override
  String get aboutApp => 'Tentang aplikasi';

  @override
  String get appDescription =>
      'Kami adalah tiga mahasiswi ilmu komputer yang ingin membuat sesuatu yang menyenangkan dan dapat menyatukan orang-orang. Local Play dikembangkan sebagai bagian dari proyek universitas di Universitas Örebro, Swedia.\n\nKami berharap kalian menikmati permainan ini sama seperti kami menikmati proses pembuatannya! Jika kalian memiliki masukan, saran, atau ide, jangan ragu untuk menghubungi kami.\n\nSelamat bermain!';

  @override
  String get enterName => 'Masukkan nama Anda';

  @override
  String get cancel => 'Batal';

  @override
  String get save => 'Simpan';

  @override
  String get hostGame => 'Buat permainan';

  @override
  String get selectGame => 'Pilih permainan';

  @override
  String get playOffline => 'Bermain bersama tanpa internet.';

  @override
  String get serverRunning => 'Server berjalan';

  @override
  String get roomOpen => 'Ruangan Anda tetap terbuka';

  @override
  String get stopServer => 'Hentikan server';

  @override
  String get stopServerDisconnectInfo =>
      'Menghentikan server akan memutus koneksi semua pemain yang terhubung.';

  @override
  String get includingBots => '(termasuk bot)';

  @override
  String get keepServerQuestion => 'Biarkan server tetap berjalan?';

  @override
  String get keepServerInfo =>
      'Pemain yang terhubung dapat mengikuti permainan berikutnya tanpa menyambung ulang.';

  @override
  String get keepServer => 'Pertahankan server';

  @override
  String get joinLocalPlay => 'Gabung dengan LocalPlay';

  @override
  String get pleaseWait => 'Mohon tunggu...';

  @override
  String get startServer => 'Mulai server';

  @override
  String get scanWifi => '1. Pindai untuk terhubung ke Wi-Fi';

  @override
  String get openBrowser => '2. Buka permainan di peramban';

  @override
  String get websiteQr => 'Kode QR situs web';

  @override
  String get mdnsError => 'mDNS tidak dapat dimulai. Gunakan alamat IP.';

  @override
  String get noInternet =>
      'Peringatan tidak ada koneksi internet adalah hal normal.';

  @override
  String get youHost => 'Anda adalah tuan rumah';

  @override
  String get removePlayer => 'Hapus pemain';

  @override
  String get startGame => 'Mulai permainan';

  @override
  String get endGame => 'Akhiri permainan?';

  @override
  String get endGameInfo =>
      'Ini akan mengakhiri ronde saat ini bagi semua pemain.';

  @override
  String get endRound => 'Akhiri ronde';

  @override
  String get backSelection => 'Kembali ke pilihan permainan';

  @override
  String get freePlayDescription => 'Tanpa aturan permainan wajib';

  @override
  String get freePlayLobby =>
      'Permainan bebas tidak memiliki lawan otomatis. Anda dapat bereksperimen sendiri.';

  @override
  String get presidentDescription => 'Kartu klasik · habiskan kartu Anda';

  @override
  String get blackjackDescription => 'Ambil kartu atau bertahan melawan bandar';

  @override
  String get blackjackLobby =>
      'Bandar berjalan otomatis. Anda bisa bermain sendiri.';

  @override
  String get werewolfDescription => 'Peran rahasia dan deduksi sosial';

  @override
  String get unoDescription => 'Cocokkan warna dan angka.';

  @override
  String get unoLobby => 'Bot melengkapi meja hingga dua pemain.';

  @override
  String get ludoDescription => 'Lempar dadu dan berlomba menuju garis akhir.';

  @override
  String get ludoLobby => 'Bot melengkapi papan hingga dua pemain.';

  @override
  String get kittensDescription =>
      'Hindari anak kucing yang meledak dan jadilah pemain terakhir yang bertahan.';

  @override
  String get kittensLobby => 'Bot akan ditambahkan otomatis jika diperlukan.';

  @override
  String errorMessage(String message) {
    return 'Kesalahan: $message';
  }

  @override
  String networkName(String name) {
    return 'Jaringan: $name';
  }

  @override
  String networkPassword(String password) {
    return 'Kata sandi: $password';
  }

  @override
  String ipFallback(String url) {
    return 'Alamat IP cadangan: $url';
  }

  @override
  String playersCount(int current, int max) {
    return 'Pemain ($current/$max)';
  }

  @override
  String playersSingle(int count) {
    return '$count pemain';
  }

  @override
  String playersRange(int min, int max) {
    return '$min–$max pemain';
  }

  @override
  String botsAdded(int count) {
    return '$count bot akan ditambahkan saat permainan dimulai.';
  }

  @override
  String startingCards(int count) {
    return 'Kartu awal per pemain: $count';
  }

  @override
  String presidentLobby(int count) {
    return 'Bot melengkapi meja hingga $count pemain.';
  }

  @override
  String werewolfLobby(int count) {
    return 'Bot melengkapi desa hingga $count pemain.';
  }

  @override
  String get chooseColour => 'Pilih warna';

  @override
  String get close => 'Tutup';

  @override
  String get deselect => 'Batalkan pilihan';

  @override
  String get selectCard => 'Pilih';

  @override
  String get howToPlay => 'Cara bermain';

  @override
  String get howToPlayTooltip => 'Cara bermain';

  @override
  String get gotIt => 'Mengerti!';

  @override
  String get botDifficulty => 'Tingkat kesulitan bot';

  @override
  String get emptyPile => 'Kosong';

  @override
  String get noCards => 'Tidak ada kartu';

  @override
  String get drawPileHit => 'Tumpukan ambil · Ambil kartu';

  @override
  String get drawPile => 'Tumpukan ambil';

  @override
  String get yourHand => 'Kartu Anda';

  @override
  String get swipeCard => 'Geser kartu ke atas untuk memainkannya';

  @override
  String get waitingPlayers => 'Menunggu pemain lain…';

  @override
  String cardsCount(int count) {
    return '$count kartu';
  }

  @override
  String cardsSelected(int count) {
    return '$count kartu dipilih';
  }

  @override
  String get you => 'Anda';

  @override
  String get galleryBots => 'Bot';

  @override
  String get galleryAddBot => 'Tambah bot';

  @override
  String get galleryRemoveBot => 'Hapus bot';

  @override
  String get galleryHumanPlayers => 'Pemain manusia';

  @override
  String get galleryOtherNames => 'Juga dikenal sebagai';

  @override
  String get lobbyTitle => 'Lobi permainan';

  @override
  String get lobbyPlayers => 'Pemain';

  @override
  String get lobbyInvite => 'Undang pemain';

  @override
  String get lobbyServerOffline => 'Server offline';

  @override
  String get lobbyConnectionDetails => 'Detail koneksi';

  @override
  String get lobbyConnected => 'Terhubung';

  @override
  String get lobbyReconnecting => 'Menghubungkan kembali…';

  @override
  String get lobbyDisconnected => 'Terputus';

  @override
  String get lobbyReady => 'Siap bermain';

  @override
  String get lobbyCopied => 'Disalin';

  @override
  String get lobbyShowPassword => 'Tampilkan kata sandi';

  @override
  String get lobbyHidePassword => 'Sembunyikan kata sandi';

  @override
  String get lobbySameAddress =>
      'Untuk terhubung kembali, buka alamat yang sama seperti sebelumnya.';

  @override
  String lobbyNeedsPlayers(int count) {
    return 'Diperlukan minimal $count pemain.';
  }

  @override
  String lobbyTooManyPlayers(int count) {
    return 'Maksimal $count pemain. Keluarkan pemain yang berlebih.';
  }

  @override
  String get lobbyAddressUnavailable =>
      'Alamat web tidak tersedia. Mulai ulang server.';
}
