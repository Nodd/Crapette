class_name C

enum Suits {club, diamond, heart, spade}
const NB_RANKS := 13
const NB_PLAYERS := 2
const PLAYER_PILE_TYPES = ["stock", "waste", "crapette"]

const CARD_SIZE := Vector2(338, 489)
const CARD_RATIO := CARD_SIZE.x / CARD_SIZE.y
# const DISPLAY_SIZE := Vector2i(1024, 768)
const PILE_MARGIN = 10  # Margin between the piles
const TABLEAU_PILE_OFFSET = 54.16666667  # Offet between cards for tableau piles
const PLAYER_PILE_OFFSET = 3  # Offet between cards for player piles, to indicate pile height

const BOARD_SIZE := Vector2(
	5*PILE_MARGIN + 2*CARD_SIZE.y + 2*(CARD_SIZE.x + (NB_RANKS-1)*TABLEAU_PILE_OFFSET),
	7*PILE_MARGIN + 6*CARD_SIZE.y)
const BOARD_RATIO := BOARD_SIZE.x / BOARD_SIZE.y
