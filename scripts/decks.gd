extends Node
class_name Decks

var card_scene := preload("res://scenes/card.tscn")

func deal_cards(board: Board):
	for player in range(C.NB_PLAYERS):
		var deck: Array[Card] = create_deck_for_player(board, player)
		var card: Card
		for i in range(C.NB_SUITS):
			card = deck.pop_back()
			card.face_up = true
			board.add_card(card)
			board.piles["tableau%d%d" % [player, i]].add_card(card)
		for i in range(C.NB_CARDS_CRAPE):
			card = deck.pop_back()
			if i == C.NB_CARDS_CRAPE-1:
				card.face_up = true
			board.add_card(card)
			board.piles["crape%d" % player].add_card(card)
		for i in range(len(deck)):
			card = deck.pop_back()
			board.add_card(card)
			board.piles["stock%d" % player].add_card(card)

func create_deck_for_player(board: Board, player: int) -> Array[Card]:
	var cards: Array[Card] = []
	for suit in C.Suit.values():
		for rank in range(1, C.NB_RANKS+1):
			var card: Card = card_scene.instantiate()
			card.player = player
			card.suit = suit
			card.rank = rank
			Game.drag_start_signal.connect(board.dragslot)
			cards.append(card)
	cards.shuffle()
	return cards

func add_all_cards_for_test(board: Board):
	for player in range(C.NB_PLAYERS):
		for suit in C.Suit.values():
			for rank in range(C.NB_RANKS, 0, -1):
				var card = card_scene.instantiate()
				card.player = player
				card.suit = suit
				card.rank = rank
				card.face_up = false
				board.piles["stock%d" % player].add_card(card)

				Game.drag_start_signal.connect(board.dragslot)
