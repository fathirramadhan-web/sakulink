/// Bilingual (Indonesian and English) copy dictionary for SakuLink.
class AppStrings {
  final String language;

  const AppStrings(this.language);

  bool get isEn => language == 'en';

  T pick<T>(T id, T en) => isEn ? en : id;

  // Header & Navigation
  List<String> get headerPhrases => isEn
      ? const ['SAKULINK', 'SAVE FIRST', 'FIND AGAIN']
      : const ['SAKULINK', 'SIMPAN DULU', 'TEMUKAN LAGI'];

  String get headerCollectionsLabel => pick('KOLEKSI', 'COLLECTIONS');
  String get navHome => 'Home';
  String get navSaved => 'Saved';
  String get navMe => 'Me';
  String get navSettings => 'Settings';

  // Common labels & actions
  String get inbox => pick('Masuk', 'Inbox');
  String get all => pick('Semua', 'All');
  String get cancel => pick('Batal', 'Cancel');
  String get done => pick('Selesai', 'Done');
  String get close => pick('Tutup', 'Close');
  String get back => pick('Kembali', 'Back');
  String get closeNotification => pick('Tutup notifikasi', 'Close notification');
  String get reset => 'Reset';
  String get trash => pick('Sampah', 'Trash');
  String get archive => pick('Arsip', 'Archive');
  String get readLabel => pick('Dibaca', 'Read');
  String get unreadLabel => pick('Belum dibaca', 'Unread');
  String get alreadyReadLabel => pick('Sudah dibaca', 'Read');
  String get favoritesLabel => pick('Favorit', 'Favorites');
  String get defaultBuddyName => pick('Teman Saku', 'Pocket Buddy');
  String get localStorageNotice => pick(
        'Tersimpan lokal di perangkat ini.',
        'Stored locally on this device.',
      );

  // Home screen & CozyRoomScene
  String get createCollection => pick('Buat koleksi', 'New collection');
  String get pasteHintPrompt => pick(
        'Tempel atau ketik tautan di kotak simpan.',
        'Paste or type a link in the save box.',
      );
  String get pasteFromClipboard =>
      pick('Tempel dari papan klip', 'Paste from clipboard');
  String get linkInputHint =>
      pick('Tempel link untuk disimpan...', 'Paste a link to save...');
  String get sendLinkLabel => pick('Kirim tautan', 'Save link');
  String get saveTo => pick('Simpan ke', 'Save to');
  String get findsBadgeTitle => pick('TEMUAN', 'FINDS');
  String get openPocket => pick('buka saku', 'open pocket');
  String get emptyYet => pick('belum ada', 'empty yet');
  String savedTodayCountLabel(int n) => isEn ? '$n today' : '$n hari ini';
  String get sceneButton => pick('Latar', 'Scene');
  String get switchToLightTheme =>
      pick('Aktifkan tema terang', 'Switch to light theme');
  String get switchToDarkTheme =>
      pick('Aktifkan tema gelap', 'Switch to dark theme');
  String buddySemantics(String name) =>
      isEn ? 'Pocket buddy $name' : 'Teman saku $name';
  String get moveLeft => pick('Kiri', 'Left');
  String get moveRight => pick('Kanan', 'Right');
  String get dance => pick('Menari', 'Dance');
  String get dancing => pick('Joget!', 'Groove!');
  String get badgeAlreadySaved => pick('Sudah ada!', 'Already saved!');
  String get badgeAngry => 'Hmph!';
  String get badgeDizzy => pick('Pusing!', 'Dizzy!');

  // Companion mood & interaction messages
  String get moodSleep =>
      pick('Zzz... istirahat sebentar.', 'Zzz... taking a quick nap.');
  String get moodMoveLeft =>
      pick('Tap, tap! Jalan ke kiri.', 'Tap, tap! Stepping left.');
  String get moodMoveRight =>
      pick('Tap, tap! Melangkah ke kanan.', 'Tap, tap! Stepping right.');
  String get moodDanceStart =>
      pick('La la la~ ayo menari!', 'La la la~ let\'s dance!');
  String get moodDanceStop =>
      pick('Huff... seru sekali menari!', 'Whew... dancing is so fun!');
  String get moodIdleReady =>
      pick('Siap menjaga temuan barumu.', 'Ready to guard your new finds.');
  String get moodDizzy => pick(
        'Waaah!! Pusing tujuh keliling! Ampun!!',
        'Whoa!! Totally dizzy! Mercy!!',
      );
  String get moodAngryFirst => pick(
        'Hei! Jangan dicolek terus dong!',
        'Hey! Stop poking me so fast!',
      );
  String get moodAngrySecond => pick(
        'Hmph! Awas ya kalau dilanjut lagi!',
        'Hmph! Watch out if you keep poking!',
      );
  String get moodTapDancing => pick(
        'Asyik! Musiknya bikin semangat!',
        'Nice! This beat keeps me going!',
      );
  String get moodWakeUp => pick(
        'Hai! Ada link menarik hari ini?',
        'Hi! Got any neat links today?',
      );
  String get moodTapHappy => pick(
        'Senang dijaga bersama kamu!',
        'Happy to guard links with you!',
      );
  String get moodPetHappy =>
      pick('Heh... geli tapi nyaman!', 'Hehe... ticklish but cozy!');
  String get moodDuplicate =>
      pick('Eh? Link ini sudah tersimpan!', 'Huh? This link is already saved!');
  String get moodEating => pick(
        'Nyam! Kertas link masuk ke saku!',
        'Nom! Link note tucked into pocket!',
      );
  String get moodSavedHappy => pick(
        'Kenyang! Tersimpan rapi di sakumu.',
        'Full! Neatly tucked in your pocket.',
      );

  // Toast notifications
  String toastBackdropSelected(String label) =>
      isEn ? 'Scene "$label" selected.' : 'Latar "$label" dipilih.';
  String get toastDuplicate => pick(
        'Link sudah ada di sakumu. Menampilkan temuan yang sama.',
        'Link is already in your pocket. Showing the saved find.',
      );
  String toastSavedTo(String dest) =>
      isEn ? 'Saved to $dest.' : 'Tersimpan ke $dest.';
  String toastReadMarked(bool read) => read
      ? pick('Temuan ditandai sudah dibaca.', 'Marked as read.')
      : pick('Temuan ditandai belum dibaca.', 'Marked as unread.');
  String get toastDetailsSaved =>
      pick('Perubahan temuan disimpan.', 'Find details saved.');
  String get toastMoved => pick('Temuan dipindahkan.', 'Find moved.');
  String toastArchived(bool archived) => archived
      ? pick('Temuan dipindahkan ke Arsip.', 'Moved to Archive.')
      : pick('Temuan dikeluarkan dari Arsip.', 'Removed from Archive.');
  String get toastMovedToTrash =>
      pick('1 temuan dipindahkan ke Sampah.', '1 find moved to Trash.');
  String get toastRestoredFromTrash =>
      pick('Temuan dipulihkan dari Sampah.', 'Find restored from Trash.');
  String get toastDeletedForever =>
      pick('Temuan dihapus permanen.', 'Find deleted permanently.');
  String toastBatchMoved(int n) =>
      isEn ? '$n finds moved.' : '$n temuan dipindahkan.';
  String toastBatchArchived(int n) =>
      isEn ? '$n finds archived.' : '$n temuan diarsipkan.';
  String toastBatchUnarchived(int n) => isEn
      ? '$n finds removed from Archive.'
      : '$n temuan dikeluarkan dari Arsip.';
  String toastBatchTrashed(int n) =>
      isEn ? '$n finds moved to Trash.' : '$n temuan dipindahkan ke Sampah.';
  String toastBatchRestored(int n) =>
      isEn ? '$n finds restored.' : '$n temuan dipulihkan.';
  String toastBatchDeletedForever(int n) =>
      isEn ? '$n finds deleted permanently.' : '$n temuan dihapus permanen.';
  String toastTrashEmptied(int n) => isEn
      ? '$n items in Trash deleted permanently.'
      : '$n item di Sampah dihapus permanen.';
  String toastCollectionCreated(String name) =>
      isEn ? 'Collection "$name" created.' : 'Koleksi "$name" dibuat.';
  String get toastCollectionDeleted => pick(
        'Koleksi dihapus. Link dipindahkan ke Masuk.',
        'Collection deleted. Links moved to Inbox.',
      );
  String toastBuddySaved(String name) =>
      isEn ? 'Buddy "$name" saved.' : 'Karakter "$name" disimpan.';
  String toastBackupApplied(int bookmarks, int collections) => isEn
      ? 'Backup applied ($bookmarks links, $collections collections).'
      : 'Cadangan diterapkan ($bookmarks link, $collections koleksi).';
  String get toastCacheCleared => pick(
        'Data cache preview dibersihkan.',
        'Preview cache data cleared.',
      );
  String toastLegacyRestored(int bookmarks, int collections) => isEn
      ? 'Legacy data restored ($bookmarks links, $collections collections).'
      : 'Data lama dipulihkan ($bookmarks link, $collections koleksi).';
  String toastLanguageChanged(String lang) => lang == 'en'
      ? 'Language switched to English.'
      : 'Bahasa diubah ke Indonesia.';
  String get toastBackupExported => pick(
        'File cadangan JSON berhasil disimpan.',
        'JSON backup file saved.',
      );
  String get toastLinkCopied =>
      pick('Link disalin ke papan klip.', 'Link copied to clipboard.');
  String get toastLinkCopiedShort => pick('Link disalin.', 'Link copied.');

  // Saved screen
  String get savedTitle => pick('Rak temuanmu', 'Your shelf');
  String get savedTodayTitle => pick('Disimpan hari ini', 'Saved today');
  String get searchInTrashHint => pick('Cari di Sampah...', 'Search Trash...');
  String get searchFindsHint => pick('Cari temuanmu...', 'Search your finds...');
  String get addNewLinkLabel => pick('Tambah tautan baru', 'Add new link');
  String get clearSearchLabel => pick('Hapus pencarian', 'Clear search');
  String get filterAndSortLabel => pick('Filter dan urutan', 'Filter & sort');
  String get backToFinds => pick('Kembali ke temuan', 'Back to finds');
  String get trashRetentionNote => pick(
        'Dapat dipulihkan selama 30 hari. Salinan kedaluwarsa dibersihkan otomatis oleh mesin penyimpanan lokal.',
        'Recoverable for 30 days. Expired items are cleaned automatically by the local storage engine.',
      );
  String get emptyTrash => pick('Kosongkan Sampah', 'Empty Trash');
  String get archiveNote => pick(
        'Temuan yang kamu arsipkan tetap tersimpan aman di sini.',
        'Finds you archived stay safely stored here.',
      );
  String get newShort => pick('Baru', 'New');
  String linksFoundCount(int n) =>
      isEn ? '$n finds found' : '$n link ditemukan';
  String linksCount(int n) => isEn ? '$n finds' : '$n link';
  String get selectMode => pick('Pilih', 'Select');
  String trashCountLabel(int n) => isEn ? 'Trash · $n' : 'Sampah · $n';
  String get emptyTrashTitle =>
      pick('Sampah masih bersih.', 'Trash is still clean.');
  String get emptyFindsTitle =>
      pick('Belum ada temuan di sini.', 'No finds here yet.');
  String get emptyTrashSub => pick(
        'Link yang kamu hapus akan muncul di sini selama 30 hari.',
        'Links you delete appear here for 30 days.',
      );
  String get emptyFindsSub => pick(
        'Tempel tautan di Home untuk menyimpannya ke rak temuanmu.',
        'Paste a link on Home to save it to your shelf.',
      );
  String selectedCount(int n) => isEn ? '$n selected' : '$n dipilih';
  String get clearSelection => pick('Batal pilih semua', 'Clear selection');
  String get batchMove => pick('Pindahkan', 'Move');
  String get batchUnarchive => pick('Keluarkan', 'Unarchive');
  String get batchArchive => pick('Arsipkan', 'Archive');
  String get batchRestore => pick('Pulihkan', 'Restore');
  String get batchDelete => pick('Hapus', 'Delete');
  String get editGuardian =>
      pick('Ubah penjaga koleksi', 'Edit collection guardian');
  String guardianTitle(String colName) =>
      isEn ? '$colName Guardian' : 'Penjaga $colName';
  String get saveGuardian => pick('Simpan penjaga', 'Save guardian');
  String get deleteCollection => pick('Hapus koleksi', 'Delete collection');
  String get deleteCollectionSub => pick(
        'Bookmark di dalamnya dipindahkan ke Masuk',
        'Bookmarks inside will move to Inbox',
      );
  String sortLabel(String sort) {
    switch (sort) {
      case 'oldest':
        return pick('Terlama', 'Oldest');
      case 'title_asc':
        return pick('Judul A-Z', 'Title A-Z');
      case 'domain_asc':
        return pick('Domain A-Z', 'Domain A-Z');
      case 'newest':
      default:
        return pick('Terbaru', 'Newest');
    }
  }

  String dateBucketLabel(int createdAtMs, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final dt = DateTime.fromMillisecondsSinceEpoch(createdAtMs);
    // Compare calendar dates in UTC so 23-hour DST spring-forward days stay 1 day apart.
    final todayUtc = DateTime.utc(current.year, current.month, current.day);
    final dayUtc = DateTime.utc(dt.year, dt.month, dt.day);
    final diff = todayUtc.difference(dayUtc).inDays;
    if (diff == 0) return pick('Hari ini', 'Today');
    if (diff == 1) return pick('Kemarin', 'Yesterday');
    const monthsId = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    const monthsEn = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final includeYear = dt.year != current.year;
    if (isEn) {
      return includeYear
          ? '${monthsEn[dt.month - 1]} ${dt.day}, ${dt.year}'
          : '${monthsEn[dt.month - 1]} ${dt.day}';
    }
    return includeYear
        ? '${dt.day} ${monthsId[dt.month - 1]} ${dt.year}'
        : '${dt.day} ${monthsId[dt.month - 1]}';
  }

  String shortDate(int epochMs, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final dt = DateTime.fromMillisecondsSinceEpoch(epochMs);
    const monthsId = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    const monthsEn = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final includeYear = dt.year != current.year;
    if (isEn) {
      return includeYear
          ? '${monthsEn[dt.month - 1]} ${dt.day}, ${dt.year}'
          : '${monthsEn[dt.month - 1]} ${dt.day}';
    }
    return includeYear
        ? '${dt.day} ${monthsId[dt.month - 1]} ${dt.year}'
        : '${dt.day} ${monthsId[dt.month - 1]}';
  }

  // Bookmark card semantics
  String get removeFavoriteLabel =>
      pick('Hapus dari favorit', 'Remove from favorites');
  String get markFavoriteLabel => pick('Tandai favorit', 'Mark as favorite');
  String get bookmarkMenuLabel => pick('Menu aksi temuan', 'Find actions menu');

  // Me screen
  String get meTitle => pick('Ringkasanmu', 'Your summary');
  String get statSaved => pick('Tersimpan', 'Saved');
  String get statFavorites => pick('Favorit', 'Favorites');
  String get statCollections => pick('Koleksi', 'Collections');
  String savedTodaySubtitle(int savedToday) => savedToday == 0
      ? pick('Belum ada link baru hari ini', 'No new links today')
      : (isEn
          ? '$savedToday links saved today'
          : '$savedToday link disimpan hari ini');
  String unreadSubtitle(int unread, int totalSaved) {
    if (unread == 0) {
      return totalSaved == 0
          ? pick('Belum ada link tersimpan', 'No saved links yet')
          : pick('Semua link sudah dibaca', 'All links read');
    }
    return isEn ? '$unread unread links' : '$unread link belum dibaca';
  }

  String get archiveRowTitle => pick('Arsip temuan', 'Archived finds');
  String archivedSubtitle(int archived) => archived == 0
      ? pick('Belum ada link diarsipkan', 'No archived links')
      : (isEn
          ? '$archived links stored in archive'
          : '$archived link tersimpan di arsip');

  // Settings screen
  String get editBuddy => pick('Ubah karakter', 'Edit buddy');
  String get homeBuddyTitle => pick('Teman di Home', 'Home Buddy');
  String get saveBuddy => pick('Simpan karakter', 'Save buddy');
  String get randomize => pick('Acak', 'Randomize');
  String get undo => pick('Urungkan', 'Undo');
  String get backdropTitle => pick('Latar belakang', 'Backdrop');
  String get changeBackdrop => pick('Ganti latar', 'Change scene');
  String get appearanceSection => pick('Tampilan', 'Appearance');
  String get themeSystem => pick('Ikuti perangkat', 'System');
  String get themeLight => pick('Terang', 'Light');
  String get themeDark => pick('Gelap', 'Dark');
  String get languageSection => pick('Bahasa', 'Language');
  String get languageId => 'Indonesia';
  String get languageEn => 'English';
  String get soundTitle => pick('Suara karakter', 'Buddy sounds');
  String get soundOnSub => pick(
        'Aktif · nada lembut saat menyentuh',
        'On · gentle chimes when interacting',
      );
  String get offLabel => pick('Nonaktif', 'Off');
  String get hapticsTitle => pick('Getaran sentuh', 'Touch haptics');
  String get hapticsOnSub => pick(
        'Aktif · getaran lembut saat menyentuh karakter',
        'On · gentle feedback when touching buddy',
      );
  String get dataSection => 'Data';
  String get clearCacheTitle =>
      pick('Hapus data cache preview', 'Clear preview cache');
  String get clearCacheSub => pick(
        'Bookmark di perangkat tetap tersimpan',
        'Bookmarks on your device stay saved',
      );
  String get backupTransferTitle =>
      pick('Cadangkan & pindahkan data', 'Backup & transfer data');
  String get backupTransferSub => pick(
        'Panduan pindah HP, buat dan buka cadangan',
        'Device transfer guide, create and open backups',
      );
  String get legacyRecoveryTitle =>
      pick('Pemulihan data lama', 'Legacy data recovery');
  String get legacyRecoverySub => pick(
        'Salinan sumber data sebelum pemulihan terakhir',
        'Source snapshot saved before your last restore',
      );
  String get trashSub =>
      pick('Dapat dipulihkan selama 30 hari', 'Recoverable for 30 days');
  String get privacyPolicyTitle => pick('Kebijakan privasi', 'Privacy policy');
  String get privacyPolicySub => pick(
        'Data perangkat dan layanan preview',
        'Device storage and preview service',
      );

  // Privacy screen
  String get privacyBackLink =>
      pick('Kembali ke SakuLink', 'Back to SakuLink');
  String get privacyHeading =>
      pick('Kebijakan Privasi SakuLink', 'SakuLink Privacy Policy');
  String get privacyUpdated => pick(
        'Diperbarui secara lokal di perangkat Anda',
        'Updated locally on your device',
      );
  String get privacyIntro => pick(
        'SakuLink dirancang dengan prinsip penyimpanan lokal utama. Kebijakan ini menjelaskan cara aplikasi mengelola data Anda dan pengambilan preview tautan.',
        'SakuLink is designed around a local-first storage principle. This policy explains how the app handles your data and link preview fetching.',
      );
  String get privacySection1Title =>
      pick('Data yang disimpan di perangkat', 'Data stored on your device');
  String get privacySection1Body => pick(
        'Bookmark, URL, judul, catatan, folder dan subfolder koleksi, favorit, status baca, arsip, Sampah, serta pengaturan tema dan desain karakter disimpan langsung dalam penyimpanan privat aplikasi di perangkat Anda melalui mesin inti Rust.',
        'Bookmarks, URLs, titles, notes, collection folders and subfolders, favorites, read status, archive, Trash, as well as theme, language, and buddy customization settings are stored directly in private app storage on your device through the Rust core engine.',
      );
  String get privacySection2Title =>
      pick('Pengambilan preview tautan', 'Link preview fetching');
  String get privacySection2Body => pick(
        'Saat Anda menyimpan tautan baru, aplikasi mengambil metadata judul, deskripsi, dan gambar thumbnail langsung dari halaman web tujuan untuk disimpan secara lokal sebagai cache preview. Anda dapat membersihkan cache gambar preview kapan saja melalui menu Settings.',
        'When you save a new link, the app fetches title, description, and thumbnail image metadata directly from the target webpage to store locally as a preview cache. You can clear the cached preview images anytime from Settings.',
      );
  String get privacySection3Title =>
      pick('Cadangan & pemulihan mandiri', 'Self-contained backup & restore');
  String get privacySection3Body => pick(
        'Ekspor dan impor file cadangan JSON sepenuhnya dikelola oleh Anda secara offline. Tidak ada akun, pelacakan iklan, ataupun sinkronisasi paksa ke server pihak ketiga.',
        'Exporting and importing JSON backup files are managed entirely by you offline. There are no accounts, ad tracking, or forced syncing to third-party servers.',
      );

  // Recent findings deck
  String get dismissFindingsLabel => pick('Tutup temuan', 'Close finds');
  String get emptyPocketTitle =>
      pick('Kantongmu masih lapang', 'Your pocket is still roomy');
  String get emptyPocketBody => pick(
        'Tempel link di Home agar karaktermu menyimpannya sebagai kartu saku.',
        'Paste a link on Home so your buddy saves it as a pocket card.',
      );
  String get deckTodayTitle => pick('Temuan hari ini', 'Today\'s finds');
  String get deckPocketTitle => pick('Temuan di kantong', 'Pocket finds');
  String get emptyCountLabel => pick('0 temuan', '0 finds');
  String deckRangeLabel(int start, int end, int total) =>
      isEn ? '$start–$end of $total' : '$start–$end dari $total';
  String get deckShelfShortcut => pick('Rak', 'Shelf');
  String get forLater => pick('Untuk nanti', 'For later');

  // Room backdrop sheet
  String get roomBackdropSheetTitle =>
      pick('Latar belakang karakter', 'Buddy backdrop');
  String get roomBackdropSheetSub => pick(
        'Pilih suasana ruang yang menemani teman sakumu.',
        'Choose the room atmosphere accompanying your pocket buddy.',
      );

  // Destination picker & Create collection sheets
  String get saveLinkToTitle => pick('Simpan link ke', 'Save link to');
  String get saveLinkToSub => pick(
        'Pilih tempat untuk link berikutnya.',
        'Choose a destination for your next link.',
      );
  String inboxCountSub(int count) => isEn
      ? 'No collection · $count bookmarks'
      : 'Tanpa koleksi · $count bookmark';
  String collectionCountSub(int count) =>
      isEn ? '$count bookmarks' : '$count bookmark';
  String subfolderCountSub(String parentName, int count) => isEn
      ? 'Subfolder of $parentName · $count bookmarks'
      : 'Subfolder $parentName · $count bookmark';
  String get createNewCollectionRow =>
      pick('Buat koleksi baru', 'Create new collection');
  String get newCollectionSheetTitle =>
      pick('Koleksi baru', 'New collection');
  String get newCollectionSheetSub => pick(
        'Satu tempat untuk ide yang saling terhubung.',
        'One place for connected ideas.',
      );
  String get collectionNameLabel => pick('Nama koleksi', 'Collection name');
  String get collectionNameHint => pick(
        'Misalnya: Inspirasi akhir pekan',
        'For example: Weekend inspiration',
      );
  String get folderLocationLabel => pick('Lokasi folder', 'Folder location');
  String get mainFolderOption =>
      pick('Folder utama (Saved)', 'Main folder (Saved)');
  String subfolderOption(String name) =>
      isEn ? 'Subfolder in "$name"' : 'Subfolder di "$name"';
  String get maxTwoLevelsNote => pick(
        'Maksimal dua tingkat: folder utama dan subfolder.',
        'Maximum two levels: main folder and subfolder.',
      );
  String get collectionGuardianLabel =>
      pick('Penjaga koleksi', 'Collection guardian');
  String get changeGuardian => pick('Ubah penjaga', 'Change guardian');
  String get savedAfterCreateNote => pick(
        'Perubahan tersimpan setelah kamu menekan Buat koleksi.',
        'Changes are saved after you tap Create collection.',
      );
  String get useGuardian => pick('Gunakan penjaga', 'Use guardian');

  // Bookmark actions, Edit & Move sheets
  String get openLink => pick('Buka link', 'Open link');
  String get copyLink => pick('Salin link', 'Copy link');
  String get editDetails => pick('Edit detail', 'Edit details');
  String get moveCollection => pick('Pindah koleksi', 'Move collection');
  String get markUnread => pick('Tandai belum dibaca', 'Mark as unread');
  String get markRead => pick('Tandai sudah dibaca', 'Mark as read');
  String get removeFromArchive =>
      pick('Keluarkan dari arsip', 'Remove from archive');
  String get moveToTrash => pick('Pindahkan ke Sampah', 'Move to Trash');
  String get restoreFind => pick('Pulihkan temuan', 'Restore find');
  String get deleteForever => pick('Hapus permanen', 'Delete permanently');
  String get findDetailsTitle => pick('Detail temuan', 'Find details');
  String get titleFieldLabel => pick('Judul', 'Title');
  String get linkFieldLabel => pick('Link', 'Link');
  String get tapToCopyLink =>
      pick('Sentuh untuk menyalin link', 'Tap to copy link');
  String get collectionFieldLabel => pick('Koleksi', 'Collection');
  String get noteFieldLabel => pick('Catatan', 'Note');
  String get noteHint => pick(
        'Apa yang menarik dari link ini?',
        'What is interesting about this link?',
      );
  String get unarchiveShort => pick('Batal arsip', 'Unarchive');
  String get saveChanges => pick('Simpan perubahan', 'Save changes');
  String get moveToCollectionTitle =>
      pick('Pindah ke koleksi', 'Move to collection');

  // Duplicate showcase sheet
  String get duplicateBadge =>
      pick('Link sudah ada di sakumu', 'Already in your pocket');
  String get duplicateSub => pick(
        'Link yang sama tidak disimpan ulang agar rakmu tetap rapi.',
        'Duplicate links are skipped to keep your shelf tidy.',
      );
  String get viewInShelf => pick('Lihat di Rak', 'View on Shelf');

  // Filter & Sort sheet
  String get filterEyebrow =>
      pick('SESUAI CARA KAMU MENCARI', 'FIND IT YOUR WAY');
  String get filterSheetTitle => pick('Filter & urutan', 'Filter & sort');
  String get showLabel => pick('Tampilkan', 'Show');
  String allBookmarksCount(int n) =>
      isEn ? 'All bookmarks ($n)' : 'Semua bookmark ($n)';
  String inboxFilterCount(int n) => isEn ? 'Inbox ($n)' : 'Masuk ($n)';
  String todayFilterCount(int n) =>
      isEn ? 'Saved today ($n)' : 'Disimpan hari ini ($n)';
  String archiveFilterCount(int n) => isEn ? 'Archive ($n)' : 'Arsip ($n)';
  String trashFilterCount(int n) => isEn ? 'Trash ($n)' : 'Sampah ($n)';
  String get findStatusLabel => pick('Status temuan', 'Find status');
  String get sortLabelHeading => pick('Urutkan', 'Sort by');
  String viewLinksButton(int n) => isEn ? 'View $n links' : 'Lihat $n link';

  // Data dialogs & Backup sheet
  String get clearPreviewDialogTitle =>
      pick('Hapus data preview?', 'Clear preview data?');
  String get clearPreviewDialogBody => pick(
        'Cache gambar thumbnail dan berkas preview sementara akan dibersihkan dari perangkat. Bookmark, koleksi, catatan, dan pengaturan karakter kamu tetap tersimpan dengan aman.',
        'Cached thumbnail images and temporary preview files will be removed from your device. Your bookmarks, collections, notes, and buddy settings remain safely stored.',
      );
  String get clearCacheButton => pick('Bersihkan cache', 'Clear cache');
  String get emptyTrashDialogTitle =>
      pick('Kosongkan Sampah?', 'Empty Trash?');
  String emptyTrashDialogBody(int count) => isEn
      ? '$count finds in Trash will be permanently deleted and cannot be recovered.'
      : '$count temuan di Sampah akan dihapus permanen dan tidak dapat dipulihkan kembali.';
  String get legacyDialogTitle =>
      pick('Pemulihan data lama', 'Legacy data recovery');
  String get legacyDialogBody => pick(
        'Salinan sumber lama disimpan terpisah dari temuanmu setiap kali kamu menerapkan file cadangan baru. Salinan ini tersimpan lokal di perangkat ini.',
        'A backup snapshot of your previous data is saved separately each time you apply a backup file. This snapshot is stored locally on your device.',
      );
  String legacySnapshotAvailable(int bms, int cols) => isEn
      ? 'A snapshot from before your last restore is available ($bms links, $cols collections).'
      : 'Tersedia salinan data sebelum pemulihan terakhir ($bms link, $cols koleksi).';
  String get legacySnapshotEmpty => pick(
        'Belum ada sumber data lama yang disimpan. Untuk pindah HP, buka Cadangkan & pindahkan data di Settings, lalu pilih Buat file cadangan.',
        'No previous snapshot is saved yet. To switch phones, open Backup & transfer data in Settings and choose Create backup file.',
      );
  String get restoreSnapshotButton =>
      pick('Pulihkan salinan', 'Restore snapshot');

  String get backupSheetHeading =>
      pick('Cadangkan &\npindahkan data', 'Backup &\ntransfer data');
  String get backupSheetIntro => pick(
        'Temuanmu tersimpan di perangkat ini. Untuk pindah HP, simpan file cadangan dan buka file tersebut di HP baru. Belum ada sinkronisasi otomatis antarperangkat.',
        'Your finds are stored on this device. To move to a new phone, save a backup file and open it on the new phone. Automatic cross-device sync is not used.',
      );
  String get backupPreviewTitle =>
      pick('Tinjauan file cadangan', 'Backup file preview');
  String backupPreviewSummary(int bms, int cols, String companion) => isEn
      ? '$bms links · $cols collections · Buddy "$companion"'
      : '$bms link · $cols koleksi · Teman "$companion"';
  String get mergeButton => pick('Gabungkan', 'Merge');
  String get replaceAllButton => pick('Ganti semua', 'Replace all');
  String get invalidBackupFile =>
      pick('File cadangan tidak valid.', 'Invalid backup file.');
  String get createBackupTitle =>
      pick('Buat file cadangan', 'Create backup file');
  String get createBackupSub =>
      pick('Di HP lama · simpan file JSON', 'On old phone · save JSON file');
  String get openBackupTitle => pick('Buka file cadangan', 'Open backup file');
  String get openBackupSub => pick(
        'Di HP baru · tinjau sebelum disimpan',
        'On new phone · preview before saving',
      );
  String get transferStepsTitle =>
      pick('Pindah HP dalam 3 langkah', 'Transfer devices in 3 steps');
  String get step1Title =>
      pick('1. Buat cadangan di HP lama', '1. Create a backup on your old phone');
  String get step1Body => pick(
        'Tekan Buat file cadangan, lalu pilih tempat menyimpan file .json. Pastikan file sudah selesai ditulis.',
        'Tap Create backup file, then choose where to save the .json file. Wait until the file finishes writing.',
      );
  String get step2Title =>
      pick('2. Pindahkan file cadangan', '2. Transfer the backup file');
  String get step2Body => pick(
        'Kirim file .json tersebut ke HP baru lewat penyimpanan cloud, kabel data, atau berbagi lokal.',
        'Send the .json file to your new phone via cloud storage, USB cable, or local sharing.',
      );
  String get step3Title =>
      pick('3. Buka dan tinjau di HP baru', '3. Open and preview on your new phone');
  String get step3Body => pick(
        'Tekan Buka file cadangan di HP baru, periksa ringkasan link dan koleksi, lalu pilih Gabungkan atau Ganti semua.',
        'Tap Open backup file on your new phone, inspect the links and collections summary, then choose Merge or Replace all.',
      );

  // Companion Studio sheet
  String get chooseBuddyTab => pick('Pilih teman', 'Pick a buddy');
  String get customizeBuddyTab => pick('Racik sendiri', 'Customize');
  String get chooseBuddyHint => pick(
        'Pilih teman untuk Home atau penjaga koleksi. Tampilannya bisa kamu racik ulang kapan saja.',
        'Pick a buddy for Home or a collection guardian. You can customize it anytime.',
      );
  String get buddyNameLabel => pick('Nama karakter', 'Buddy name');
  String get partBody => pick('Badan', 'Body');
  String get partEyes => pick('Mata', 'Eyes');
  String get partAccessory => pick('Aksesori', 'Accessory');
  String get partColor => pick('Warna', 'Color');
  String get partTexture => pick('Tekstur', 'Texture');

  String shapeLabel(String id) {
    switch (id) {
      case 'kantong':
        return pick('Kantong', 'Pocket');
      case 'kendi':
        return pick('Kendi', 'Pot');
      case 'jamur':
        return pick('Jamur', 'Mushroom');
      case 'kapsul':
        return pick('Kapsul', 'Capsule');
      case 'lentera':
        return pick('Lentera', 'Lantern');
      case 'kaktus':
        return pick('Kaktus', 'Cactus');
      default:
        return id;
    }
  }

  String eyeLabel(String id) {
    switch (id) {
      case 'kancing':
        return pick('Kancing', 'Button');
      case 'berbinar':
        return pick('Berbinar', 'Sparkly');
      case 'mengantuk':
        return pick('Mengantuk', 'Sleepy');
      case 'ceria':
        return pick('Ceria', 'Cheerful');
      case 'bintang':
        return pick('Bintang', 'Starry');
      default:
        return id;
    }
  }

  String accessoryLabel(String id) {
    switch (id) {
      case 'tunas':
        return pick('Tunas', 'Sprout');
      case 'bunga':
        return pick('Bunga', 'Flower');
      case 'baret':
        return pick('Baret', 'Beret');
      case 'mahkota':
        return pick('Mahkota', 'Crown');
      case 'embun':
        return pick('Embun', 'Antenna');
      case 'kacamata':
        return pick('Kacamata', 'Glasses');
      default:
        return id;
    }
  }

  String colorLabel(String id) {
    switch (id) {
      case 'sage':
        return 'Sage';
      case 'terakota':
        return pick('Terakota', 'Terracotta');
      case 'kuning':
        return pick('Kunyit', 'Turmeric');
      case 'lumut':
        return pick('Lumut', 'Moss');
      case 'lembayung':
        return pick('Rosela', 'Roselle');
      case 'pasir':
        return pick('Pasir', 'Sand');
      default:
        return id;
    }
  }

  String textureLabel(String id) {
    switch (id) {
      case 'halus':
        return pick('Halus', 'Smooth');
      case 'tanah_liat':
        return pick('Tanah Liat', 'Clay');
      case 'kanvas':
        return pick('Kanvas', 'Canvas');
      case 'terrazzo':
        return 'Terrazzo';
      default:
        return id;
    }
  }

  /// Translates error messages produced by Rust FFI when English is active.
  String localizeError(String raw) {
    final cleaned = raw.replaceFirst('Bad state: ', '').trim();
    if (!isEn) return cleaned;
    const exactMap = {
      'URL tidak boleh kosong': 'URL cannot be empty',
      'Format tautan tidak valid': 'Invalid link format',
      'Gunakan tautan http atau https': 'Use an http or https link',
      'Nama koleksi tidak boleh kosong': 'Collection name cannot be empty',
      'Folder induk tidak ditemukan': 'Parent folder not found',
      'Maksimal dua tingkat folder': 'Maximum two folder levels allowed',
      'Format file cadangan tidak dikenali': 'Unrecognized backup file format',
      'Format file cadangan tidak sesuai': 'Backup file format does not match',
      'Belum ada sumber data lama yang tersimpan':
          'No previous snapshot is saved yet',
      'Temuan tidak ditemukan': 'Find not found',
      'Pointer string kosong': 'Empty string pointer',
      'String UTF-8 tidak valid': 'Invalid UTF-8 string',
    };
    if (exactMap.containsKey(cleaned)) return exactMap[cleaned]!;
    const prefixMap = {
      'File JSON tidak valid:': 'Invalid JSON file:',
      'File cadangan tidak valid:': 'Invalid backup file:',
      'Gagal memulihkan data lama:': 'Failed to restore legacy data:',
      'Gagal membuat cadangan:': 'Failed to create backup:',
      'Query tidak valid:': 'Invalid query:',
      'Request tidak valid:': 'Invalid request:',
      'Gagal membuat folder data:': 'Failed to create data folder:',
      'Gagal membaca data:': 'Failed to read data:',
      'Gagal serialisasi:': 'Serialization failed:',
      'Gagal menulis file sementara:': 'Failed to write temporary file:',
      'Gagal menyimpan data:': 'Failed to save data:',
    };
    for (final entry in prefixMap.entries) {
      if (cleaned.startsWith(entry.key)) {
        return cleaned.replaceFirst(entry.key, entry.value);
      }
    }
    return cleaned;
  }
}
