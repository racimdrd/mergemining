extends Area2D

# Propriétés du robot
var niveau : int = 1:
	set(valeur):
		niveau = valeur
		mettre_a_jour_visuel_complet()

var en_train_de_glisser : bool = false

# On stocke la position de départ avant le déplacement
var position_origine : Vector2

# Variables pour stocker nos composants visuels
var mon_sprite : Sprite2D
var ma_collision : CollisionShape2D
var boite_badge : Panel
var label_badge : Label

func _ready():
	input_pickable = true
	
	# Nettoyage d'anciens nœuds perdus s'il y en a
	var vieux_label = get_node_or_null("Label")
	if vieux_label: vieux_label.queue_free()
	

	mettre_a_jour_visuel_complet()

func _process(_delta):
	if en_train_de_glisser:
		global_position = get_global_mouse_position()

# --- NETTOYAGE ET MISE A JOUR VISUELLE ---
func mettre_a_jour_visuel_complet():
	if not is_inside_tree(): 
		return

	var scene_principale = get_tree().current_scene
	var monde_actif = 1
	if scene_principale and "grille_actuelle" in scene_principale:
		monde_actif = scene_principale.grille_actuelle

	# 1. On cache définitivement le gros robot Sprite2D d'origine s'il existe
	if mon_sprite == null:
		mon_sprite = get_node_or_null("Sprite2D")
	if mon_sprite:
		mon_sprite.visible = false

	# On nettoie le vieux losange Polygon2D s'il existe
	var vieux_cristal = get_node_or_null("MonCristal")
	if vieux_cristal: vieux_cristal.queue_free()

	# 2. Création d'un Label dédié à l'icône émoji (Hyper propre, thématique et centré)
	var label_icone = get_node_or_null("LabelIconeThematique")
	if label_icone == null:
		label_icone = Label.new()
		label_icone.name = "LabelIconeThematique"
		add_child(label_icone)
	
	label_icone.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label_icone.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label_icone.set_size(Vector2(70, 70))
	label_icone.set_position(Vector2(-35, -35)) # Centre parfait sur la case Area2D
	label_icone.add_theme_font_size_override("font_size", 34) # Grosse icône bien visible

	# --- CONFIGURATION DES ÉMOJIS ÉVOLUTIFS SELON LE NIVEAU ---
	if monde_actif == 1:
		# 🌍 FORGE TERRESTRE : L'évolution de la richesse (Dollars, Or, Banque)
		match niveau:
					1: label_icone.text = "💵" # Liasse de billets
					2: label_icone.text = "💰" # Sac de pièces
					3: label_icone.text = "🧱" # Lingot d'Or
					4: label_icone.text = "💎" # Diamant Terrestre
					5: label_icone.text = "💼" # Mallette de billets
					6: label_icone.text = "👑" # Couronne de l'Empire
					7: label_icone.text = "🚀" # NOUVEAU : Fusée de l'espace
					8: label_icone.text = "⚡" # NOUVEAU : Énergie infinie
					9: label_icone.text = "🌌" # NOUVEAU : Galaxie de richesse
					_: label_icone.text = "🏪" # Banque / Coffre-fort
	else:
		# 🔩 MINE DE PLON : L'évolution de l'extraction cybernétique (Outils, Cristaux, Énergie)
		match niveau:
			1: label_icone.text = "⛏️" # Pioche de minage
			2: label_icone.text = "🔩" # Boulon de Plon
			3: label_icone.text = "🔮" # Orbe de plasma
			4: label_icone.text = "🧪" # Matière radioactive
			5: label_icone.text = "🛰️" # Extracteur orbital
			6: label_icone.text = "🌀" # Générateur à antimatière
			7: label_icone.text = "🌋" # NOUVEAU : Extracteur de magma
			8: label_icone.text = "☢️" # NOUVEAU : Noyau nucléaire
			9: label_icone.text = "👁️" # NOUVEAU : Œil du Néant
			_: label_icone.text = "🌌" # Cristal du Néant

	# 3. Gestion de la pastille de niveau (Badge discret en bas à droite)
	if boite_badge == null:
		boite_badge = Panel.new()
		add_child(boite_badge)
		
	boite_badge.set_size(Vector2(16, 16))
	boite_badge.set_position(Vector2(14, 14)) 
	
	var style_badge = StyleBoxFlat.new()
	style_badge.bg_color = Color(0.05, 0.06, 0.08, 1.0)
	style_badge.set_corner_radius_all(8)
	style_badge.set_border_width_all(1.5)
	style_badge.border_color = Color(1.0, 0.75, 0.2) if monde_actif == 1 else Color(0.7, 0.2, 0.9)
	boite_badge.add_theme_stylebox_override("panel", style_badge)
	
	if label_badge == null:
		label_badge = Label.new()
		boite_badge.add_child(label_badge)
	
	label_badge.text = str(niveau)
	label_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label_badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label_badge.set_size(Vector2(16, 16))
	label_badge.add_theme_font_size_override("font_size", 8)
	label_badge.add_theme_color_override("font_color", Color.WHITE)

	# 4. Collision
	if ma_collision == null:
		ma_collision = get_node_or_null("CollisionShape2D")
		if ma_collision == null:
			ma_collision = CollisionShape2D.new()
			add_child(ma_collision)
	var forme_rectangle = RectangleShape2D.new()
	forme_rectangle.size = Vector2(70, 70) 
	ma_collision.shape = forme_rectangle
	
# --- ANIMATION DE MORPHING ÉVOLUTIF SURPUISSANT ---
func animer_evolution_morphing():
	if mon_sprite == null: return
	
	var échelle_cible = mon_sprite.scale
	mon_sprite.scale = Vector2(0.1, 0.1)
	
	var tween = create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_OUT)
	
	tween.tween_property(mon_sprite, "scale", échelle_cible, 0.35)
	
# --- GESTION DU GLISSER-DÉPLACER ---
func _input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			en_train_de_glisser = true
			position_origine = global_position
			move_to_front()

func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		if en_train_de_glisser:
			en_train_de_glisser = false
			verifier_fusion()

# --- CODE DE LA FUSION INTERCONNECTÉ ---
func verifier_fusion():
	if global_position.distance_to(position_origine) < 5:
		aimanter_sur_la_grille()
		return

	var zones_en_collision = get_overlapping_areas()
	var fusion_reussie = false
	var case_occupee_par_autre = false
	
	for autre_zone in zones_en_collision:
		if autre_zone != self and "niveau" in autre_zone and not autre_zone.is_queued_for_deletion():
			
			if autre_zone.niveau == niveau:
				# --- SYSTÈME DE FUSION CHANCEUSE (LUCKY MERGE) ---
				var niveau_fusionne = niveau + 1
				var a_saute_un_niveau : bool = false
				
				# 5% de chance ET on ne doit pas dépasser le niveau 9 max du jeu !
				if randf() <= 0.05 and (niveau + 1) < 9:
					niveau_fusionne = niveau + 2 # Saute un niveau complet !
					a_saute_un_niveau = true
				
				niveau = niveau_fusionne
				global_position = autre_zone.global_position
				
				# Si c'est un Lucky Merge, on crée un texte flottant spécial "Jackpot" plus lent
				if a_saute_un_niveau:
					var lbl_lucky = Label.new()
					lbl_lucky.text = "🎰 LUCKY MERGE ! +2 NV 🎰"
					lbl_lucky.global_position = global_position + Vector2(-80, -40) # Centré au-dessus de la case
					lbl_lucky.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2)) # Doré étincelant
					lbl_lucky.add_theme_font_size_override("font_size", 16) # Un peu plus grand pour l'impact
					get_tree().current_scene.add_child(lbl_lucky)
					
					# Animation personnalisée lente (1.2 seconde au lieu de 0.4)
					var tween_lucky = get_tree().current_scene.create_tween().set_parallel(true)
					tween_lucky.tween_property(lbl_lucky, "global_position:y", global_position.y - 120, 1.2) # Monte plus haut
					tween_lucky.tween_property(lbl_lucky, "scale", Vector2(1.2, 1.2), 0.2) # Petit effet de zoom au départ
					tween_lucky.tween_property(lbl_lucky, "modulate:a", 0.0, 1.2) # S'estompe lentement
					tween_lucky.chain().tween_callback(lbl_lucky.queue_free)
						
				mettre_a_jour_visuel_complet()
				animer_evolution_morphing()
				creer_explosion_particules(global_position)
				
				# 🔊 Déclenchement du son de fusion manuel
				if get_tree().current_scene and get_tree().current_scene.has_method("jouer_son_fusion"):
					get_tree().current_scene.jouer_son_fusion()
				if get_tree().current_scene and get_tree().current_scene.has_method("declencher_secousse"):
					get_tree().current_scene.declencher_secousse()
				autre_zone.queue_free()
				
				var scene_principale = get_tree().current_scene
				if scene_principale:
					if "stat_fusions_totales" in scene_principale:
						scene_principale.stat_fusions_totales += 1
					
					# --- VÉRIFICATION PHYSIQUE UNIQUE DE FUSION ---
					if "grille_actuelle" in scene_principale:
						if scene_principale.grille_actuelle == 1:
							# Si on est sur Terre et qu'on dépasse le record TERRE
							if niveau_fusionne > scene_principale.stat_meilleur_niveau_terre:
								scene_principale.stat_meilleur_niveau_terre = niveau_fusionne
								if scene_principale.has_method("ouvrir_popup_decouverte"):
									scene_principale.ouvrir_popup_decouverte(niveau_fusionne)
						elif scene_principale.grille_actuelle == 2:
							# Si on est dans la Mine et qu'on dépasse le record MINE
							if niveau_fusionne > scene_principale.stat_meilleur_niveau_plon:
								scene_principale.stat_meilleur_niveau_plon = niveau_fusionne
								if scene_principale.has_method("ouvrir_popup_decouverte"):
									scene_principale.ouvrir_popup_decouverte(niveau_fusionne)
					
					if scene_principale.has_method("ajouter_frenesie"):
						scene_principale.ajouter_frenesie(15.0)
						
					if scene_principale.has_method("recalculer_revenu_total"):
						scene_principale.recalculer_revenu_total()
						
					if scene_principale.has_method("appliquer_inflation_fusion"):
						scene_principale.appliquer_inflation_fusion(niveau_fusionne)
						
				fusion_reussie = true
				break
			
			elif autre_zone.niveau != niveau:
				case_occupee_par_autre = true

	if fusion_reussie:
		aimanter_sur_la_grille()
	elif case_occupee_par_autre:
		global_position = position_origine
		animer_vibration_refus()
	else:
		aimanter_sur_la_grille()

func animer_vibration_refus():
	var tween = create_tween()
	var intensite = 15.0
	var vitesse = 0.04 
	if mon_sprite:
		tween.tween_property(mon_sprite, "position:x", -intensite, vitesse)
		tween.tween_property(mon_sprite, "position:x", intensite, vitesse)
		tween.tween_property(mon_sprite, "position:x", 0.0, vitesse)

func creer_explosion_particules(pos_explosion):
	var scene_principale = get_tree().current_scene
	if scene_principale and "particules_actives" in scene_principale:
		if not scene_principale.particules_actives:
			return # Annule les particules si l'option est sur OFF !

	var particules = CPUParticles2D.new()
	particules.global_position = pos_explosion
	particules.amount = 15          
	particules.one_shot = true      
	particules.explosiveness = 1.0          
	particules.spread = 180.0               
	particules.gravity = Vector2(0, 200)    
	particules.initial_velocity_min = 80.0  
	particules.initial_velocity_max = 150.0 
	particules.scale_amount_min = 3.0       
	particules.scale_amount_max = 6.0       
	
	if niveau == 2:
		particules.color = Color(0.4, 0.6, 1)
	elif niveau >= 3:
		particules.color = Color(1, 0.9, 0.3)
		particules.amount = 25                

	get_tree().current_scene.add_child(particules)
	var minuterie = get_tree().create_timer(1.0)
	minuterie.timeout.connect(particules.queue_free)

func aimanter_sur_la_grille():
	var colonnes_possibles = [110, 220, 330, 440]
	var lignes_possibles = [660, 770, 880]
	
	var meilleure_x = colonnes_possibles[0]
	var distance_min_x = abs(global_position.x - meilleure_x)
	for x in colonnes_possibles:
		var dist = abs(global_position.x - x)
		if dist < distance_min_x:
			distance_min_x = dist
			meilleure_x = x
			
	var meilleure_y = lignes_possibles[0]
	var distance_min_y = abs(global_position.y - meilleure_y)
	for y in lignes_possibles:
		var dist = abs(global_position.y - y)
		if dist < distance_min_y:
			distance_min_y = dist
			meilleure_y = y
	
	global_position = Vector2(meilleure_x, meilleure_y)
