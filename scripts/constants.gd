class_name C

enum Suits {club, diamond, heart, spade}
const NB_RANKS := 13
const NB_PLAYERS := 2
const PLAYER_PILE_TYPES = ["stock", "waste", "crapette"]

const CARD_TEXTURE_SIZE := Vector2i(338, 489)
const CARD_RATIO := float(CARD_TEXTURE_SIZE.x) / float(CARD_TEXTURE_SIZE.y)
const DISPLAY_SIZE := Vector2i(1024, 768)
const PILE_MARGIN = 10  # Margin between the piles
const PILE_OFFSET = CARD_TEXTURE_SIZE.x * 0.1  # Offet between cards for tableau piles

#const CARD_RATIO := float(DISPLAY_SIZE.y) / float(6 * CARD_TEXTURE_SIZE.y)
#const CARD_SIZE := CARD_TEXTURE_SIZE / CARD_RATIO
