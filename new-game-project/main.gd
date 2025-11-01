extends Control

const EnemyData = preload("res://scripts/enemy_data.gd")
const EnemyCardScene = preload("res://EnemyMemberCard.tscn")

enum BattleState {
	IDLE,
	PLAYER_TURN,
	ATTACK_TARGETING,
	ENEMY_TURN,
	SKILL_TARGETING,
	ITEM_TARGETING,
	BATTLE_OVER
}

var current_actor: Dictionary = {}
var selected_skill: Dictionary = {}
var state = BattleState.IDLE
var party: Array = []
var enemies: Array = []
var turn_queue: Array = []

@onready var enemy_card_container = $MarginContainer/VBoxContainer/VBoxContainer/EnemyCardContainer
@onready var party_container = $MarginContainer/VBoxContainer/PartyContainer
@onready var enemy_label      = $MarginContainer/VBoxContainer/PartyContainer/EnemyLabel
@onready var info_label       = $MarginContainer/VBoxContainer/InfoLabel
@onready var attack_button    = $MarginContainer/VBoxContainer/HBoxContainers/AttackButton
@onready var items_button  = $MarginContainer/VBoxContainer/HBoxContainers/ItemsButton
@onready var item_popup = $MarginContainer/ItemPopupMenu
@onready var skill_popup      = $MarginContainer/SkillPopupMenu
@onready var skill_button     = $MarginContainer/VBoxContainer/HBoxContainers/SkillButton
@onready var run_button    = $MarginContainer/VBoxContainer/HBoxContainers/RunButton
@onready var enemy_image_container = $MarginContainer/VBoxContainer/VBoxContainer/EnemyImageContainer
@onready var member_cards = [
	$MarginContainer/VBoxContainer/PartyContainer/MemberCard0,
	$MarginContainer/VBoxContainer/PartyContainer/MemberCard1,
	$MarginContainer/VBoxContainer/PartyContainer/MemberCard2,
	$MarginContainer/VBoxContainer/PartyContainer/MemberCard3,
]



func display_enemy_cards():
	# 1) clear old cards
	for child in enemy_card_container.get_children():
		child.queue_free()
	# 2) one column per enemy
	enemy_card_container.columns = enemies.size()

	# 3) build each card inside a CenterContainer
	for i in enemies.size():
		var e = enemies[i]
		if e.hp <= 0:
			continue
# Wrap card + portrait into a VBoxContainer
		var wrapper = VBoxContainer.new()
		wrapper.size_flags_horizontal = Control.SIZE_FILL | Control.SIZE_EXPAND
		wrapper.size_flags_vertical   = Control.SIZE_FILL | Control.SIZE_EXPAND
		wrapper.add_theme_constant_override("separation", 4)

		# 2a) enemy card (shrunken by its own script)
		var card = EnemyCardScene.instantiate()
		card.index = i
		card.set_enemy(e)
		card.focus_mode = Control.FOCUS_NONE
		# fire your existing battle‑logic callback if you need:
		card.pressed.connect(_on_enemy_target_pressed.bind(i))
		wrapper.add_child(card)

		# 2b) portrait underneath
		var btn = TextureButton.new()
		btn.ignore_texture_size = true
		btn.stretch_mode        = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		# give it a fixed minimum so it never collapses
		btn.custom_minimum_size = Vector2(64, 64)
		btn.pressed.connect(_on_enemy_target_pressed.bind(i))
		wrapper.add_child(btn)

		# 3) drop into your grid
		enemy_card_container.add_child(wrapper)

	# 4) force a re‑layout
	enemy_card_container.call_deferred("queue_sort")
	
func _ready():
	randomize()

	# Ensure the enemy grid is underneath
	enemy_image_container.z_index = 0
	# And the party cards container sits above it
	party_container.z_index      = 5

	attack_button.pressed.connect(_on_attack_button_pressed)
	skill_button.pressed.connect(_on_skill_button_pressed)
	run_button.pressed.connect(_on_run_button_pressed)
	skill_popup.id_pressed.connect(_on_skill_selected)
	
		# …existing connects…
	items_button.pressed.connect(_on_items_button_pressed)
	# start with it disabled until your turn
	items_button.disabled = true
	
	load_party()

	for i in range(member_cards.size()):
		var card = member_cards[i]
		card.index = i
		card.pressed.connect(_on_party_card_pressed.bind(i))

	skill_button.disabled = true
	
		# lock the vertical space for cards and portraits:
	
	start_battle()

func load_party():
	party.clear()
	for id in PlayerData.PARTY:
		var member = PlayerData.PARTY[id].duplicate()
		member.hp = member.max_hp
		member.skills = []
		for skill_id in SkillData.SKILLS.keys():
			var skill = SkillData.SKILLS[skill_id]
			if skill.type in member.skill_types:
				member.skills.append(skill_id)
		party.append(member)

func start_battle():
	enemies.clear()
	var enemy_keys = EnemyData.ENEMY_TYPES.keys()
	var num_enemies = randi() % 4 + 1
	for i in num_enemies:
		var random_id = enemy_keys[randi() % enemy_keys.size()]
		var enemy = EnemyData.ENEMY_TYPES[random_id].duplicate()
		enemy.hp = enemy.max_hp
		enemies.append(enemy)

	display_enemy_images()
	display_enemy_cards()
	
	turn_queue = (party + enemies).filter(func(c): return c.hp > 0)
	turn_queue.sort_custom(Callable(self, "sort_by_speed"))

	update_ui()
	info_label.text = "Enemies appeared!"
	await get_tree().create_timer(1.5).timeout

	take_turn()

func sort_by_speed(a: Dictionary, b: Dictionary) -> bool:
	var speed_a = a.get("speed", 0)
	var speed_b = b.get("speed", 0)
	if speed_a == speed_b:
		return randi() % 2 == 0
	return speed_a > speed_b

func display_party_cards():
	for i in range(member_cards.size()):
		var card = member_cards[i]
		if i < party.size():
			card.visible       = true    # make it show up
			card.disabled      = false   # make it clickable
			card.set_selected(false)
			card.z_index   = 10       # draw (and hit-test) on top
		else:
			card.visible       = false   # hide unused slots
	print("🛠 display_party_cards(): vis/disabled =", member_cards.map(func(c): return [c.visible, c.disabled]))
	
		
func take_turn():
	for card in member_cards:
		card.disabled     = true
		card.set_selected(false)

	if state == BattleState.BATTLE_OVER:
		return

	if turn_queue.is_empty():
		turn_queue = (party + enemies).filter(func(c): return c.hp > 0)
		turn_queue.sort_custom(Callable(self, "sort_by_speed"))

	if turn_queue.is_empty():
		return

	var actor = turn_queue.pop_front()
	if actor in party:
		current_actor = actor
		state = BattleState.PLAYER_TURN
		info_label.text = "%s’s turn—attack or use a skill!" % actor.name

		display_party_cards()

		attack_button.disabled = false
		skill_button.disabled  = false
		run_button.disabled    = false
		items_button.disabled  = false


		display_enemy_images()
		display_enemy_cards()
		update_ui()
		return

	# Enemy’s turn
	state = BattleState.ENEMY_TURN
	info_label.text = "%s’s turn…" % actor.name
	await get_tree().create_timer(1.0).timeout
	perform_attack(actor, party[0])

	await _process_status_ticks()

	if party[0].hp <= 0:
		state = BattleState.BATTLE_OVER
		info_label.text = "You were defeated…"
		attack_button.disabled = true
		update_ui()
		return

	attack_button.disabled = true
	skill_button.disabled  = true
	update_ui()
	await get_tree().create_timer(1.0).timeout
	take_turn()

# at the top of your script, make sure you have:

func display_enemy_images():
	# 1) Clear old portraits
	for child in enemy_image_container.get_children():
		child.queue_free()
	# 2) Match columns
	enemy_image_container.columns = enemies.size()

	# 3) Build each portrait inside a CenterContainer
	for i in enemies.size():
		var e = enemies[i]
		if e.hp <= 0:
			continue

		var wrapper = CenterContainer.new()
		wrapper.size_flags_horizontal = Control.SIZE_FILL | Control.SIZE_EXPAND
		wrapper.size_flags_vertical   = Control.SIZE_FILL | Control.SIZE_EXPAND

		var btn = TextureButton.new()
		btn.focus_mode             = Control.FOCUS_NONE
		btn.texture_normal         = load(e.sprite)
		btn.ignore_texture_size    = true
		btn.stretch_mode           = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		btn.size_flags_horizontal  = Control.SIZE_FILL | Control.SIZE_EXPAND
		btn.size_flags_vertical    = Control.SIZE_FILL | Control.SIZE_EXPAND
		btn.custom_minimum_size    = Vector2(100, 100)
		btn.tooltip_text           = "%s\nHP: %d/%d" % [e.name, e.hp, e.max_hp]
		btn.pressed.connect(_on_enemy_target_pressed.bind(i))

		wrapper.add_child(btn)
		enemy_image_container.add_child(wrapper)
	# 4) Force re-layout
	enemy_image_container.call_deferred("queue_sort")


func _on_enemy_target_pressed(idx: int):
	if state != BattleState.ATTACK_TARGETING and state != BattleState.SKILL_TARGETING:
		return

	var target = enemies[idx]
	if target.hp <= 0:
		return

	if state == BattleState.ATTACK_TARGETING:
		perform_attack(current_actor, target)

		if target.hp <= 0:
			enemies.erase(target)
			info_label.text = "You defeated %s!" % target.name
			await get_tree().create_timer(1.0).timeout

		if enemies.size() == 0:
			state = BattleState.BATTLE_OVER
			info_label.text = "All enemies defeated!"
			attack_button.disabled = true
			update_ui()
			return

		_end_player_action()
		return

	if state == BattleState.SKILL_TARGETING:
		_apply_skill(current_actor, target, selected_skill)
		_end_player_action()
		return

func _on_party_card_pressed(idx: int):
	print("🛠 _on_party_card_pressed fired! idx=", idx, " state=", state)
	if state == BattleState.SKILL_TARGETING:
		_apply_skill(current_actor, party[idx], selected_skill)
		_end_player_action()
		return
	elif state == BattleState.PLAYER_TURN:
		current_actor = party[idx]
		info_label.text = "%s selected!" % current_actor.name
		for j in range(member_cards.size()):
			member_cards[j].set_selected(j == idx)
		return

func _on_items_button_pressed():
	if state != BattleState.PLAYER_TURN:
		return
	item_popup.clear()

	# split out consumables & trinkets
	for key in InventoryData.ITEMS.keys():
		var data = InventoryData.ITEMS[key]
		var count = InventoryData.inventory.get(key, 0)
		# only list if player actually has it
		if data.type == "consumable" and count > 0:
			item_popup.add_item("%s ×%d" % [data.name, count], item_popup.get_item_count())
			item_popup.set_item_metadata(item_popup.get_item_count() - 1, key)
		elif data.type == "trinket":
			item_popup.add_item(data.name, item_popup.get_item_count())
			item_popup.set_item_metadata(item_popup.get_item_count() - 1, key)
	item_popup.popup()

func _on_item_selected(idx: int):
	var key = item_popup.get_item_metadata(idx) as String
	var data = InventoryData.ITEMS[key]
	
	if data.has("skill_id"):
		# consume it
		InventoryData.inventory[key] -= 1

		# load the real skill data
		selected_skill = SkillData.SKILLS[data.skill_id]
		state          = BattleState.SKILL_TARGETING
		info_label.text = "%s uses %s! Choose a target…" % [current_actor.name, data.name]

		# re‐use your existing targeting UI:
		display_enemy_images()    # for enemy‐target skills
		display_party_cards()     # for ally‐target skills
		return
	
	match data.type:
		"consumable":
			# consume one
			InventoryData.inventory[key] -= 1
			_use_consumable(current_actor, data)
		"trinket":
			_toggle_trinket(current_actor, data)
	_end_player_action()

func _use_consumable(user: Dictionary, data: Dictionary):
	if data.effect.has("heal"):
		user.hp = min(user.max_hp, user.hp + data.effect.heal)
		info_label.text = "%s uses %s and heals %d HP!" % [user.name, data.name, data.effect.heal]
	elif data.effect.has("restore_mp"):
		user.mp = min(user.max_mp, user.mp + data.effect.restore_mp)
		info_label.text = "%s uses %s and restores %d MP!" % [user.name, data.name, data.effect.restore_mp]
	update_ui()

func _toggle_trinket(user: Dictionary, data: Dictionary):
	# e.g. equip or show a status
	info_label.text = "%s equips %s!" % [user.name, data.name]
	update_ui()


func _on_attack_button_pressed():
	if state != BattleState.PLAYER_TURN:
		return

	state = BattleState.ATTACK_TARGETING
	info_label.text = "Choose an enemy to attack!"
	display_enemy_cards()
	attack_button.disabled = true
	skill_button.disabled  = true

func _on_skill_button_pressed():
	if state != BattleState.PLAYER_TURN:
		return

	skill_popup.clear()
	var idx := 0
	for skill_id in current_actor.skills:
		var data = SkillData.SKILLS[skill_id]
		skill_popup.add_item(data.name, idx)
		skill_popup.set_item_metadata(idx, skill_id)
		idx += 1
	skill_popup.popup()

func _on_skill_selected(idx: int):
	var skill_id       = skill_popup.get_item_metadata(idx) as String
	selected_skill     = SkillData.SKILLS[skill_id]
	state              = BattleState.SKILL_TARGETING
	info_label.text    = "Choose a target for %s" % selected_skill["name"]

	display_enemy_images()
	display_enemy_cards()
	display_party_cards()

	print("🛠 _on_skill_selected(): now state=", state)
	print("   party disabled states after select =", member_cards.map(func(c): return c.disabled))

func _perform_skill_attack(user, enemy, skill):
	var dmg = skill.power + user.attack
	enemy.hp = max(0, enemy.hp - dmg)
	info_label.text = "%s uses %s for %d damage!" % [user.name, skill.name, dmg]
	update_ui()

func _perform_skill_heal(user, ally, skill):
	var heal_amt = skill.power
	ally.hp = min(ally.max_hp, ally.hp + heal_amt)
	info_label.text = "%s casts %s and heals %d HP!" % [user.name, skill.name, heal_amt]
	update_ui()

func get_first_living_enemy():
	for enemy in enemies:
		if enemy.hp > 0:
			return enemy
	return null

func perform_attack(attacker: Dictionary, defender: Dictionary):
	var damage = attacker.attack
	defender.hp -= damage
	defender.hp = max(0, defender.hp)
	info_label.text = "%s attacks for %d damage!" % [attacker.name, damage]
	update_ui()

func update_ui():
	for i in range(member_cards.size()):
		var card = member_cards[i]
		if i < party.size():
			var m = party[i]
			card.member_name = m.name
			card.hp          = m.hp
			card.max_hp      = m.max_hp
			card.mp          = m.get("mp", 0)
			card.max_mp      = m.get("max_mp", 0)
			card._refresh()
			card.visible = true
		else:
			card.visible = false

	var enemy_lines: Array = []
	for enemy in enemies:
		enemy_lines.append("%s HP: %d/%d" % [enemy.name, enemy.hp, enemy.max_hp])
	enemy_label.text = "\n".join(enemy_lines)

func _apply_skill(user: Dictionary, target: Dictionary, skill: Dictionary):
	if skill.type in [SkillData.SkillType.MIGHT, SkillData.SkillType.MAGIC]:
		var dmg = skill.power + user.attack
		target.hp = max(0, target.hp - dmg)
		info_label.text = "%s uses %s on %s for %d damage!" % [user.name, skill.name, target.name, dmg]
	else:
		var amt = skill.power
		target.hp = min(target.max_hp, target.hp + amt)
		info_label.text = "%s casts %s on %s, restoring %d HP!" % [user.name, skill.name, target.name, amt]
		
		 # If this skill inflicts a status…
	if skill.has("status"):
		var status_key = skill.status
		var status_def = StatusData.STATUSES[status_key]
		_apply_status(target, status_key, status_def)
		
	update_ui()

	# Immediately re-show cards so you can chain another heal/skill:
	if state == BattleState.SKILL_TARGETING:
		display_party_cards()

func _apply_status(target: Dictionary, key: String, def: Dictionary):
	if not target.has("statuses"):
		target.statuses = {}
	# copy common fields…
	var inst = {
		"type":        def.type,
		"tick_damage": def.tick_damage,
		# elementals get their own extra trackers:
		 "turns_elapsed": 0,    # for Earth
		"base_damage":   def.tick_damage  # for Fire reference
	}
	target.statuses[key] = inst
	info_label.text += " %s is now %s!" % [target.name, def.name]
	# only apply if they don’t already have it:

func _apply_status_to(key: String, def: Dictionary, target: Dictionary) -> void:
	# ensure the target has a statuses dict
	if not target.has("statuses"):
		target.statuses = {}
	# only add if they don’t already have it
	if not target.statuses.has(key):
		target.statuses[key] = {
			"type":          def.type,
			"tick_damage":   def.tick_damage,
			"turns_elapsed": 0,
			"base_damage":   def.tick_damage
		}
		info_label.text = "%s spreads %s to %s!" % [
			current_actor.name,
			def.name,
			target.name
		]



func _on_run_button_pressed():
	if state != BattleState.PLAYER_TURN:
		return
	# Immediately end the battle:
	state = BattleState.BATTLE_OVER
	info_label.text = "You fled the battle!"
		# disable all controls
	attack_button.disabled = true
	skill_button.disabled  = true
	run_button.disabled    = true
		# optionally clear enemies & party UI
	enemies.clear()
	turn_queue.clear()
	update_ui()
	# (if you want to swap scenes, call `get_tree().change_scene("res://path/to/World.tscn")` here)

func _end_player_action():
	attack_button.disabled = true
	skill_button.disabled  = true
	run_button.disabled    = true
	items_button.disabled  = false
	
	await _process_status_ticks()
	
	await get_tree().create_timer(1.0).timeout
	take_turn()

func _after_enemy_action():
	# call this after you do an enemy’s attack
	_process_status_ticks()
	await get_tree().create_timer(1.0).timeout
	take_turn()
	
func _process_status_ticks() -> void:
	for combatant in (party + enemies):
		if not combatant.has("statuses"):
			continue
		for key in combatant.statuses.keys():
			var inst = combatant.statuses[key]
			var def  = StatusData.STATUSES[key]
			
			match inst.type:
				"Fire":
					# each turn increase by 1
					inst.turns_elapsed += 1
					inst.tick_damage = inst.base_damage + inst.turns_elapsed

				"Water":
					# count how many Water statuses are active
					var water_count = 0
					for c in (party + enemies):
						if c.has("statuses"):
							for k in c.statuses.keys():
								if c.statuses[k].type == "Water":
									water_count += 1
					inst.tick_damage = inst.base_damage * pow(2, water_count)

				"Earth":
					# only activate every 3rd turn
					inst.turns_elapsed += 1
					if inst.turns_elapsed % 3 != 0:
						continue  # skip tick this round

				"Air":
					# pick the same team as this combatant
					var team: Array
					if combatant in party:
						team = party
					else:
						team = enemies

					# spread the status to each ally
					for ally in team:
						_apply_status_to(key, def, ally)
					# then remove Air itself from the original
					combatant.statuses.erase(key)
					continue

				_:
					# default: no extra change
					pass

			# now, if we reach here, inst.tick_damage is how much to apply
			if inst.tick_damage > 0:
				combatant.hp = max(0, combatant.hp - inst.tick_damage)
				info_label.text = "%s suffers %d damage from %s!" % [
				 	combatant.name,
				 	inst.tick_damage,
				 	def.name
				]
				update_ui()
				await get_tree().create_timer(0.75).timeout

func _on_item_popup_menu_id_pressed(id: int) -> void:
	pass # Replace with function body.
