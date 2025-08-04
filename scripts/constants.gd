class_name C

enum Suits {club, diamond, heart, spade}
const NB_RANKS := 13
const NB_PLAYERS := 2
const PLAYER_PILE_TYPES = ["stock", "waste", "crapette"]

const CARD_SIZE := Vector2i(338, 489)
const CARD_RATIO := float(CARD_SIZE.x) / float(CARD_SIZE.y)
const DISPLAY_SIZE := Vector2i(1024, 768)
const PILE_MARGIN = 10  # Margin between the piles
const PILE_OFFSET = CARD_SIZE.x * 0.1  # Offet between cards for tableau piles

const BOARD_SIZE := Vector2(
	3*PILE_MARGIN + 2*CARD_SIZE.y + 2*CARD_SIZE.x + (NB_RANKS-1)*PILE_OFFSET,
	5*PILE_MARGIN + 6*CARD_SIZE.y)
const BOARD_RATIO := float(BOARD_SIZE.x) / float(BOARD_SIZE.y)  # =~0.7
