String formatCharacterCount(int count) {
  if (count <= 0) return '0 字';
  if (count >= 10000) {
    final value = count / 10000;
    final digits = value >= 100 ? 0 : 1;
    return '${value.toStringAsFixed(digits)} 万字';
  }
  return '$count 字';
}

String formatDuration(Duration duration) {
  final totalSeconds = duration.inSeconds.clamp(0, 359999);
  final hours = totalSeconds ~/ 3600;
  final minutes = (totalSeconds % 3600) ~/ 60;
  final seconds = totalSeconds % 60;
  if (hours > 0) {
    return '$hours:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
  return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
}

String todayInChinese() {
  final now = DateTime.now();
  const weekdays = ['一', '二', '三', '四', '五', '六', '日'];
  return '${now.month} 月 ${now.day} 日 · 星期${weekdays[now.weekday - 1]}';
}

String greeting() {
  final hour = DateTime.now().hour;
  if (hour < 5) return '夜深了，读一页就睡吧';
  if (hour < 11) return '早安，今天想读点什么';
  if (hour < 14) return '午后，适合躲进故事里';
  if (hour < 18) return '把喧嚣留在书页之外';
  if (hour < 23) return '今晚，陪一个故事到月亮升起';
  return '夜安，愿文字温柔待你';
}

String safeFileName(String title) {
  final cleaned = title
      .replaceAll(RegExp(r'[\\/:*?"<>|]'), '_')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  return cleaned.isEmpty ? '未命名故事' : cleaned;
}
