class TablePlayer {
  final String id;
  final String name;
  final bool bot;
  final String avatar;

  static const supportedAvatars = <String>{
    'person',
    '😀',
    '😎',
    '🐱',
    '🐼',
    '🦊',
    '🌟',
  };

  static String normalizeAvatar(Object? value) =>
      value is String && supportedAvatars.contains(value) ? value : 'person';

  const TablePlayer(
    this.id,
    this.name, {
    this.bot = false,
    this.avatar = 'person',
  });
}
