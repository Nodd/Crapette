# Autoloaded as 'C'
extends Node

enum Suit {spade, diamond, club, heart}  # Also defines the foundation piles order
const SUIT_SYMBOL := {
	Suit.spade: "♠",
	Suit.diamond: "♦",
	Suit.club: "♣",
	Suit.heart: "♥",
}
const NB_SUITS := len(Suit)
func suit_str(suit: Suit) -> String:
	return Suit.keys()[suit]

const NB_RANKS := 13
const RANK_SYMBOL := [" ", "A", "2", "3", "4", "5", "6", "7", "8", "9", "0", "J", "Q", "K"]

const NB_CARDS := NB_SUITS * NB_RANKS
const NB_CARDS_CRAPE := 13
const NB_PLAYERS := 2

const CARD_SIZE := Vector2(338, 489)
const CARD_RATIO := CARD_SIZE.x / CARD_SIZE.y
# const DISPLAY_SIZE := Vector2i(1024, 768)
const PILE_MARGIN = 10  # Margin between the piles
const TABLEAU_PILE_OFFSET = 54.16666667  # Offet between cards for tableau piles
const PLAYER_PILE_OFFSET = 2  # Offet between cards for player piles, to indicate pile height
const BOARD_SIZE := Vector2(
	5*PILE_MARGIN + 2*CARD_SIZE.y + 2*(CARD_SIZE.x + (NB_RANKS-1)*TABLEAU_PILE_OFFSET),
	7*PILE_MARGIN + 6*CARD_SIZE.y)
const BOARD_RATIO := BOARD_SIZE.x / BOARD_SIZE.y

# Animations
const MAX_RANDOM_ANGLE = 5  # °
const DEFAULT_MOVE_DURATION = 0.1  # s
const DEFAULT_FLIP_DURATION = 0.3  # s
const CARD_ZOOM_FACTOR = 1.1
