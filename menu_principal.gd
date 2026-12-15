extends Node2D

var timer_musique : Timer = null
var index_note : int = 0

# Variables d'animations avancées
var temps_ecoule : float = 0.0
var etoiles : Array = []
var cometes : Array = []
var elements_orbitaux : Array = []
var etincelles_cyber : Array = []

# Effet Parallaxe Souris/Touch
var decalage_parallaxe : Vector2 = Vector2.ZERO

# Effet Glitch & Brillance
var timer_glitch : float = 0.0
var en_glitch : bool = false
var balayage_lumiere_bouton : float = -0.5

# Données de record
var record_terre : int = 1
var record_plon : int = 1

func _ready():
	_charger_records_pour_menu()

	# Musique de fond
	timer_musique = Timer.new()
	timer_musique.wait_time = 0.30
	timer_musique.autostart = true
	timer_musique.timeout.connect(_jouer_note_menu)
	add_child(timer_musique)

	# 1. Étoiles
	for i in range(50):
		etoiles.append({
			"pos": Vector2(randf_range(10, 530), randf_range(10, 600)),
			"taille": randf_range(1.0, 3.0),
			"vitesse": randf_range(1.5, 4.0),
			"decalage": randf_range(0.0, TAU)
		})

	# 2. Étincelles Cyber Électriques (Montantes)
	for i in range(30):
		etincelles_cyber.append({
			"pos": Vector2(randf_range(10, 530), randf_range(400, 950)),
			"vitesse": randf_range(40.0, 110.0),
			"taille": randf_range(2.0, 5.0),
			"couleur": Color(0.2, 0.9, 1.0) if randf() > 0.5 else Color(1.0, 0.8, 0.2)
		})

	# 3. Comètes
	for i in range(4):
		_reinitialiser_comete(i)

	# 4. Éléments en orbite large
	var emojiss = ["💵", "💎", "⚡", "🔩", "🧱", "🚀", "💰", "🔮"]
	for i in range(emojiss.size()):
		elements_orbitaux.append({
			"emoji": emojiss[i],
			"angle": (TAU / emojiss.size()) * i,
			"rayon_x": 235.0,
			"rayon_y": 105.0,
			"vitesse": 0.75
		})

	_creer_interface_arcade()

func _reinitialiser_comete(index: int):
	var c = {
		"pos": Vector2(randf_range(-50, 350), randf_range(-50, 150)),
		"vitesse": Vector2(randf_range(350, 550), randf_range(350, 550)),
		"longueur": randf_range(70, 130),
		"couleur": Color(1.0, randf_range(0.3, 0.9), 0.2, 0.85)
	}
	if index < cometes.size(): cometes[index] = c
	else: cometes.append(c)

func _process(delta):
	temps_ecoule += delta

	# 1. Calcul du parallaxe doux selon le pointeur
	var pos_souris = get_global_mouse_position()
	var cible_parallaxe = (pos_souris - Vector2(270, 480)) * 0.03
	decalage_parallaxe = decalage_parallaxe.lerp(cible_parallaxe, delta * 4.0)

	# 2. Logique du Glitch aléatoire du titre
	timer_glitch += delta
	if timer_glitch >= 2.5: # Déclenche un Glitch toutes les 2.5 secondes
		en_glitch = true
		if timer_glitch >= 2.7:
			en_glitch = false
			timer_glitch = 0.0

	# 3. Balayage lumineux sur le bouton
	balayage_lumiere_bouton += delta * 0.8
	if balayage_lumiere_bouton > 1.8:
		balayage_lumiere_bouton = -0.5

	# 4. Comètes
	for i in range(cometes.size()):
		cometes[i]["pos"] += cometes[i]["vitesse"] * delta
		if cometes[i]["pos"].x > 600 or cometes[i]["pos"].y > 1000:
			_reinitialiser_comete(i)

	# 5. Étincelles Cyber
	for p in etincelles_cyber:
		p["pos"].y -= p["vitesse"] * delta
		if p["pos"].y < 40:
			p["pos"].y = 950
			p["pos"].x = randf_range(10, 530)

	# 6. Orbites
	for elem in elements_orbitaux:
		elem["angle"] += elem["vitesse"] * delta

	# 7. Pulsation du bouton JOUER
	var btn_j = get_node_or_null("ConteneurUI/BoutonJouer")
	if btn_j:
		var scale_b = 1.0 + sin(temps_ecoule * 5.0) * 0.03
		btn_j.scale = Vector2(scale_b, scale_b)
		btn_j.pivot_offset = btn_j.size / 2.0

	# Animation visuelle du titre Glitch
	var lbl_t = get_node_or_null("ConteneurUI/CadreTitre/LabelTitre")
	if lbl_t:
		if en_glitch:
			lbl_t.position = Vector2(randf_range(-3, 3), randf_range(-3, 3))
			lbl_t.modulate = Color(0.2, 1.0, 1.0) # Flash Cyan
		else:
			lbl_t.position = Vector2.ZERO
			lbl_t.modulate = Color(1.0, 1.0, 1.0)

	queue_redraw()

# --- RENDU DYNAMIQUE CYBER---
func _draw():
	# Application de la parallaxe sur le fond
	var offset = decalage_parallaxe

	# 1. Fond Dégradé
	draw_rect_gradient(Rect2(0, 0, 540, 960), Color(0.03, 0.02, 0.07), Color(0.12, 0.03, 0.18))

	# 2. Étoiles (Sensibles à la parallaxe)
	for e in etoiles:
		var opacite = (sin(temps_ecoule * e["vitesse"] + e["decalage"]) + 1.0) / 2.0
		draw_circle(e["pos"] + offset * 0.3, e["taille"], Color(0.9, 0.95, 1.0, 0.2 + opacite * 0.8))

	# 3. Comètes
	for c in cometes:
		var p1 = c["pos"] + offset * 0.5
		var p2 = p1 - c["vitesse"].normalized() * c["longueur"]
		draw_line(p1, p2, c["couleur"], 2.2)

	# 4. SOLEIL SYNTHWAVE À L'HORIZON
	var y_horizon = 650
	var centre_soleil = Vector2(270, y_horizon) + offset * 0.4
	var rayon_soleil = 105.0
	
	draw_circle(centre_soleil, rayon_soleil + 18, Color(1.0, 0.2, 0.6, 0.22))
	draw_circle(centre_soleil, rayon_soleil, Color(1.0, 0.65, 0.1, 0.85))
	
	# Rayures Synthwave
	for i in range(6):
		var y_stripe = centre_soleil.y - (i * 12)
		var epaisseur = 2.5 + (i * 1.2)
		draw_line(Vector2(centre_soleil.x - 120, y_stripe), Vector2(centre_soleil.x + 120, y_stripe), Color(0.08, 0.03, 0.12), epaisseur)

	# 5. GRILLE 3D
	var pas_grille = 32
	var offset_defilement = fmod(temps_ecoule * 75.0, pas_grille)
	var col_grille = Color(0.85, 0.2, 0.9, 0.4)

	for y in range(y_horizon, 960, pas_grille):
		var pos_y = y + offset_defilement
		if pos_y < 960:
			draw_line(Vector2(0, pos_y), Vector2(540, pos_y), col_grille, 1.5)

	for x in range(-250, 790, 50):
		var p1 = Vector2(x, 960) + Vector2(offset.x * 1.5, 0)
		var p2 = Vector2(270 + (x - 270) * 0.12, y_horizon) + Vector2(offset.x * 0.5, 0)
		draw_line(p1, p2, col_grille, 1.5)

	# 6. Étincelles Cyber Électriques
	for p in etincelles_cyber:
		draw_circle(p["pos"] + offset * 0.8, p["taille"], p["couleur"])

	# 7. Éléments en orbite
	var centre_titre = Vector2(270, 175) + offset * 0.8
	for elem in elements_orbitaux:
		var pos_x = centre_titre.x + cos(elem["angle"]) * elem["rayon_x"]
		var pos_y = centre_titre.y + sin(elem["angle"]) * elem["rayon_y"]
		draw_string(ThemeDB.fallback_font, Vector2(pos_x - 15, pos_y + 10), elem["emoji"], HORIZONTAL_ALIGNMENT_CENTER, -1, 26)

# --- INTERFACE ARCADE ULTIME ---
func _creer_interface_arcade():
	var conteneur = Control.new()
	conteneur.name = "ConteneurUI"
	add_child(conteneur)

	# 1. BANNIÈRE TITRE
	var cadre_titre = Panel.new()
	cadre_titre.name = "CadreTitre"
	cadre_titre.set_size(Vector2(440, 130))
	cadre_titre.set_position(Vector2(50, 110))
	
	var style_cadre = StyleBoxFlat.new()
	style_cadre.bg_color = Color(0.08, 0.05, 0.14, 0.95)
	style_cadre.set_border_width_all(3)
	style_cadre.border_color = Color(1.0, 0.8, 0.2, 1.0)
	style_cadre.set_corner_radius_all(20)
	style_cadre.shadow_color = Color(0.7, 0.2, 0.9, 0.6)
	style_cadre.shadow_size = 20
	cadre_titre.add_theme_stylebox_override("panel", style_cadre)
	conteneur.add_child(cadre_titre)

	var label_titre = Label.new()
	label_titre.name = "LabelTitre"
	label_titre.text = "⚡ MERGE MINING ⚡\n[ CYBER FORGE ]"
	label_titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label_titre.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label_titre.set_size(Vector2(440, 130))
	label_titre.add_theme_font_size_override("font_size", 30)
	label_titre.add_theme_color_override("font_color", Color(1.0, 0.88, 0.3))
	cadre_titre.add_child(label_titre)

	# 2. BOUTON JOUER GÉANT (AVEC EFFET HOVER)
	var btn_jouer = Button.new()
	btn_jouer.name = "BoutonJouer"
	btn_jouer.text = "▶ LANCER LA FORGE"
	btn_jouer.set_position(Vector2(50, 320))
	btn_jouer.set_size(Vector2(440, 85))
	btn_jouer.add_theme_font_size_override("font_size", 24)
	
	# Style normal
	var style_jouer_normal = StyleBoxFlat.new()
	style_jouer_normal.bg_color = Color(0.12, 0.75, 0.35, 1.0)
	style_jouer_normal.border_width_bottom = 6
	style_jouer_normal.border_color = Color(0.25, 0.95, 0.45, 1.0)
	style_jouer_normal.set_corner_radius_all(18)
	style_jouer_normal.shadow_color = Color(0.2, 0.9, 0.4, 0.5)
	style_jouer_normal.shadow_size = 18

	# Style SURVOL (Hover)
	var style_jouer_hover = StyleBoxFlat.new()
	style_jouer_hover.bg_color = Color(0.2, 0.88, 0.42, 1.0)
	style_jouer_hover.set_border_width_all(2)
	style_jouer_hover.border_width_bottom = 6
	style_jouer_hover.border_color = Color(0.6, 1.0, 0.7, 1.0)
	style_jouer_hover.set_corner_radius_all(18)
	style_jouer_hover.shadow_color = Color(0.3, 1.0, 0.5, 0.85)
	style_jouer_hover.shadow_size = 26

	btn_jouer.add_theme_stylebox_override("normal", style_jouer_normal)
	btn_jouer.add_theme_stylebox_override("hover", style_jouer_hover)
	btn_jouer.add_theme_stylebox_override("pressed", style_jouer_normal)
	btn_jouer.add_theme_stylebox_override("focus", style_jouer_normal)
	btn_jouer.pressed.connect(_on_jouer_pressed)
	conteneur.add_child(btn_jouer)

	# 3. BOUTON QUITTER (AVEC EFFET HOVER)
	var btn_quitter = Button.new()
	btn_quitter.text = "❌ Quitter le jeu"
	btn_quitter.set_position(Vector2(140, 430))
	btn_quitter.set_size(Vector2(260, 50))
	btn_quitter.add_theme_font_size_override("font_size", 16)
	
	# Style normal
	var style_quit_normal = StyleBoxFlat.new()
	style_quit_normal.bg_color = Color(0.25, 0.1, 0.18, 0.95)
	style_quit_normal.border_width_bottom = 3
	style_quit_normal.border_color = Color(0.6, 0.15, 0.3)
	style_quit_normal.set_corner_radius_all(12)

	# Style SURVOL (Hover)
	var style_quit_hover = StyleBoxFlat.new()
	style_quit_hover.bg_color = Color(0.4, 0.12, 0.25, 1.0)
	style_quit_hover.set_border_width_all(1)
	style_quit_hover.border_width_bottom = 4
	style_quit_hover.border_color = Color(0.9, 0.2, 0.4)
	style_quit_hover.set_corner_radius_all(12)
	style_quit_hover.shadow_color = Color(0.8, 0.1, 0.3, 0.6)
	style_quit_hover.shadow_size = 12

	btn_quitter.add_theme_stylebox_override("normal", style_quit_normal)
	btn_quitter.add_theme_stylebox_override("hover", style_quit_hover)
	btn_quitter.add_theme_stylebox_override("pressed", style_quit_normal)
	btn_quitter.add_theme_stylebox_override("focus", style_quit_normal)
	btn_quitter.pressed.connect(func(): get_tree().quit())
	conteneur.add_child(btn_quitter)

	# 4. PANNEAU DE RECORDS
	var carte_records = Panel.new()
	carte_records.set_size(Vector2(360, 65))
	carte_records.set_position(Vector2(90, 525))
	
	var style_rec = StyleBoxFlat.new()
	style_rec.bg_color = Color(0.1, 0.08, 0.18, 0.85)
	style_rec.set_border_width_all(2)
	style_rec.border_color = Color(0.4, 0.7, 1.0, 0.8)
	style_rec.set_corner_radius_all(12)
	carte_records.add_theme_stylebox_override("panel", style_rec)
	conteneur.add_child(carte_records)

	var lbl_rec = Label.new()
	lbl_rec.text = "🏆 RECORD : Terre Niv." + str(record_terre) + "  |  Mine Niv." + str(record_plon)
	lbl_rec.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_rec.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_rec.set_size(Vector2(360, 65))
	lbl_rec.add_theme_font_size_override("font_size", 14)
	lbl_rec.add_theme_color_override("font_color", Color(0.9, 0.95, 1.0))
	carte_records.add_child(lbl_rec)

	# VERSION
	var lbl_ver = Label.new()
	lbl_ver.text = "v1.0.0 - ULTRA CYBER EDITION"
	lbl_ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_ver.set_position(Vector2(20, 920))
	lbl_ver.set_size(Vector2(500, 30))
	lbl_ver.add_theme_font_size_override("font_size", 12)
	lbl_ver.add_theme_color_override("font_color", Color(0.6, 0.5, 0.8, 0.6))
	conteneur.add_child(lbl_ver)

func draw_rect_gradient(rect: Rect2, c_top: Color, c_bottom: Color):
	var pts = PackedVector2Array([rect.position, Vector2(rect.position.x + rect.size.x, rect.position.y), rect.position + rect.size, Vector2(rect.position.x, rect.position.y + rect.size.y)])
	var cols = PackedColorArray([c_top, c_top, c_bottom, c_bottom])
	draw_primitive(pts, cols, PackedVector2Array())

func _charger_records_pour_menu():
	if FileAccess.file_exists("user://sauvegarde_prestige.dat"):
		var fichier = FileAccess.open("user://sauvegarde_prestige.dat", FileAccess.READ)
		if fichier:
			var pack = fichier.get_var()
			fichier.close()
			if pack is Dictionary:
				if pack.has("stat_meilleur_niveau_terre"): record_terre = int(pack["stat_meilleur_niveau_terre"])
				if pack.has("stat_meilleur_niveau_plon"): record_plon = int(pack["stat_meilleur_niveau_plon"])

func _jouer_note_menu():
	var notes = [261.63, 329.63, 392.00, 523.25]
	index_note = (index_note + 1) % 4
	jouer_note_menu(notes[index_note], 0.08, 0.02)

func jouer_note_menu(freq: float, duree: float, vol: float):
	var player = AudioStreamPlayer.new()
	var generator = AudioStreamGenerator.new()
	generator.mix_rate = 22050
	player.stream = generator
	add_child(player)
	player.play()
	var playback = player.get_stream_playback()
	if not playback: return
	var frames = int(generator.mix_rate * duree)
	var phase = 0.0
	var inc = freq / generator.mix_rate
	for i in range(frames):
		var val = vol if sin(phase * TAU) > 0 else -vol
		playback.push_frame(Vector2(val, val))
		phase = fmod(phase + inc, 1.0)
	await get_tree().create_timer(duree).timeout
	player.queue_free()

func _on_jouer_pressed():
	jouer_note_menu(880.0, 0.15, 0.1)
	get_tree().change_scene_to_file("res://principal.tscn")
