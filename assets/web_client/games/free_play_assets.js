// All URLs are known, static host assets. Never resolve a path from a player name.
export function freePlayAsset(id, data = {}) {
  if (id === 'back') return freePlayBack(data);
  if (!/^(heart|diamond|club|spade)_(ace|two|three|four|five|six|seven|eight|nine|ten|jack|queen|king)$/.test(id) && !/^joker_(red|black)$/.test(id)) return null;
  const custom = data.cardSet === 'minimal' || /^joker_/.test(id);
  return `/cards/${custom ? 'free_play/' : ''}${id}.svg`;
}
export function freePlayBack(data = {}) {
  return ['blue','red','green'].includes(data.cardBack) ? `/cards/free_play/back_${data.cardBack}.svg` : '/cards/back.svg';
}
