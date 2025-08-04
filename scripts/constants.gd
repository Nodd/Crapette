class_name Constants

enum Suits {club, diamond, heart, spade}
const NB_RANKS := 13
const NB_PLAYERS := 2

const CARD_TEXTURE_SIZE := Vector2i(339, 489)
const DISPLAY_SIZE := Vector2i(1024, 768)
const CARD_RATIO := float(DISPLAY_SIZE.y) / float(6 * CARD_TEXTURE_SIZE.y)
const CARD_SIZE := CARD_TEXTURE_SIZE / CARD_RATIO
