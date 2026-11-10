// The royal rank for a level. The Home screen and the level-up banner
// both need it, so it lives here once.
String getRankName(int level) {
  if (level >= 10) return 'King';
  if (level >= 5) return 'Knight';
  if (level >= 3) return 'Squire';
  return 'Peasant';
}
