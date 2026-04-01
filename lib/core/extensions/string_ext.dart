extension StringExt on String {
  String get initials {
    final parts = trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length.clamp(0, 2)).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String truncate(int maxLength, {String ellipsis = '…'}) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength)}$ellipsis';
  }

  bool get isValidMatrixId =>
      RegExp(r'^@[a-zA-Z0-9._=\-/]+:[a-zA-Z0-9.\-]+$').hasMatch(this);

  bool get isValidHomeserver {
    final clean = startsWith('http') ? this : 'https://$this';
    return Uri.tryParse(clean)?.hasAuthority ?? false;
  }

  String get asHomeserverUrl {
    if (startsWith('http://') || startsWith('https://')) return this;
    return 'https://$this';
  }

  String get displayableRoomName {
    if (isEmpty) return 'Безымянный чат';
    return this;
  }
}
