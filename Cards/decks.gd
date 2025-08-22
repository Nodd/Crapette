extends Node
class_name Decks

var card_scene := preload("card.tscn")

func create_card(player: int, suit: C.Suit, rank: int, face_up:=false) -> Card:
	var card: Card = card_scene.instantiate()
	card.player = player
	card.suit = suit
	card.rank = rank
	card.face_up = face_up
	return card

func create_deck_for_player(player: int) -> Array[Card]:
	var cards: Array[Card] = []
	for suit: C.Suit in C.Suit.values():
		for rank in range(1, C.NB_RANKS+1):
			cards.append(create_card(player, suit, rank))
	cards.shuffle()
	return cards

func add_card(card: Card, board: Board, pile_id: String) -> void:
	board.add_card(card)
	board.piles[pile_id].add_card(card)

func deal_cards(board: Board) -> void:
	for player in range(C.NB_PLAYERS):
		var deck := create_deck_for_player(player)
		var card: Card
		for i in range(C.NB_SUITS):
			card = deck.pop_back()
			card.face_up = true
			add_card(card, board, "tableau%d%d" % [player, i])
		for i in range(C.NB_CARDS_CRAPE):
			card = deck.pop_back()
			if i == C.NB_CARDS_CRAPE-1:
				card.face_up = true
			add_card(card, board, "crape%d" % player)
		for i in range(len(deck)):
			card = deck.pop_back()
			add_card(card, board, "stock%d" % player)

func add_cards_for_test(board: Board) -> void:
	for player in range(C.NB_PLAYERS):
		var card := create_card(player, C.Suit.spade, 1)
		card.face_up = true
		add_card(card, board, "crape%d" % player)
		for suit: C.Suit in C.Suit.values():
			for rank in range(C.NB_RANKS-11, 0, -1):
				card = create_card(player, suit, rank)
				add_card(card, board, "stock%d" % player)
