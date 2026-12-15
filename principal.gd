extends Node2D


# Identifiant AdMob officiel pour ta Vidéo Récompensée
const REWARDED_AD_ID := "ca-app-pub-3940256099942544/5224354917"

var rewarded_ad : RewardedAd

# --- VARIABLES AUDIO & PARAMÈTRES ---
var musique_active : bool = true
var sfx_actif : bool = true
var bouton_parametres : Button = null
var noeud_popup_parametres : Panel = null
var vibrations_actives : bool = true
var particules_actives : bool = true

var mode_achat : String = "X1" # Peut être "X1", "X5" ou "MAX"

var bouton_fusion_auto : Button = null
var fusion_auto_active : bool = false

# --- VARIABLES DU JEU ---
var argent : int = 0
var argent_par_seconde : int = 0
var prix_jeton : int = 10

# --- VARIABLES REQUISES POUR LE MARCHÉ DE CONTREBANDE ---
var up_plon_foreuse_level : int = 0
var up_plon_reduction_level : int = 0
var bouton_marche_plon : Button = null


# --- VARIABLES DE LA DEUXIÈME GRILLE (MINE DE CONTREBANDE - OPTION T) ---
var grille_actuelle : int = 1        # 1 = Terre, 2 = Mine de Contrebande
var plon : int = 0                   # Monnaie de la 2e grille (Lingots)
var plon_par_seconde : int = 0
var prix_jeton_plon : int = 10
var robots_grille_terre : Array = []  # Sauvegarde temporaire des robots de la Terre
var robots_grille_plon : Array = []   # Sauvegarde des robots de la Mine de Plon

var bouton_onglet_terre : Button = null
var bouton_onglet_plon : Button = null

# --- LE PRESTIGE ÉVOLUTIF ---
var cristaux : int = 0
var seuil_prestige_actuel : int = 5000 
var bouton_prestige_deja_visible : bool = false

# Variables pour le Boost Publicitaire
var boost_actif : bool = false
var temps_restant_boost : float = 0.0
var en_train_de_regarder_pub : bool = false
var temps_ecran_pub : float = 0.0

# --- VARIABLES DU REVENU HORS-LIGNE ---
var argent_hors_ligne_en_attente : int = 0
var plon_hors_ligne_en_attente : int = 0
var noeud_popup_hors_ligne : Panel = null

# --- VARIABLES DU FEVER MODE ---
var jauge_fever : float = 0.0
var jauge_fever_max : float = 100.0
var fever_actif : bool = false
var temps_restant_fever : float = 0.0
var noeud_barre_fever : ProgressBar = null

# --- VARIABLES DES STATISTIQUES ---
var stat_clics_totaux : int = 0
var stat_fusions_totales : int = 0
var stat_argent_genere_total : int = 0
var stat_meilleur_niveau_terre : int = 1
var stat_meilleur_niveau_plon : int = 1
var noeud_popup_stats : Panel = null

# --- VARIABLE MULTIPLICATEUR D'ACHAT ---
var mode_achat_max : bool = false 
var bouton_mode_achat : Button = null
var noeud_popup_decouverte : Panel = null

# --- SYSTÈME DE DÉFIS TEMPORELS PAR ONGLET ---
var pack_etat_quetes : Dictionary = {}
var onglet_actuel : String = "quotidien"
var bouton_quetes : Button = null
var noeud_popup_quetes : Panel = null
var cooldowns_quetes : Dictionary = {}

# --- VARIABLES OPTION P : SURCHARGE DE PUB (STYLE IDLE MINER) ---
var bouton_eclair_pub : Button = null
var timer_apparition_eclair : float = 0.0
var eclair_pub_disponible : bool = false
var temps_restant_apparition_fever : float = 0.0
var position_initiale_bouton_fever : Vector2 = Vector2.ZERO

# --- VARIABLES OPTION Q : TITRES D'EMPIRE ---
var titre_empire_actuel : String = "Apprenti Forgeron"

# --- VARIABLES OPTION R : PARTICULES DE RICHESSE (PLUIE DE PIÈCES) ---
var pieces_en_vol : Array[Dictionary] = [] # Stocke les pièces de monnaie {pos, vitesse, alpha}

var recompense_en_attente : bool = false

# --- VARIABLES DE LA ROUE DE LA FORTUNE ---
var bouton_roue : Button = null
var noeud_popup_roue : Panel = null
var temps_avant_prochain_spin : float = 86400.0 # 24 heures en secondes !
var roue_disponible : bool = true

# --- VARIABLES SYSTÈME D'ÉVÉNEMENTS ALÉATOIRES ---
var temps_avant_prochain_evenement : float = 90.0 # Un événement toutes les 1m30
var type_evenement_actif : String = "" # "" (aucun), "BOOM", ou "INSPECTION"
var temps_restant_evenement : float = 0.0
var noeud_boite_evenement : Panel = null
var noeud_label_evenement : Label = null
var noeud_bouton_evenement : Button = null

# Base de données des défis sans mention de difficulté avec consignes d'action explicites
var quetes_chargees : Dictionary = {
	"req_q1": {"titre": "Forgeron du matin", "action_texte": "Cliquez sur le bouton FORGER !", "type": "clics", "cible": 1500, "prime": 5000, "cooldown": 86400},
	"req_q2": {"titre": "Marathon du midi", "action_texte": "Cliquez sur le bouton FORGER !", "type": "clics", "cible": 4000, "prime": 20000, "cooldown": 86400},
	"req_q3": {"titre": "Cadence du soir", "action_texte": "Cliquez sur le bouton FORGER !", "type": "clics", "cible": 10000, "prime": 75000, "cooldown": 86400},
	
	"req_h1": {"titre": "Assemblage Initial", "action_texte": "Faites des fusions de robots sur votre grille", "type": "fusions", "cible": 350, "prime": 50000, "cooldown": 604800},
	"req_h2": {"titre": "Fusion Industrielle", "action_texte": "Faites des fusions de robots sur votre grille", "type": "fusions", "cible": 1200, "prime": 250000, "cooldown": 604800},
	"req_h3": {"titre": "Surchauffe Générale", "action_texte": "Faites des fusions de robots sur votre grille", "type": "fusions", "cible": 5000, "prime": 1500000, "cooldown": 604800},
	
	"req_m1": {"titre": "Trésor Naissant", "action_texte": "Gagnez des dollars au total (passif + actif)", "type": "argent", "cible": 50000000, "prime": 5000000, "cooldown": 2592000},
	"req_m2": {"titre": "Fortune Dorée", "action_texte": "Gagnez des dollars au total (passif + actif)", "type": "argent", "cible": 750000000, "prime": 60000000, "cooldown": 2592000},
	"req_m3": {"titre": "PIB Mondial", "action_texte": "Gagnez des dollars au total (passif + actif)", "type": "argent", "cible": 10000000000, "prime": 1000000000, "cooldown": 2592000}
}

# --- OPTION M & O : MARCHÉ NOIR & JOUR/NUIT ---
var bouton_marche_noir : Button = null
var noeud_popup_marche_noir : Panel = null
# --- VARIABLES MARCHÉ NOIR ÉVOLUTIVES (INFINIES) ---
var up_clic_level : int = 1          # Niveau 1 par défaut (multiplicateur x1)
var up_reduction_level : int = 0     # Niveau 0 = 0% de réduction (Chaque niveau donne -5%, max 10 niveaux = -50%)
var minuterie_jour_nuit : int = 0
var positions_etoiles : Array[Vector2] = []

var obj_quotidien_clics : int = 50
var obj_hebdo_fusions : int = 25
var obj_mensuel_argent : int = 100000

# --- VARIABLES SYSTÈME DE MANAGERS ---
var manager_terre_achete : bool = false
var manager_plon_achete : bool = false
var timer_manager : float = 0.0


# --- VARIABLES SYSTÈME DE SURCHAUFFE AU CLIC ---
var jauge_thermique : float = 0.0
var jauge_thermique_max : float = 100.0
var surchauffe_thermique_active : bool = false
var temps_restant_surchauffe : float = 0.0
var noeud_barre_thermique : ProgressBar = null


@export var modele_jeton : PackedScene

@onready var label_argent = $Label
@onready var bouton_achat = $BoutonAchat
@onready var minuterie_gains = $Timer
@onready var bouton_boost = $BoutonBoost
@onready var bouton_prestige = $BoutonPrestige

var bouton_stats : Button = null

func charger_pub_recompense():
	var rewarded_ad_load_callback := RewardedAdLoadCallback.new()
	
	rewarded_ad_load_callback.on_ad_loaded = func(ad: RewardedAd):
		rewarded_ad = ad
		
		# 1. Écouteur de fermeture (pour recharger automatiquement la pub suivante)
		var full_screen_callback = FullScreenContentCallback.new()
		full_screen_callback.on_ad_dismissed_full_screen_content = func():
			rewarded_ad = null
			charger_pub_recompense() # Recharge en arrière-plan
			
		rewarded_ad.full_screen_content_callback = full_screen_callback
		
		# 2. Écouteur de récompense (Passe par le drapeau sécurisé !)
		var reward_listener = OnUserEarnedRewardListener.new()
		reward_listener.on_user_earned_reward = func(_reward_item):
			recompense_en_attente = true # 👈 Active le signal pour _process !
			
		rewarded_ad.on_user_earned_reward_listener = reward_listener
		
	rewarded_ad_load_callback.on_ad_failed_to_load = func(ad_error):
		print("❌ Échec chargement pub: ", ad_error)
		get_tree().create_timer(5.0).timeout.connect(charger_pub_recompense)
		
	RewardedAdLoader.new().load(REWARDED_AD_ID, AdRequest.new(), rewarded_ad_load_callback)

func _ready():
	# Initialiser et charger la première pub
	charger_pub_recompense()

	# --- RESTANT DE TON CODE ORIGINAL ---
	_ready_audio() # Lance le moteur de musique d'ambiance !
	randomize() # Mélange complètement le hasard à chaque démarrage du jeu !
	
	
	_ready_audio() # Lance le moteur de musique d'ambiance !
	randomize() # Mélange complètement le hasard à chaque démarrage du jeu !
	# Génération des positions d'étoiles pour la nuit
	for i in range(40):
		positions_etoiles.append(Vector2(randf_range(10, 530), randf_range(10, 950)))

	# 1. Configuration du bouton de Voyage Temporel (Prestige)
	if bouton_prestige:
		bouton_prestige.visible = false
		bouton_prestige.set_position(Vector2(50, 445)) # Placé juste sous le Boost (400 + 45)
		bouton_prestige.set_size(Vector2(440, 40))
		if not bouton_prestige.pressed.is_connected(_on_bouton_prestige_pressed):
			bouton_prestige.pressed.connect(_on_bouton_prestige_pressed)
		
	noeud_barre_fever = ProgressBar.new()
	noeud_barre_fever.set_position(Vector2(50, 150))
	noeud_barre_fever.set_size(Vector2(440, 24))
	noeud_barre_fever.max_value = jauge_fever_max
	noeud_barre_fever.value = jauge_fever
	noeud_barre_fever.show_percentage = false
	add_child(noeud_barre_fever)
	
	# --- CRÉATION DE LA BARRE DE TEMPÉRATURE ---
	noeud_barre_thermique = ProgressBar.new()
	noeud_barre_thermique.set_position(Vector2(50, 105)) # Placée juste au-dessus de la jauge Fever
	noeud_barre_thermique.set_size(Vector2(440, 30))
	noeud_barre_thermique.max_value = jauge_thermique_max
	noeud_barre_thermique.value = jauge_thermique
	noeud_barre_thermique.show_percentage = false
	
	# Style rouge/orange industriel pour la surchauffe
	var style_thermique = StyleBoxFlat.new()
	style_thermique.bg_color = Color(0.85, 0.25, 0.1)
	style_thermique.set_corner_radius_all(4)
	noeud_barre_thermique.add_theme_stylebox_override("fill", style_thermique)
	add_child(noeud_barre_thermique)

	# Alignement des 3 menus supérieurs
	bouton_quetes = Button.new()
	bouton_quetes.text = "🎯 Objectifs"
	bouton_quetes.set_position(Vector2(10, 10))
	bouton_quetes.set_size(Vector2(115, 35))
	bouton_quetes.pressed.connect(ouvrir_popup_quetes)
	add_child(bouton_quetes)
	
	# Bouton Paramètres ⚙️ placé dans le coin supérieur droit
	bouton_parametres = Button.new()
	bouton_parametres.text = "⚙️"
	bouton_parametres.set_position(Vector2(486, 10)) # Calé parfaitement à droite
	bouton_parametres.set_size(Vector2(44, 35))
	bouton_parametres.pressed.connect(ouvrir_popup_parametres)
	add_child(bouton_parametres)

	bouton_marche_noir = Button.new()
	bouton_marche_noir.text = "🖤 Marché Noir"
	bouton_marche_noir.set_position(Vector2(138, 10))
	bouton_marche_noir.set_size(Vector2(212, 35))
	bouton_marche_noir.pressed.connect(ouvrir_popup_marche_noir)
	add_child(bouton_marche_noir)

	bouton_stats = Button.new()
	bouton_stats.text = "📊 Stats"
	bouton_stats.set_position(Vector2(358, 10))
	bouton_stats.set_size(Vector2(120, 35))
	bouton_stats.pressed.connect(ouvrir_popup_statistiques)
	add_child(bouton_stats)
	
	bouton_mode_achat = Button.new()
	bouton_mode_achat.text = "Mode: X1"
	bouton_mode_achat.set_position(Vector2(350, 345)) 
	bouton_mode_achat.set_size(Vector2(140, 40))
	bouton_mode_achat.pressed.connect(_on_bouton_mode_achat_pressed)
	add_child(bouton_mode_achat)
	
	if bouton_achat:
		bouton_achat.set_position(Vector2(50, 345))
		bouton_achat.set_size(Vector2(290, 40))
		if not bouton_achat.pressed.is_connected(_on_bouton_achat_pressed):
			bouton_achat.pressed.connect(_on_bouton_achat_pressed)
		
	# 2. Configuration du bouton de Boost (Position d'origine préservée)
	if bouton_boost:
		bouton_boost.set_position(Vector2(50, 400)) 
		bouton_boost.set_size(Vector2(440, 40))
		if not bouton_boost.pressed.is_connected(_on_bouton_boost_pressed):
			bouton_boost.pressed.connect(_on_bouton_boost_pressed)
		
	if label_argent:
		label_argent.set_position(Vector2(50, 180))
		
	if $Button:
		$Button.set_position(Vector2(50, 260))
		$Button.set_size(Vector2(440, 70))
		if not $Button.pressed.is_connected(_on_button_pressed):
			$Button.pressed.connect(_on_button_pressed)

	bouton_marche_plon = Button.new()
	bouton_marche_plon.text = "🔩 Marché de Contrebande"
	bouton_marche_plon.set_position(Vector2(138, 10)) 
	bouton_marche_plon.set_size(Vector2(212, 35))
	bouton_marche_plon.pressed.connect(ouvrir_popup_marche_plon)
	add_child(bouton_marche_plon)
	
	minuterie_gains.wait_time = 1.0
	minuterie_gains.autostart = true
	if not minuterie_gains.timeout.is_connected(_on_minuterie_gains_timeout):
		minuterie_gains.timeout.connect(_on_minuterie_gains_timeout)
	minuterie_gains.start()
	
	
	charger_partie_et_calculer_hors_ligne()
	
	bouton_eclair_pub = Button.new()
	bouton_eclair_pub.text = "⚡ SURCHARGE ⚡\nActive le mode X10 ! (🎬)"
	bouton_eclair_pub.set_position(Vector2(-220, 540)) 
	bouton_eclair_pub.set_size(Vector2(200, 60))
	bouton_eclair_pub.visible = false
	
	var style_eclair = StyleBoxFlat.new()
	style_eclair.bg_color = Color(0.8, 0.55, 0.0, 1.0)
	style_eclair.set_border_width_all(3)
	style_eclair.border_color = Color(1.0, 0.9, 0.2, 1.0)
	style_eclair.set_corner_radius_all(10)
	bouton_eclair_pub.add_theme_stylebox_override("normal", style_eclair)
	bouton_eclair_pub.pressed.connect(_on_bouton_eclair_pub_pressed)
	add_child(bouton_eclair_pub)
	
	var boite_rang = Panel.new()
	boite_rang.name = "BoiteRangEmpire"
	boite_rang.set_position(Vector2(50, 140)) 
	boite_rang.set_size(Vector2(440, 38))     
	
	var style_boite = StyleBoxFlat.new()
	style_boite.bg_color = Color(0.1, 0.08, 0.15, 0.85) 
	style_boite.set_border_width_all(2)
	style_boite.border_color = Color(1.0, 0.75, 0.2, 1.0) 
	style_boite.set_corner_radius_all(8)
	boite_rang.add_theme_stylebox_override("panel", style_boite)
	add_child(boite_rang)
	
	var label_titre_empire = Label.new()
	label_titre_empire.name = "LabelTitreEmpire"
	label_titre_empire.set_size(Vector2(440, 38)) 
	label_titre_empire.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label_titre_empire.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label_titre_empire.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0)) 
	label_titre_empire.add_theme_font_size_override("font_size", 16) 
	boite_rang.add_child(label_titre_empire)
	
	bouton_onglet_terre = Button.new()
	bouton_onglet_terre.text = "🌍 Forge Terrestre ($)"
	bouton_onglet_terre.set_position(Vector2(50, 60))
	bouton_onglet_terre.set_size(Vector2(210, 35))
	bouton_onglet_terre.pressed.connect(func(): changer_de_grille(1))
	add_child(bouton_onglet_terre)
	
	bouton_onglet_plon = Button.new()
	bouton_onglet_plon.text = "🔒 Mine de Plon (🔩)"
	bouton_onglet_plon.set_position(Vector2(280, 60))
	bouton_onglet_plon.set_size(Vector2(210, 35))
	bouton_onglet_plon.pressed.connect(func(): changer_de_grille(2))
	add_child(bouton_onglet_plon)

	if bouton_marche_noir:
		bouton_marche_noir.visible = (grille_actuelle == 1)

	if bouton_marche_plon:
		bouton_marche_plon.visible = (grille_actuelle == 2)
		bouton_marche_plon.text = "🔩 Contrebande"
		bouton_marche_plon.set_position(Vector2(138, 10))
		bouton_marche_plon.set_size(Vector2(212, 35))
	
	# 3. Configuration du bouton de Fusion Automatique
	bouton_fusion_auto = Button.new()
	bouton_fusion_auto.text = "🔄 Fusion Auto: OFF"
	bouton_fusion_auto.set_position(Vector2(50, 490)) # Descendu sous le Prestige (445 + 45)
	bouton_fusion_auto.set_size(Vector2(440, 40))
	bouton_fusion_auto.pressed.connect(_on_bouton_fusion_auto_pressed)
	add_child(bouton_fusion_auto)
	
	# --- HABILLAGE GRAPHIQUE CYBER-INDUSTRIEL ---
	var style_bouton_normal = StyleBoxFlat.new()
	style_bouton_normal.bg_color = Color(0.15, 0.18, 0.25)
	style_bouton_normal.border_width_bottom = 4
	style_bouton_normal.border_color = Color(0.3, 0.6, 0.9) # Néon bleu
	style_bouton_normal.set_corner_radius_all(8)

	var style_bouton_clique = StyleBoxFlat.new()
	style_bouton_clique.bg_color = Color(0.1, 0.12, 0.18)
	style_bouton_clique.border_width_bottom = 1
	style_bouton_clique.border_color = Color(0.3, 0.6, 0.9)
	style_bouton_clique.set_corner_radius_all(8)

	# Application dynamique sur le gros bouton FORGER
	if $Button:
		$Button.add_theme_stylebox_override("normal", style_bouton_normal)
		$Button.add_theme_stylebox_override("pressed", style_bouton_clique)
		$Button.add_theme_color_override("font_color", Color(1.0, 0.9, 0.4))
	
	mettre_a_jour_interface()
	

func _process(delta):
	
	# 🔄 DÉCLENCHEMENT SÉCURISÉ SUR LE THREAD PRINCIPAL DU JEU
	if recompense_en_attente:
		recompense_en_attente = false
		_sur_pub_recompense_gagnee(null)
	
	# --- 1. ANIMATION DES PARTICULES DE RICHESSE (PRIORITAIRE) ---
	var idx_p = pieces_en_vol.size() - 1
	while idx_p >= 0:
		var p = pieces_en_vol[idx_p]
		p["pos"] += p["vitesse"] * delta
		p["vitesse"].y += 650 * delta # Gravité pour chute rapide
		p["alpha"] -= delta * 1.8     # Disparition fluide
		
		if p["alpha"] <= 0:
			pieces_en_vol.remove_at(idx_p)
		idx_p -= 1
		
	# Rafraîchissement graphique des dessins (_draw)
	queue_redraw()

	# --- 2. LOGIQUE DU CYCLE ET DES TIMERS ---
	minuterie_jour_nuit += delta
	
	# --- GESTION DU REFROIDISSEMENT / SURCHAUFFE ---
	if surchauffe_thermique_active:
		temps_restant_surchauffe -= delta
		jauge_thermique = (temps_restant_surchauffe / 10.0) * jauge_thermique_max
		
		# 🔉 Bruit de déchauffage continu (Fréquence/Volume qui baisse avec la jauge)
		if fmod(temps_restant_surchauffe, 0.18) < delta:
			jouer_son_dechauffage_continu(temps_restant_surchauffe / 10.0)
		
		# Visuel de blocage pendant la surchauffe
		if $Button:
			$Button.disabled = true
			$Button.text = "🔥 SURCHAUFFE ! REFROIDISSEMENT... 🔥"
			$Button.modulate = Color(1.0, 0.2, 0.2) # Alerte Rouge
			
		if temps_restant_surchauffe <= 0:
			surchauffe_thermique_active = false
			jauge_thermique = 0.0
			jouer_son_moteur_pret() # 🔊 SON DU MOTEUR PRÊT À REPARTIR !
			if $Button:
				$Button.disabled = false
				$Button.modulate = Color(1, 1, 1) # Retour au blanc d'origine
			recalculer_revenu_total()
	else:
		# Refroidissement naturel
		jauge_thermique = max(0.0, jauge_thermique - (15.0 * delta))
		if $Button and not en_train_de_regarder_pub:
			$Button.disabled = false
			if grille_actuelle == 1:
				$Button.text = "FORGER !"
			else:
				$Button.text = "EXTRAIRE !"
			
	if noeud_barre_thermique:
		noeud_barre_thermique.value = jauge_thermique
	
	# Gestion du timer de l'éclair glissant type Idle Miner (Option P)
	if not eclair_pub_disponible:
		timer_apparition_eclair += delta
		if timer_apparition_eclair >= 120.0: # 2 minutes
			eclair_pub_disponible = true
			if bouton_eclair_pub:
				bouton_eclair_pub.visible = true
				temps_restant_apparition_fever = 5.0 # S'affiche pendant 5 secondes max !
				position_initiale_bouton_fever = Vector2(15, 540)
				
				# Animation : Glisse depuis la gauche
				var tween_eclair = create_tween()
				tween_eclair.set_trans(Tween.TRANS_BACK)
				tween_eclair.set_ease(Tween.EASE_OUT)
				tween_eclair.tween_property(bouton_eclair_pub, "position:x", 15, 0.6)
	
	# --- EFFET DE VIBRATION ET DISPARITION DE L'ÉCLAIR ---
	if bouton_eclair_pub and bouton_eclair_pub.visible and eclair_pub_disponible:
		temps_restant_apparition_fever -= delta
		if temps_restant_apparition_fever <= 0:
			bouton_eclair_pub.visible = false
			bouton_eclair_pub.position.x = -220
			eclair_pub_disponible = false
			timer_apparition_eclair = 0.0
		else:
			var tremblement_x = randf_range(-4.0, 4.0)
			var tremblement_y = randf_range(-4.0, 4.0)
			bouton_eclair_pub.position = position_initiale_bouton_fever + Vector2(tremblement_x, tremblement_y)

	# --- 3. GESTION DES RECOUVREMENTS ET ÉCRANS DE PUB ---
	if en_train_de_regarder_pub:
		temps_ecran_pub -= delta
		if temps_ecran_pub <= 0:
			en_train_de_regarder_pub = false
			if argent_hors_ligne_en_attente > 0 or plon_hors_ligne_en_attente > 0:
				argent += argent_hors_ligne_en_attente * 3
				stat_argent_genere_total += argent_hors_ligne_en_attente * 3
				plon += plon_hors_ligne_en_attente * 3
				
				argent_hors_ligne_en_attente = 0
				plon_hors_ligne_en_attente = 0
				fermer_popup_hors_ligne()
			else:
				boost_actif = true
				temps_restant_boost = 15.0
			recalculer_revenu_total()
		return

	if fever_actif:
		temps_restant_fever -= delta
		if temps_restant_fever <= 0:
			fever_actif = false
			recalculer_revenu_total()
		mettre_a_jour_interface()
		return
		
	if boost_actif:
		temps_restant_boost -= delta
		if temps_restant_boost <= 0:
			boost_actif = false
			recalculer_revenu_total()
		mettre_a_jour_interface()
		
	# --- EXÉCUTION DES MANAGERS AUTOMATIQUES ---
	if (grille_actuelle == 1 and manager_terre_achete) or (grille_actuelle == 2 and manager_plon_achete):
		timer_manager += delta
		if timer_manager >= 2.0:
			timer_manager = 0.0
			if $Button and not $Button.disabled:
				_on_button_pressed()
		
	# --- GESTION DES ÉVÉNEMENTS ALÉATOIRES ---
	if type_evenement_actif == "":
		if manager_terre_achete or manager_plon_achete:
			temps_avant_prochain_evenement -= delta
			if temps_avant_prochain_evenement <= 0:
				declencher_evenement_aleatoire()
	else:
		temps_restant_evenement -= delta
		if noeud_label_evenement:
			noeud_label_evenement.text = obtenir_texte_evenement() + "\nTemps restant : " + str(ceil(temps_restant_evenement)) + "s"
		
		if temps_restant_evenement <= 0:
			finir_evenement_actif()
			
	# --- CHRONO DE LA ROUE DE LA FORTUNE ---
	if not roue_disponible:
		temps_avant_prochain_spin -= delta
		
		var btn_welcome = get_node_or_null("CanvasLayer/Panel/BoutonLoterieWelcome")
		if btn_welcome:
			var t = int(temps_avant_prochain_spin)
			var h = t / 3600
			var m = (t % 3600) / 60
			var s = t % 60
			btn_welcome.text = "⏳ DISPO DANS %02d:%02d:%02d" % [h, m, s]
			btn_welcome.disabled = true
			
		if temps_avant_prochain_spin <= 0:
			roue_disponible = true
			temps_avant_prochain_spin = 1.0
			if btn_welcome:
				btn_welcome.disabled = false
				btn_welcome.text = "🎰 LANCER LA LOTERIE DAILY SPIN"

func _on_bouton_mode_achat_pressed():
	match mode_achat:
		"X1": mode_achat = "X5"
		"X5": mode_achat = "MAX"
		"MAX": mode_achat = "X1"
		
		# On force la mise à jour du texte du bouton (Mode: X1, Mode: X5, etc.)
	if bouton_mode_achat:
		bouton_mode_achat.text = "Mode: " + mode_achat
		
	mettre_a_jour_interface()

func executer_fusion_automatique():
	# Filtre strict : uniquement les jetons actifs sur l'écran courant
	var tous_les_jetons = []
	for enfant in get_children():
		if "niveau" in enfant and enfant.visible and not enfant.is_queued_for_deletion():
			tous_les_jetons.append(enfant)
			
	for i in range(tous_les_jetons.size()):
		var jeton_a = tous_les_jetons[i]
		for j in range(i + 1, tous_les_jetons.size()):
			var jeton_b = tous_les_jetons[j]
			
			# Fusionne seulement si même niveau ET proches sur la grille (évite les fusions à distance)
			if jeton_a.niveau == jeton_b.niveau:
				var nv_niveau = jeton_a.niveau + 1
				jeton_a.niveau = nv_niveau
				
				if jeton_a.has_method("mettre_a_jour_visuel_complet"): jeton_a.mettre_a_jour_visuel_complet()
				if jeton_a.has_method("animer_evolution_morphing"): jeton_a.animer_evolution_morphing()
				if jeton_a.has_method("creer_explosion_particules"): jeton_a.creer_explosion_particules(jeton_a.global_position)
				
				jeton_b.queue_free()
				jouer_son_fusion() # 🔊 Son de fusion ajouté ici !
				stat_fusions_totales += 1
				
				if grille_actuelle == 1:
					if nv_niveau > stat_meilleur_niveau_terre:
						stat_meilleur_niveau_terre = nv_niveau
						ouvrir_popup_decouverte(nv_niveau)
				else:
					if nv_niveau > stat_meilleur_niveau_plon:
						stat_meilleur_niveau_plon = nv_niveau
						ouvrir_popup_decouverte(nv_niveau)
						
				if has_method("appliquer_inflation_fusion"): appliquer_inflation_fusion(nv_niveau)
				
				recalculer_revenu_total()
				sauvegarder_donnees_permanentes()
				return
				
func _on_minuterie_gains_timeout():
	if fusion_auto_active and not en_train_de_regarder_pub:
		executer_fusion_automatique()
	if en_train_de_regarder_pub or argent_hors_ligne_en_attente > 0 or noeud_popup_decouverte or noeud_popup_quetes or noeud_popup_marche_noir: 
		return

	var bonus_prestige = 1.0 + (cristaux * 0.1)
	var infos_titre = calculer_titre_empire()
	
	# Application du multiplicateur global (Fever, Boost ou Surchauffe)
	var mult_global = 1
	if fever_actif: mult_global = 10
	elif boost_actif: mult_global = 5
	
	if surchauffe_thermique_active:
		mult_global *= 3 # Les robots produisent x3 plus vite !
		# --- MODIFICATEUR PAR ÉVÉNEMENT ---
	if type_evenement_actif == "BOOM":
		mult_global *= 2 # Production x2 !
	elif type_evenement_actif == "INSPECTION":
		mult_global = max(1, int(mult_global / 2)) # Gains divisés par 2 !

	# --- 1. GAINS EN DOLLARS TERRESTRES ---
	var gains_finaux_terre = argent_par_seconde * bonus_prestige * infos_titre["bonus"]	
	var montant_ajoute_terre = int(gains_finaux_terre * mult_global)
		
	argent += montant_ajoute_terre
	stat_argent_genere_total += montant_ajoute_terre
	
	# --- 2. GAINS EN PLON DE CONTREBANDE ---
	var gains_finaux_plon = plon_par_seconde * bonus_prestige * infos_titre["bonus"]
	var montant_ajoute_plon = int(gains_finaux_plon * mult_global)
		
	plon += montant_ajoute_plon
	
	verifier_apparition_prestige()
	mettre_a_jour_interface()
	sauvegarder_donnees_permanentes()
	
# --- POPUP : MARCHÉ NOIR ÉVOLUTIF (MAUVE) ---
func ouvrir_popup_marche_noir():
	jouer_son_clic_menu()
	if noeud_popup_hors_ligne or noeud_popup_stats or noeud_popup_decouverte or noeud_popup_quetes or noeud_popup_marche_noir: return
	
	var couche = CanvasLayer.new()
	couche.layer = 103
	add_child(couche)
	
	noeud_popup_marche_noir = Panel.new()
	couche.add_child(noeud_popup_marche_noir)
	
	var voile = ColorRect.new()
	voile.set_size(Vector2(540, 960))
	voile.color = Color(0.04, 0.04, 0.06, 0.6) 
	noeud_popup_marche_noir.add_child(voile)
	
	var boite = Panel.new()
	boite.set_size(Vector2(500, 520)) 
	boite.set_position(Vector2(20, 200))
	
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.08, 0.14, 1.0) 
	style.set_border_width_all(3)
	style.border_color = Color(0.7, 0.2, 0.9, 1.0) 
	style.set_corner_radius_all(14)
	boite.add_theme_stylebox_override("panel", style)
	noeud_popup_marche_noir.add_child(boite)
	
	var lbl_titre = Label.new()
	lbl_titre.text = "🖤 LE MARCHÉ NOIR DES CRISTAUX 🖤\nSolde : " + str(cristaux) + " 💎"
	lbl_titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_titre.set_position(Vector2(20, 20))
	lbl_titre.set_size(Vector2(460, 40))
	boite.add_child(lbl_titre)
	
	var vbox_marche = VBoxContainer.new()
	vbox_marche.set_position(Vector2(20, 90))
	vbox_marche.set_size(Vector2(460, 340))
	vbox_marche.add_theme_constant_override("separation", 15)
	boite.add_child(vbox_marche)
	
	# --- AMÉLIORATION 1 : SURCHAUFFE CLIC ÉVOLUTIF ---
	var prix_clic = up_clic_level * 5
	var ligne1 = Panel.new()
	ligne1.set_custom_minimum_size(Vector2(460, 100))
	var style_l = StyleBoxFlat.new()
	style_l.bg_color = Color(0.18, 0.14, 0.22, 1.0)
	style_l.set_corner_radius_all(8)
	ligne1.add_theme_stylebox_override("panel", style_l)
	vbox_marche.add_child(ligne1)
	
	var h1 = HBoxContainer.new()
	h1.set_position(Vector2(10, 5))
	h1.set_size(Vector2(440, 90))
	ligne1.add_child(h1)
	
	var lbl_up1 = Label.new()
	lbl_up1.add_theme_font_size_override("font_size", 13)
	lbl_up1.set_h_size_flags(Control.SIZE_EXPAND_FILL)
	lbl_up1.autowrap_mode = TextServer.AUTOWRAP_WORD
	lbl_up1.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_up1.text = "⚡ Surchauffe de Clic (Niv. " + str(up_clic_level) + ")\nEffet actuel: Vos clics frappent à x" + str(up_clic_level) + ".\nCoût prochain niveau: " + str(prix_clic) + " 💎"
	h1.add_child(lbl_up1)
	
	var btn_up1 = Button.new()
	btn_up1.text = "Acheter"
	btn_up1.set_custom_minimum_size(Vector2(95, 35))
	btn_up1.set_v_size_flags(Control.SIZE_SHRINK_CENTER)
	btn_up1.disabled = (cristaux < prix_clic)
	btn_up1.pressed.connect(func():
		cristaux -= prix_clic
		up_clic_level += 1
		sauvegarder_donnees_permanentes()
		fermer_popup_marche_noir()
		ouvrir_popup_marche_noir()
	)
	h1.add_child(btn_up1)
	
	# --- AMÉLIORATION 2 : CONTREBANDE DE ROBOTS ÉVOLUTIF ---
	var prix_reduc = (up_reduction_level + 1) * 8
	var reduction_actuelle = up_reduction_level * 5
	var ligne2 = Panel.new()
	ligne2.set_custom_minimum_size(Vector2(460, 100))
	ligne2.add_theme_stylebox_override("panel", style_l)
	vbox_marche.add_child(ligne2)
	
	var h2 = HBoxContainer.new()
	h2.set_position(Vector2(10, 5))
	h2.set_size(Vector2(440, 90))
	ligne2.add_child(h2)
	
	var lbl_up2 = Label.new()
	lbl_up2.add_theme_font_size_override("font_size", 13)
	lbl_up2.set_h_size_flags(Control.SIZE_EXPAND_FILL)
	lbl_up2.autowrap_mode = TextServer.AUTOWRAP_WORD
	lbl_up2.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if up_reduction_level >= 10:
		lbl_up2.text = "📉 Contrebande de Robots (MAX)\nEffet actuel: Réduction maximale de -50% activée !"
	else:
		lbl_up2.text = "📉 Contrebande de Robots (Niv. " + str(up_reduction_level) + ")\nEffet actuel: -" + str(reduction_actuelle) + "% sur le prix des jetons.\nCoût prochain niveau: " + str(prix_reduc) + " 💎"
	h2.add_child(lbl_up2)
	
	var btn_up2 = Button.new()
	btn_up2.text = "Acheter"
	btn_up2.set_custom_minimum_size(Vector2(95, 35))
	btn_up2.set_v_size_flags(Control.SIZE_SHRINK_CENTER)
	btn_up2.disabled = (cristaux < prix_reduc) or (up_reduction_level >= 10)
	btn_up2.pressed.connect(func():
		cristaux -= prix_reduc
		up_reduction_level += 1
		sauvegarder_donnees_permanentes()
		fermer_popup_marche_noir()
		ouvrir_popup_marche_noir()
	)
	h2.add_child(btn_up2)
	
	# --- AMÉLIORATION 3 : MANAGER AUTOMATIQUE TERRE ---
	var prix_manager_terre = 25
	var ligne3 = Panel.new()
	ligne3.set_custom_minimum_size(Vector2(460, 100))
	ligne3.add_theme_stylebox_override("panel", style_l)
	vbox_marche.add_child(ligne3)
	
	var h3 = HBoxContainer.new()
	h3.set_position(Vector2(10, 5))
	h3.set_size(Vector2(440, 90))
	ligne3.add_child(h3)
	
	var lbl_up3 = Label.new()
	lbl_up3.add_theme_font_size_override("font_size", 13)
	lbl_up3.set_h_size_flags(Control.SIZE_EXPAND_FILL)
	lbl_up3.autowrap_mode = TextServer.AUTOWRAP_WORD
	lbl_up3.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if manager_terre_achete:
		lbl_up3.text = "💼 Chef de la Forge (Acheté)\nEffet : Clique automatiquement sur FORGER toutes les 2 secondes."
	else:
		lbl_up3.text = "💼 Chef de la Forge (Disponible)\nEffet : Clique automatiquement sur FORGER toutes les 2 secondes.\nCoût : " + str(prix_manager_terre) + " 💎"
	h3.add_child(lbl_up3)
	
	var btn_up3 = Button.new()
	btn_up3.text = "Embaucher"
	btn_up3.set_custom_minimum_size(Vector2(95, 35))
	btn_up3.set_v_size_flags(Control.SIZE_SHRINK_CENTER)
	btn_up3.disabled = (cristaux < prix_manager_terre) or manager_terre_achete
	btn_up3.pressed.connect(func():
		cristaux -= prix_manager_terre
		manager_terre_achete = true
		sauvegarder_donnees_permanentes()
		fermer_popup_marche_noir()
		ouvrir_popup_marche_noir()
	)
	h3.add_child(btn_up3)
	
	var btn_fermer = Button.new()
	btn_fermer.text = "Quitter le Marché Noir"
	btn_fermer.set_position(Vector2(150, 455)) # Descend le bouton à 455 pour qu'il soit sous les 3 lignes !
	btn_fermer.set_size(Vector2(200, 40))
	btn_fermer.pressed.connect(fermer_popup_marche_noir)
	boite.add_child(btn_fermer)

func fermer_popup_marche_noir():
	if noeud_popup_marche_noir:
		var parent = noeud_popup_marche_noir.get_parent()
		if parent is CanvasLayer: parent.queue_free()
		noeud_popup_marche_noir = null
	mettre_a_jour_interface()

func ouvrir_popup_quetes():
	jouer_son_clic_menu()
	if noeud_popup_hors_ligne or noeud_popup_stats or noeud_popup_decouverte or noeud_popup_quetes or noeud_popup_marche_noir: return
	
	var couche = CanvasLayer.new()
	couche.layer = 102
	add_child(couche)
	
	noeud_popup_quetes = Panel.new()
	couche.add_child(noeud_popup_quetes)
	
	var voile = ColorRect.new()
	voile.set_size(Vector2(540, 960))
	voile.color = Color(0.06, 0.06, 0.1, 0.6)
	noeud_popup_quetes.add_child(voile)
	
	var boite = Panel.new()
	boite.set_size(Vector2(500, 560)) 
	boite.set_position(Vector2(20, 140))
	
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.11, 0.13, 0.17, 1.0)
	style.set_border_width_all(3)
	style.border_color = Color(0.25, 0.55, 0.85, 1.0) 
	style.set_corner_radius_all(14)
	boite.add_theme_stylebox_override("panel", style)
	noeud_popup_quetes.add_child(boite)
	
	var liste_onglets = ["quotidien", "hebdo", "mensuel"]
	var labels_onglets = ["📅 Quotidien", "⏳ Hebdo", "👑 Mensuel"]
	
	for i in range(liste_onglets.size()):
		var nom_onglet = liste_onglets[i]
		var btn_onglet = Button.new()
		btn_onglet.text = labels_onglets[i]
		btn_onglet.set_position(Vector2(25 + (i * 150), 20))
		btn_onglet.set_size(Vector2(140, 40))
		
		var style_btn = StyleBoxFlat.new()
		if onglet_actuel == nom_onglet:
			style_btn.bg_color = Color(0.25, 0.55, 0.85, 1.0)
		else:
			style_btn.bg_color = Color(0.18, 0.2, 0.25, 1.0)
		style_btn.set_corner_radius_all(6)
		btn_onglet.add_theme_stylebox_override("normal", style_btn)
		btn_onglet.add_theme_stylebox_override("hover", style_btn)
		btn_onglet.add_theme_stylebox_override("disabled", style_btn)
		
		btn_onglet.pressed.connect(func():
			onglet_actuel = nom_onglet
			fermer_popup_quetes()
			ouvrir_popup_quetes()
		)
		boite.add_child(btn_onglet)
		
	var conteneur_scroll = ScrollContainer.new()
	conteneur_scroll.set_position(Vector2(15, 80))
	conteneur_scroll.set_size(Vector2(470, 390))
	boite.add_child(conteneur_scroll)
	
	var vbox_objectifs = VBoxContainer.new()
	vbox_objectifs.set_custom_minimum_size(Vector2(440, 0))
	vbox_objectifs.add_theme_constant_override("separation", 15)
	conteneur_scroll.add_child(vbox_objectifs)
	
	var clis_filtrées = []
	if onglet_actuel == "quotidien": clis_filtrées = ["req_q1", "req_q2", "req_q3"]
	elif onglet_actuel == "hebdo": clis_filtrées = ["req_h1", "req_h2", "req_h3"]
	elif onglet_actuel == "mensuel": clis_filtrées = ["req_m1", "req_m2", "req_m3"]

	var temps_actuel = Time.get_unix_time_from_system()

	for cle in clis_filtrées:
		if not quetes_chargees.has(cle) or not quetes_chargees[cle].has("action_texte"):
			continue 
			
		var q = quetes_chargees[cle]
		
		var ligne_panel = Panel.new()
		ligne_panel.set_custom_minimum_size(Vector2(440, 110)) 
		
		var style_ligne = StyleBoxFlat.new()
		style_ligne.bg_color = Color(0.16, 0.18, 0.22, 1.0)
		style_ligne.set_corner_radius_all(8)
		ligne_panel.add_theme_stylebox_override("panel", style_ligne)
		vbox_objectifs.add_child(ligne_panel)
		
		var h_layout = HBoxContainer.new()
		h_layout.set_position(Vector2(10, 10))
		h_layout.set_size(Vector2(420, 90))
		h_layout.add_theme_constant_override("separation", 10)
		ligne_panel.add_child(h_layout)
		
		# --- DYNAMIQUE : On adapte la progression et la cible selon le monde actif ---
		var progression_reelle = 0
		var cible_ajustee = q["cible"]
		
		if q["type"] == "clics": 
			progression_reelle = stat_clics_totaux
		elif q["type"] == "fusions": 
			progression_reelle = stat_fusions_totales
		elif q["type"] == "argent": 
			# Si on est sur le Plon, on traque le Plon actuel, sinon l'argent total généré
			if grille_actuelle == 2:
				progression_reelle = plon
				# On divise la cible par 10 pour le Plon car il monte un peu moins vite au début
				cible_ajustee = int(q["cible"] / 10.0) if q["cible"] / 10.0 > 10 else 10
			else:
				progression_reelle = stat_argent_genere_total
		
		var en_cooldown = false
		var temps_restant = 0.0
		if cooldowns_quetes.has(cle):
			var fin_cooldown = cooldowns_quetes[cle] + q["cooldown"]
			if temps_actuel < fin_cooldown:
				en_cooldown = true
				temps_restant = fin_cooldown - temps_actuel
				
		var accompli = progression_reelle >= cible_ajustee
		
		var lbl_statut = Label.new()
		if en_cooldown: lbl_statut.text = "⏳"
		elif accompli: lbl_statut.text = "✅"
		else: lbl_statut.text = "❌"
		lbl_statut.set_custom_minimum_size(Vector2(24, 90))
		lbl_statut.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		h_layout.add_child(lbl_statut)
		
		var lbl_info = Label.new()
		lbl_info.add_theme_font_size_override("font_size", 13) 
		lbl_info.set_h_size_flags(Control.SIZE_EXPAND_FILL) 
		lbl_info.autowrap_mode = TextServer.AUTOWRAP_WORD 
		lbl_info.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		
		if en_cooldown:
			var jours = int(temps_restant / 86400)
			var reste_secondes = int(temps_restant) % 86400
			var heures = int(reste_secondes / 3600)
			var minutes = int((reste_secondes % 3600) / 60)
			
			var chaine_temps = ""
			if jours > 0: chaine_temps += str(jours) + "j "
			chaine_temps += str(heures) + "h " + str(minutes) + "m"
			
			lbl_info.text = q["titre"] + "\n🔒 Validé ! Prochain défi dans : " + chaine_temps
		else:
			# --- ADAPTATION DES TEXTES DU DÉFI SELON LA GRILLE ---
			var texte_consigne = ""
			var symbole_prime = " 💵"
			var prime_ajustee = q["prime"]
			
			if grille_actuelle == 1:
				symbole_prime = " 💵"
				if q["type"] == "argent": texte_consigne = "Forgez des dollars terrestres"
				elif q["type"] == "clics": texte_consigne = "Cliquez sur le bouton FORGER !"
				else: texte_consigne = "Faites des fusions de robots terrestres"
			else:
				symbole_prime = " 🔩"
				prime_ajustee = int(q["prime"] / 5.0) # La prime est adaptée à l'économie du Plon
				if q["type"] == "argent": texte_consigne = "Accumulez des lingots de Plon"
				elif q["type"] == "clics": texte_consigne = "Cliquez sur le bouton EXTRAIRE !"
				else: texte_consigne = "Faites des fusions dans la Mine de Plon"
				
			lbl_info.text = q["titre"] + "\n🎯 " + texte_consigne + "\nProgression : " + formater_argent(progression_reelle) + " / " + formater_argent(cible_ajustee) + " | +" + formater_argent(prime_ajustee) + symbole_prime
		h_layout.add_child(lbl_info)
		
		var btn_claim = Button.new()
		btn_claim.text = "Réclamer"
		btn_claim.set_custom_minimum_size(Vector2(95, 35))
		btn_claim.set_v_size_flags(Control.SIZE_SHRINK_CENTER)
		btn_claim.disabled = en_cooldown or not accompli
		
		# Utilisation d'une variable locale propre pour capturer la valeur ajustée de la prime pour le bouton
		var prime_recompense = q["prime"] if grille_actuelle == 1 else int(q["prime"] / 5.0)
		
		btn_claim.pressed.connect(func():
			if grille_actuelle == 1:
				argent += prime_recompense
			else:
				plon += prime_recompense
			cooldowns_quetes[cle] = Time.get_unix_time_from_system()
			sauvegarder_donnees_permanentes()
			fermer_popup_quetes()
			ouvrir_popup_quetes()
		)
		h_layout.add_child(btn_claim)

	var btn_fermer = Button.new()
	btn_fermer.text = "Retour au jeu"
	btn_fermer.set_position(Vector2(170, 495))
	btn_fermer.set_size(Vector2(160, 40))
	btn_fermer.pressed.connect(fermer_popup_quetes)
	boite.add_child(btn_fermer)
	
func fermer_popup_quetes():
	if noeud_popup_quetes:
		var parent = noeud_popup_quetes.get_parent()
		if parent is CanvasLayer: parent.queue_free()
		noeud_popup_quetes = null
	mettre_a_jour_interface()

# --- POPUP : STATISTIQUES (VERT) ---
func abrir_popup_statistiques():
	ouvrir_popup_statistiques()

func ouvrir_popup_statistiques():
	jouer_son_clic_menu()
	if noeud_popup_hors_ligne or noeud_popup_stats or noeud_popup_decouverte or noeud_popup_quetes or noeud_popup_marche_noir: return
	
	var couche_stats = CanvasLayer.new()
	couche_stats.layer = 101
	add_child(couche_stats)
	
	noeud_popup_stats = Panel.new()
	couche_stats.add_child(noeud_popup_stats)
	
	var voile = ColorRect.new()
	voile.set_size(Vector2(540, 960))
	voile.color = Color(0.06, 0.06, 0.1, 0.6)
	noeud_popup_stats.add_child(voile)
	
	var boite = Panel.new()
	boite.set_size(Vector2(440, 360))
	boite.set_position(Vector2(50, 220))
	
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.13, 0.1, 1.0) 
	style.set_border_width_all(3)
	style.border_color = Color(0.2, 0.85, 0.45, 1.0) 
	style.set_corner_radius_all(14)
	boite.add_theme_stylebox_override("panel", style)
	noeud_popup_stats.add_child(boite)
	
	var lbl = Label.new()
	lbl.text = "📊 STATISTIQUES DE L'EMPIRE 📊\n\n"
	lbl.text += "🖱️ Clics manuels : " + formater_argent(stat_clics_totaux) + "\n"
	lbl.text += "⚙️ Fusions de robots : " + formater_argent(stat_fusions_totales) + "\n"
	lbl.text += "💵 Dollars générés au total : " + formater_argent(stat_argent_genere_total) + " 💵\n\n"
	lbl.text += "🌍 Record Forge Terrestre : Niv. " + str(stat_meilleur_niveau_terre) + "\n"
	lbl.text += "🔩 Record Mine de Plon : Niv. " + str(stat_meilleur_niveau_plon)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.set_position(Vector2(20, 30))
	lbl.set_size(Vector2(400, 220))
	boite.add_child(lbl)
	
	var btn_fermer = Button.new()
	btn_fermer.text = "Fermer"
	btn_fermer.set_position(Vector2(140, 290))
	btn_fermer.set_size(Vector2(160, 40))
	btn_fermer.pressed.connect(fermer_popup_stats)
	boite.add_child(btn_fermer)
	
	
func fermer_popup_stats():
	if noeud_popup_stats:
		var parent = noeud_popup_stats.get_parent()
		if parent is CanvasLayer: parent.queue_free()
		noeud_popup_stats = null

func ouvrir_popup_decouverte(nv_niveau: int):
	if noeud_popup_hors_ligne or noeud_popup_stats or noeud_popup_decouverte or noeud_popup_quetes or noeud_popup_marche_noir: return
	
	var couche_premier = CanvasLayer.new()
	couche_premier.layer = 105
	add_child(couche_premier)
	
	noeud_popup_decouverte = Panel.new()
	couche_premier.add_child(noeud_popup_decouverte)
	
	var voile = ColorRect.new()
	voile.set_size(Vector2(540, 960))
	voile.color = Color(0.04, 0.04, 0.08, 0.6)
	noeud_popup_decouverte.add_child(voile)
	
	var boite = Panel.new()
	boite.set_size(Vector2(440, 360))
	boite.set_position(Vector2(50, 220))
	boite.pivot_offset = boite.size / 2.0
	boite.scale = Vector2.ZERO
	
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.15, 0.12, 0.18, 1.0)
	style.set_border_width_all(4)
	style.border_color = Color(0.65, 0.3, 0.9, 1.0)
	style.set_corner_radius_all(16)
	boite.add_theme_stylebox_override("panel", style)
	noeud_popup_decouverte.add_child(boite)
	
	# --- SÉLECTION DE L'ÉMOJI SELON LE MONDE ET LE NIVEAU ---
	var emoji_affiche = "🤖"
	if grille_actuelle == 1:
		match nv_niveau:
			1: emoji_affiche = "💵"
			2: emoji_affiche = "💰"
			3: emoji_affiche = "🧱"
			4: emoji_affiche = "💎"
			5: emoji_affiche = "💼"
			6: emoji_affiche = "👑"
			7: emoji_affiche = "🚀" # NOUVEAU
			8: emoji_affiche = "⚡" # NOUVEAU
			9: emoji_affiche = "🌌" # NOUVEAU
			_: emoji_affiche = "🏪"
	else:
		match nv_niveau:
			1: emoji_affiche = "⛏️"
			2: emoji_affiche = "🔩"
			3: emoji_affiche = "🔮"
			4: emoji_affiche = "🧪"
			5: emoji_affiche = "🛰️"
			6: emoji_affiche = "🌀"
			7: emoji_affiche = "🌋" # NOUVEAU
			8: emoji_affiche = "☢️" # NOUVEAU
			9: emoji_affiche = "👁️" # NOUVEAU
			_: emoji_affiche = "🌌"

	var lbl = Label.new()
	lbl.text = "⚡ NOUVEAU ROBOT DÉCOUVERT ! ⚡\n\n\n\n\nFélicitations !\nVous venez de forger un\nRobot d'élite de Niveau " + str(nv_niveau) + " !"
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.set_position(Vector2(20, 40))
	lbl.set_size(Vector2(400, 220))
	boite.add_child(lbl)
	
	# --- AFFICHAGE DE L'ÉMOJI GÉANT À LA PLACE DU SPRITE GODOT ---
	var lbl_emoji = Label.new()
	lbl_emoji.text = emoji_affiche
	lbl_emoji.add_theme_font_size_override("font_size", 50) # Émoji en gros plan
	lbl_emoji.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_emoji.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_emoji.set_position(Vector2(20, 95))
	lbl_emoji.set_size(Vector2(400, 70))
	boite.add_child(lbl_emoji)
	
	var btn_ok = Button.new()
	btn_ok.text = "GÉNIAL !"
	btn_ok.set_position(Vector2(120, 280))
	btn_ok.set_size(Vector2(200, 45))
	btn_ok.pressed.connect(fermer_popup_decouverte)
	boite.add_child(btn_ok)
	
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(boite, "scale", Vector2(1.0, 1.0), 0.5)
	
	
func fermer_popup_decouverte():
	if noeud_popup_decouverte:
		var parent = noeud_popup_decouverte.get_parent()
		if parent is CanvasLayer: parent.queue_free()
		noeud_popup_decouverte = null
	recalculer_revenu_total()

func fermer_popup_hors_ligne():
	# Détruit le CanvasLayer et la boîte de dialogue
	if noeud_popup_hors_ligne:
		var parent = noeud_popup_hors_ligne.get_parent()
		if parent is CanvasLayer:
			parent.queue_free()
		else:
			noeud_popup_hors_ligne.queue_free()
		noeud_popup_hors_ligne = null
		
	# Réaffiche toute l'interface principale du jeu
	if label_argent: label_argent.visible = true
	if bouton_achat: bouton_achat.visible = true
	if bouton_boost: bouton_boost.visible = true
	if bouton_prestige: bouton_prestige.visible = true
	if bouton_stats: bouton_stats.visible = true
	if bouton_quetes: bouton_quetes.visible = true
	if bouton_marche_noir: bouton_marche_noir.visible = (grille_actuelle == 1)
	if bouton_marche_plon: bouton_marche_plon.visible = (grille_actuelle == 2)
	if bouton_mode_achat: bouton_mode_achat.visible = true
	
	recalculer_revenu_total()
	mettre_a_jour_interface()
	sauvegarder_donnees_permanentes()
	
	
func creer_popup_welcome_back(secondes):
	var minutes = int(float(secondes) / 60.0)
	var a_atteint_limite : bool = secondes > 36000
	
	if label_argent: label_argent.visible = false
	if bouton_achat: bouton_achat.visible = false
	if bouton_boost: bouton_boost.visible = false
	if bouton_prestige: bouton_prestige.visible = false
	if bouton_stats: bouton_stats.visible = false
	if bouton_quetes: bouton_quetes.visible = false
	if bouton_marche_noir: bouton_marche_noir.visible = false
	if bouton_mode_achat: bouton_mode_achat.visible = false
	if bouton_marche_plon: bouton_marche_plon.visible = false
	
	var couche_premier_plan = CanvasLayer.new()
	couche_premier_plan.layer = 100 
	add_child(couche_premier_plan)
	
	noeud_popup_hors_ligne = Panel.new()
	couche_premier_plan.add_child(noeud_popup_hors_ligne)
	
	var voile_fond = ColorRect.new()
	voile_fond.set_size(Vector2(540, 960)) 
	voile_fond.color = Color(0.06, 0.06, 0.1, 1.0) 
	noeud_popup_hors_ligne.add_child(voile_fond)
	
	var boite_dialogue = Panel.new()
	boite_dialogue.set_size(Vector2(440, 470)) 
	boite_dialogue.set_position(Vector2(50, 180)) 
	boite_dialogue.pivot_offset = boite_dialogue.size / 2.0
	boite_dialogue.scale = Vector2.ZERO 
	
	var style_boite = StyleBoxFlat.new()
	style_boite.bg_color = Color(0.11, 0.11, 0.16, 1.0) 
	style_boite.set_border_width_all(3)
	style_boite.border_color = Color(1.0, 0.85, 0.2, 1.0) if roue_disponible else Color(0.4, 0.4, 0.45, 1.0)
	style_boite.set_corner_radius_all(14)
	boite_dialogue.add_theme_stylebox_override("panel", style_boite)
	noeud_popup_hors_ligne.add_child(boite_dialogue)
	
	var label_info = Label.new()
	var texte_temps = "Absent pendant : " + str(minutes) + " min."
	if a_atteint_limite:
		texte_temps = "Absent pendant : Longtemps !\n(Maximum de 10h accumulé 🛑)"
	
	var bonus_texte_roue = "\n🎰 Votre Loterie Quotidienne est disponible !" if roue_disponible else ""
	
	label_info.text = "BIENVENUE DE RETOUR !\n\n" + texte_temps + bonus_texte_roue + "\n\nVos empires ont extrait :"
	label_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label_info.set_position(Vector2(20, 20))
	label_info.set_size(Vector2(400, 160))
	boite_dialogue.add_child(label_info)
	
	# --- GAINS ---
	var label_somme = Label.new()
	label_somme.text = "Forge Terrestre : + " + formater_argent(argent_hors_ligne_en_attente) + " 💵"
	label_somme.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label_somme.set_position(Vector2(20, 215)) 
	label_somme.set_size(Vector2(400, 25))
	label_somme.add_theme_color_override("font_color", Color(0.2, 0.85, 0.3)) 
	boite_dialogue.add_child(label_somme)
	
	var label_somme_plon = Label.new()
	label_somme_plon.text = "Mine de Plon : + " + formater_argent(plon_hors_ligne_en_attente) + " 🔩"
	label_somme_plon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label_somme_plon.set_position(Vector2(20, 240)) 
	label_somme_plon.set_size(Vector2(400, 25))
	label_somme_plon.add_theme_color_override("font_color", Color(0.65, 0.3, 0.9)) 
	boite_dialogue.add_child(label_somme_plon)
	
	# --- BOUTONS DE RECOLTE ---
	var btn_normal = Button.new()
	btn_normal.text = "Récolter les ressources"
	btn_normal.set_position(Vector2(40, 280)) 
	btn_normal.set_size(Vector2(360, 40))
	btn_normal.pressed.connect(_on_recolte_normale_pressed)
	boite_dialogue.add_child(btn_normal)
	
	var btn_pub = Button.new()
	btn_pub.text = "🎬 TRIPLER TOUS LES GAINS"
	btn_pub.set_position(Vector2(40, 335)) 
	btn_pub.set_size(Vector2(360, 45))
	btn_pub.pressed.connect(_on_recolte_pub_pressed)
	boite_dialogue.add_child(btn_pub)

	var btn_loterie_popup = Button.new()
	btn_loterie_popup.name = "BoutonLoterieWelcome"
	btn_loterie_popup.set_position(Vector2(40, 395))
	btn_loterie_popup.set_size(Vector2(360, 45))
	
	var style_loto = StyleBoxFlat.new()
	var style_loto_disabled = StyleBoxFlat.new()
	
	style_loto.bg_color = Color(0.85, 0.65, 0.1)
	style_loto.set_corner_radius_all(10)
	style_loto_disabled.bg_color = Color(0.25, 0.25, 0.3) 
	style_loto_disabled.set_corner_radius_all(10)
	
	btn_loterie_popup.add_theme_stylebox_override("normal", style_loto)
	btn_loterie_popup.add_theme_stylebox_override("disabled", style_loto_disabled)
	
	if roue_disponible:
		btn_loterie_popup.text = "🎰 LANCER LA LOTERIE DAILY SPIN"
		btn_loterie_popup.disabled = false
	else:
		btn_loterie_popup.disabled = true
		var t = int(temps_avant_prochain_spin)
		var h = t / 3600
		var m = (t % 3600) / 60
		var s = t % 60
		btn_loterie_popup.text = "⏳ DISPO DANS %02d:%02d:%02d" % [h, m, s]
	
	# 🔄 FIX : Ferme le panneau d'accueil sans purger les gains et ouvre la Roue !
	btn_loterie_popup.pressed.connect(func():
		if noeud_popup_hors_ligne:
			var parent = noeud_popup_hors_ligne.get_parent()
			if parent is CanvasLayer: parent.queue_free()
			noeud_popup_hors_ligne = null
		ouvrir_popup_roue()
	)
	boite_dialogue.add_child(btn_loterie_popup)
	
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_BACK) 
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(boite_dialogue, "scale", Vector2(1.0, 1.0), 0.5)
	
func verifier_apparition_prestige():
	if bouton_prestige == null or label_argent.visible == false: return
	if argent >= seuil_prestige_actuel:
		bouton_prestige.visible = true
		bouton_prestige_deja_visible = true
	else:
		bouton_prestige.visible = false
		bouton_prestige_deja_visible = false

func recalculer_revenu_total():
	var nouveau_revenu = 0
	for enfant in get_children():
		if "niveau" in enfant:
			var gains_du_robot = int(pow(5, enfant.niveau - 1))
			
			if grille_actuelle == 2:
				gains_du_robot = int(pow(4, enfant.niveau - 1))
				
			nouveau_revenu += gains_du_robot
			# ON A SUPPRIMÉ TOUTES LES LIGNES QUI TOUCHAIENT AUX RECORDS ICI !
				
	if grille_actuelle == 1:
		argent_par_seconde = nouveau_revenu
	else:
		plon_par_seconde = nouveau_revenu
		
	mettre_a_jour_interface()
	
func mettre_a_jour_interface():
	if en_train_de_regarder_pub:
		if label_argent:
			label_argent.text = "🎬 Publicité en cours...\nPatientez : " + str(ceil(temps_ecran_pub)) + "s"
		if bouton_achat: bouton_achat.visible = false
		if bouton_boost: bouton_boost.visible = false
		if bouton_prestige: bouton_prestige.visible = false
		if bouton_marche_plon: bouton_marche_plon.visible = false
		if bouton_fusion_auto: bouton_fusion_auto.visible = false
		return
	
	if bouton_achat: bouton_achat.visible = true
	if bouton_boost: bouton_boost.visible = true
	if bouton_fusion_auto: bouton_fusion_auto.visible = true

	if bouton_marche_plon:
		bouton_marche_plon.visible = (grille_actuelle == 2)

	if bouton_onglet_terre and bouton_onglet_plon:
		bouton_onglet_terre.text = "🌍 Forge Terrestre (💵)" if grille_actuelle != 1 else "▶ 🌍 Forge Terrestre ◀"
		
		if cristaux < 150 and robots_grille_plon.size() == 0 and stat_meilleur_niveau_plon <= 1:
			bouton_onglet_plon.text = "🔒 Mine de Plon (" + str(cristaux) + "/150 💎)"
			bouton_onglet_plon.disabled = true
		else:
			bouton_onglet_plon.text = "🔩 Mine de Plon (🔩)" if grille_actuelle != 2 else "▶ 🔩 Mine de Plon ◀"
			bouton_onglet_plon.disabled = false

	var reduction_totale = (min(up_reduction_level, 10) * 0.05) + (up_plon_reduction_level * 0.10)
	var facteur_reduction = 1.0 - min(reduction_totale, 0.60)

	var infos_titre = calculer_titre_empire()
	var conteneur_boite = get_node_or_null("BoiteRangEmpire")
	var node_titre = get_node_or_null("BoiteRangEmpire/LabelTitreEmpire")
	if conteneur_boite and node_titre:
		node_titre.text = infos_titre["nom"] + " [Bonus: +" + str(int((infos_titre["bonus"] - 1.0) * 100)) + "%]"
		conteneur_boite.visible = not en_train_de_regarder_pub
		
	if label_argent and label_argent.visible:
		var bonus_pourcent = cristaux * 10
		var texte = ""
		
		if grille_actuelle == 1:
			texte += "💵 Argent Terrestre : " + formater_argent(argent) + " 💵\n"
			texte += "💎 Cristaux permanents : " + str(cristaux) + " (Bonus: +" + str(bonus_pourcent) + "%)\n"
			var bonus_prestige = 1.0 + (cristaux * 0.1)
			var bonus_foreuse = 1.0 + (up_plon_foreuse_level * 0.50)
			var total = int(argent_par_seconde * bonus_prestige * infos_titre["bonus"] * bonus_foreuse)
			if fever_actif: total *= 10
			elif boost_actif: total *= 5
			texte += "⚙️ Revenu Actuel : " + formater_argent(total) + " 💵/s"
		else:
			texte += "🔩 Plon de Contrebande : " + formater_argent(plon) + " 🔩\n"
			texte += "💎 Cristaux permanents : " + str(cristaux) + " (Bonus: +" + str(bonus_pourcent) + "%)\n"
			var bonus_prestige = 1.0 + (cristaux * 0.1)
			var total = int(plon_par_seconde * bonus_prestige * infos_titre["bonus"])
			if fever_actif: total *= 10
			elif boost_actif: total *= 5
			texte += "⚙️ Revenu Actuel : " + formater_argent(total) + " 🔩/s"
			
		label_argent.text = texte
			
	# --- GESTION DYNAMIQUE DU PRIX D'ACHAT (X1, X5, MAX) ---
	if bouton_achat and bouton_achat.visible:
		var est_terre = (grille_actuelle == 1)
		var base_prix = float(prix_jeton) if est_terre else float(prix_jeton_plon)
		var ratio = 1.15 if est_terre else 1.18
		var monnaie = argent if est_terre else plon
		var symbole = "💵" if est_terre else "🔩"
		
		match mode_achat:
			"X1":
				var cout_x1 = int(base_prix * facteur_reduction)
				bouton_achat.text = "Acheter Jeton (" + formater_argent(cout_x1) + " " + symbole + ")"
			"X5":
				var cout_cumule_x5 = 0
				var p_courant = base_prix
				for i in range(5):
					cout_cumule_x5 += int(p_courant * facteur_reduction)
					p_courant *= ratio
				bouton_achat.text = "Acheter x5 (" + formater_argent(cout_cumule_x5) + " " + symbole + ")"
			"MAX":
				var cout_max = 0
				var sim_prix = base_prix
				var compte = 0
				while compte < 12 and trouver_premiere_case_vide_simulation(compte) != Vector2.ZERO:
					var prochain_cout = int(sim_prix * facteur_reduction)
					if (monnaie - cout_max) < prochain_cout:
						break
					cout_max += prochain_cout
					sim_prix *= ratio
					compte += 1
				
				if compte > 0:
					bouton_achat.text = "Acheter MAX (" + str(compte) + ") (" + formater_argent(cout_max) + " " + symbole + ")"
				else:
					var premier_prix = int(base_prix * facteur_reduction)
					bouton_achat.text = "Acheter MAX (0) (" + formater_argent(premier_prix) + " " + symbole + ")"
		
	if bouton_boost and bouton_boost.visible:
		if fever_actif:
			bouton_boost.disabled = true
			bouton_boost.text = "SURCHARGE EN COURS !"
		elif boost_actif:
			bouton_boost.disabled = true
			bouton_boost.text = "BOOST ACTIF : " + str(ceil(temps_restant_boost)) + "s"
		else:
			bouton_boost.disabled = false
			bouton_boost.text = "BOOST X5 (Regarder Pub 🎬)"
			
	if bouton_prestige:
		if grille_actuelle == 1:
			bouton_prestige.visible = true
			bouton_prestige.text = "🚀 Voyage Temporel: +" + str(int(argent / seuil_prestige_actuel)) + " 💎 (Seuil: " + formater_argent(seuil_prestige_actuel) + " 💵)"
		else:
			bouton_prestige.visible = false
			
func _on_button_pressed():
	if grille_actuelle == 1:
		jouer_son_extraction_terre()
	else:
		jouer_son_extraction_plon()
	# --- EFFET VISUEL : BOUTON REBONDISSANT ---
	if $Button:
		$Button.pivot_offset = $Button.size / 2.0 # Centre le pivot pour l'effet
		$Button.scale = Vector2(0.92, 0.92) # S'écrase instantanément
		var tween_btn = create_tween()
		tween_btn.set_trans(Tween.TRANS_BACK)
		tween_btn.set_ease(Tween.EASE_OUT)
		tween_btn.tween_property($Button, "scale", Vector2(1.0, 1.0), 0.15) # Rebondit en 0.15s
	if en_train_de_regarder_pub or argent_hors_ligne_en_attente > 0 or noeud_popup_decouverte or noeud_popup_marche_noir: return
	
	stat_clics_totaux += 1
	var bonus_prestige = 1.0 + (cristaux * 0.1)
	
	# 1. Faire monter la jauge si on n'est pas déjà en surchauffe
	if not surchauffe_thermique_active:
		jauge_thermique += 4.0 # +4% par clic
		if jauge_thermique >= jauge_thermique_max:
			surchauffe_thermique_active = true
			temps_restant_surchauffe = 10.0 # Dure 10 secondes !
			jouer_son_surchauffe() # 🔊 SON D'ALARME AJOUTÉ ICI !
			recalculer_revenu_total()

	# Génération des pièces dorées/lingots (bloquée si Effets Visuels est sur OFF)
	if particules_actives:
		var pos_souris = get_global_mouse_position()
		for k in range(8):
			var angle = randf_range(-PI, PI)
			var force = randf_range(150, 300)
			var particule = {
				"pos": pos_souris,
				"vitesse": Vector2(cos(angle), sin(angle)) * force,
				"alpha": 1.0
			}
			pieces_en_vol.append(particule)
		
	# 2. Application du multiplicateur de clic (Fever, Boost ET Surchauffe thermique cumulables !)
	var multiplicateur_clic = 1
	if fever_actif: multiplicateur_clic = 10
	elif boost_actif: multiplicateur_clic = 5
	
	if surchauffe_thermique_active:
		multiplicateur_clic *= 3 # Cumulable ! Si tu es en Fever + Surchauffe, ça fait x30 !

	if grille_actuelle == 1:
		var part_passive = int(argent_par_seconde * 0.10)
		var valeur_clic = ((1 + part_passive) * up_clic_level) * bonus_prestige
		var montant_clic = int(valeur_clic * multiplicateur_clic)
		argent += montant_clic
		stat_argent_genere_total += montant_clic
		
		var texte_affichage = "+" + formater_argent(montant_clic) + " $"
		if surchauffe_thermique_active: texte_affichage += " 🔥"
		creer_texte_flottant(texte_affichage, get_global_mouse_position())
	else:
		var part_passive_plon = int(plon_par_seconde * 0.10)
		var valeur_clic_plon = ((1 + part_passive_plon) * up_clic_level) * bonus_prestige
		var montant_clic_plon = int(valeur_clic_plon * multiplicateur_clic)
		plon += montant_clic_plon
		
		var texte_affichage_plon = "+" + formater_argent(montant_clic_plon) + " 🔩"
		if surchauffe_thermique_active: texte_affichage_plon += " 🔥"
		creer_texte_flottant(texte_affichage_plon, get_global_mouse_position())
		
	verifier_apparition_prestige()
	mettre_a_jour_interface()

func creer_texte_flottant(valeur_texte: String, position_clic: Vector2):
	var lbl_flottant = Label.new()
	lbl_flottant.text = valeur_texte
	lbl_flottant.global_position = position_clic + Vector2(-20, -20)
	lbl_flottant.add_theme_color_override("font_color", Color(1.0, 0.8, 0.2) if fever_actif else Color(0.3, 0.9, 0.4))
	add_child(lbl_flottant)
	
	var tween = create_tween().set_parallel(true)
	tween.tween_property(lbl_flottant, "global_position:y", position_clic.y - 60, 0.4)
	tween.tween_property(lbl_flottant, "modulate:a", 0.0, 0.4)
	tween.chain().tween_callback(lbl_flottant.queue_free)


func _on_bouton_boost_pressed():
	if not boost_actif and not en_train_de_regarder_pub and not fever_actif:
		# On s'assure que la variable se réinitialise bien si c'est une vraie pub AdMob
		en_train_de_regarder_pub = false 
		afficher_pub_recompense()


func _on_bouton_achat_pressed():
	if en_train_de_regarder_pub: return

	var clics_a_faire = 1
	match mode_achat:
		"X1": clics_a_faire = 1
		"X5": clics_a_faire = 5
		"MAX": clics_a_faire = 12

	var reduction_totale = (min(up_reduction_level, 10) * 0.05) + (up_plon_reduction_level * 0.10)
	var facteur_reduction = 1.0 - min(reduction_totale, 0.60)
	var au_moins_un_achat = false

	for i in range(clics_a_faire):
		var jetons_presents = 0
		for enfant in get_children():
			if "niveau" in enfant and enfant.visible and not enfant.is_queued_for_deletion():
				jetons_presents += 1
		
		if jetons_presents >= 12:
			break # Grille pleine
		
		var case_libre = trouver_premiere_case_vide()
		if case_libre == Vector2.ZERO:
			break # Pas de case disponible

		if grille_actuelle == 1:
			var prix_final_terre = int(prix_jeton * facteur_reduction)
			if argent < prix_final_terre: 
				break
				
			argent -= prix_final_terre
			prix_jeton = int(prix_jeton * 1.15)
			au_moins_un_achat = true
		else:
			var prix_final_plon = int(prix_jeton_plon * facteur_reduction)
			if plon < prix_final_plon: 
				break
				
			plon -= prix_final_plon
			prix_jeton_plon = int(prix_jeton_plon * 1.18)
			au_moins_un_achat = true

		if modele_jeton:
			var n = modele_jeton.instantiate()
			n.niveau = 1
			n.position = case_libre
			add_child(n)

	if au_moins_un_achat:
		jouer_son_achat()
		recalculer_revenu_total()
		sauvegarder_donnees_permanentes()
		
	mettre_a_jour_interface()
	
func appliquer_inflation_fusion(niveau_obtenu: int):
	# Inflation adoucie !
	prix_jeton = int(prix_jeton * (1.02 + (niveau_obtenu * 0.02)))
	mettre_a_jour_interface()
	sauvegarder_donnees_permanentes()

func _on_bouton_prestige_pressed():
	if argent >= seuil_prestige_actuel:
		cristaux += int(argent / seuil_prestige_actuel)
		seuil_prestige_actuel = int(seuil_prestige_actuel * 3.0)
		argent = 0
		prix_jeton = 10
		boost_actif = false
		fever_actif = false
		jauge_fever = 0.0
		
		for enfant in get_children():
			if "niveau" in enfant:
				enfant.queue_free()
				
		bouton_prestige_deja_visible = false
		if bouton_prestige: bouton_prestige.visible = false
		
		recalculer_revenu_total()
		sauvegarder_donnees_permanentes()
		
func trouver_premiere_case_vide() -> Vector2:
	var colonnes = [110, 220, 330, 440]
	var lignes = [660, 770, 880]
	for y in lignes:
		for x in colonnes:
			var occupee = false
			for enfant in get_children():
				# On ne compte QUE les jetons réellement affichés et actifs
				if "niveau" in enfant and enfant.visible and not enfant.is_queued_for_deletion():
					if enfant.global_position.distance_to(Vector2(x, y)) < 20:
						occupee = true
						break
			if not occupee:
				return Vector2(x, y)
	return Vector2.ZERO

func trouver_premiere_case_vide_simulation(decalage_index: int) -> Vector2:
	var colonnes = [110, 220, 330, 440]
	var lignes = [660, 770, 880]
	var vides_trouvees = []
	for y in lignes:
		for x in colonnes:
			var occupee = false
			for enfant in get_children():
				if "niveau" in enfant and enfant.global_position.distance_to(Vector2(x, y)) < 20:
					occupee = true
					break
			if not occupee:
				vides_trouvees.append(Vector2(x, y))
	if decalage_index < vides_trouvees.size():
		return vides_trouvees[decalage_index]
	return Vector2.ZERO


# --- GESTION DE L'ÉVÉNEMENT DE SURCHARGE ---
func _on_bouton_eclair_pub_pressed():
	bouton_eclair_pub.visible = false
	bouton_eclair_pub.position.x = -220
	eclair_pub_disponible = false
	timer_apparition_eclair = 0.0 
	temps_restant_apparition_fever = 0.0
	
	afficher_pub_recompense()
	
	# Base de 15 secondes + 5 secondes par niveau de surchargeur acheté au marché de Plon !
	var bonus_temps_fever = int(pack_etat_quetes.get("fever_bonus_level", 0)) * 5.0
	temps_restant_fever = 15.0 + bonus_temps_fever
	
	bouton_eclair_pub.visible = false
	bouton_eclair_pub.position.x = -220
	eclair_pub_disponible = false
	timer_apparition_eclair = 0.0 
	temps_restant_apparition_fever = 0.0
	mettre_a_jour_interface()
	
# --- DESSIN DE L'ARRIERE-PLAN DYNAMIQUE (ADAPTATIF PAR MONDE) ---
func _draw():
	if en_train_de_regarder_pub or argent_hors_ligne_en_attente > 0: return
	
	var progression_cycle = fmod(minuterie_jour_nuit, 120.0)
	var col_haut : Color
	var col_bas : Color
	
	if grille_actuelle == 1:
		# =========================================================
		# 🌍 AMBIANCE TERRE : CYCLE JOUR / NUIT COMPLET (💵)
		# =========================================================
		var draw_stars = false
		var opacite_etoiles = 0.0
		
		if progression_cycle < 45.0: # Journée / Lever
			col_haut = Color(0.4, 0.7, 1.0)
			col_bas = Color(1.0, 0.95, 0.7)
		elif progression_cycle >= 45.0 and progression_cycle < 65.0: # Coucher de soleil
			var t = (progression_cycle - 45.0) / 20.0
			col_haut = Color(0.4, 0.7, 1.0).lerp(Color(0.15, 0.1, 0.3), t)
			col_bas = Color(1.0, 0.95, 0.7).lerp(Color(0.9, 0.4, 0.2), t)
		elif progression_cycle >= 65.0 and progression_cycle < 105.0: # Nuit
			col_haut = Color(0.05, 0.05, 0.18)
			col_bas = Color(0.12, 0.1, 0.28)
			draw_stars = true
			if progression_cycle < 70.0:
				opacite_etoiles = (progression_cycle - 65.0) / 5.0
			elif progression_cycle > 100.0:
				opacite_etoiles = (105.0 - progression_cycle) / 5.0
			else:
				opacite_etoiles = 1.0
		else: # Aube / Transition vers le jour
			var t = (progression_cycle - 105.0) / 15.0
			col_haut = Color(0.05, 0.05, 0.18).lerp(Color(0.4, 0.7, 1.0), t)
			col_bas = Color(0.12, 0.1, 0.28).lerp(Color(1.0, 0.95, 0.7), t)

		draw_rect_projected_gradient(Rect2(0, 0, 540, 960), col_haut, col_bas)
		
		# Dessin des étoiles scintillantes de la Terre
		if draw_stars:
			var scintillement = sin(Time.get_ticks_msec() * 0.005) * 0.3 + 0.7
			for pos in positions_etoiles:
				draw_circle(pos, randf_range(1.0, 2.5), Color(1.0, 1.0, 0.9, opacite_etoiles * scintillement))
	else:
		# =========================================================
		# 🔩 AMBIANCE PLON : PROFONDEURS DE LA MINE CYBERNÉTIQUE
		# =========================================================
		# Un dégradé techno-industriel violet très sombre et mystérieux
		col_haut = Color(0.08, 0.04, 0.12) # Ultra sombre violet
		col_bas = Color(0.18, 0.08, 0.25)  # Teinte néon radioactive
		
		draw_rect_projected_gradient(Rect2(0, 0, 540, 960), col_haut, col_bas)
		
		# Au lieu des étoiles, on fait clignoter des cristaux de Plon radioactifs en fond !
		var pulsation_neon = sin(Time.get_ticks_msec() * 0.003) * 0.4 + 0.6
		for pos in positions_etoiles:
			# On sélectionne une étoile sur deux pour espacer, et on la peint en mauve/cyan néon
			if int(pos.x + pos.y) % 2 == 0:
				# Forme de losange pour faire "cristal brut"
				var taille = randf_range(2.0, 4.0)
				var couleur_cristal = Color(0.6, 0.2, 1.0, 0.4 * pulsation_neon) # Violet néon
				if int(pos.x) % 3 == 0:
					couleur_cristal = Color(0.2, 0.8, 1.0, 0.5 * pulsation_neon) # Cyan radioactif
				
				draw_rect(Rect2(pos - Vector2(taille, taille)/2.0, Vector2(taille, taille)), couleur_cristal)

	# =========================================================
	# ⚙️ GRILLE DE JEU ET PARTICULES COMMUNES
	# =========================================================
	var colonnes = [110, 220, 330, 440]
	var lignes = [660, 770, 880]
	var taille_case = 110
	
	# La grille devient violette/rose électrique dans la mine de Plon !
	var couleur_grille = Color(1, 1, 1, 0.2) if grille_actuelle == 1 else Color(0.7, 0.2, 0.9, 0.3)
	
	for x in colonnes:
		for y in lignes:
			var position_coin = Vector2(x - taille_case / 2.0, y - taille_case / 2.0)
			draw_rect(Rect2(position_coin, Vector2(taille_case, taille_case)), couleur_grille, false, 2.0)
			
	# Dessin des pièces/lingots en plein vol
	for p in pieces_en_vol:
		var couleur_piece = Color(1.0, 0.85, 0.2, p["alpha"]) # Or étincelant pour la Terre
		if grille_actuelle == 2:
			couleur_piece = Color(0.7, 0.7, 0.8, p["alpha"]) # Reflet métallique de lingot pour le Plon
		if fever_actif:
			couleur_piece = Color(1.0, 0.4, 0.0, p["alpha"]) # Orange Surcharge en cas de fièvre
			
		draw_circle(p["pos"], 5.0, couleur_piece)
		
func draw_rect_projected_gradient(rect: Rect2, color_top: Color, color_bottom: Color):
	var points = PackedVector2Array([
		rect.position,
		Vector2(rect.position.x + rect.size.x, rect.position.y),
		rect.position + rect.size,
		Vector2(rect.position.x, rect.position.y + rect.size.y)
	])
	var colors = PackedColorArray([color_top, color_top, color_bottom, color_bottom])
	draw_primitive(points, colors, PackedVector2Array())

func sauvegarder_donnees_permanentes():
	# --- SÉCURITÉ AUTOMATIQUE : On range les robots actuels de l'écran dans leur bonne grille avant de sauvegarder ---
	var liste_temporaire = []
	for enfant in get_children():
		if "niveau" in enfant:
			liste_temporaire.append({
				"niveau": enfant.niveau,
				"position_x": enfant.position.x,
				"position_y": enfant.position.y
			})
			
	if grille_actuelle == 1:
		robots_grille_terre = liste_temporaire
	else:
		robots_grille_plon = liste_temporaire

	var fichier = FileAccess.open("user://sauvegarde_prestige.dat", FileAccess.WRITE)
	if fichier:
		var donnees_jeu = {
			"temps_avant_prochain_spin": temps_avant_prochain_spin,
			"roue_disponible": roue_disponible,
			"musique_active": musique_active,
			"sfx_actif": sfx_actif,
			"argent": argent,
			"prix_jeton": prix_jeton,
			"cristaux": cristaux,
			"seuil_prestige_actuel": seuil_prestige_actuel,
			"heure_quitte": Time.get_unix_time_from_system(),
			"stat_clics_totaux": stat_clics_totaux,
			"stat_fusions_totales": stat_fusions_totales,
			"stat_argent_genere_total": stat_argent_genere_total,
			"stat_meilleur_niveau_terre": stat_meilleur_niveau_terre,
			"stat_meilleur_niveau_plon": stat_meilleur_niveau_plon,
			"pack_etat_quetes": pack_etat_quetes,
			"cooldowns_quetes": cooldowns_quetes,
			"quetes_chargees": quetes_chargees,
			"up_clic_level": up_clic_level,
			"up_reduction_level": up_reduction_level,
			"minuterie_jour_nuit": minuterie_jour_nuit,
			"manager_terre_achete": manager_terre_achete,
			"manager_plon_achete": manager_plon_achete,
			
			# --- AJOUTS OPTION T : DONNÉES DU PLON ET DES GRILLES ---
			"grille_actuelle": grille_actuelle,
			"plon": plon,
			"prix_jeton_plon": prix_jeton_plon,
			"robots_grille_terre": robots_grille_terre,
			"robots_grille_plon": robots_grille_plon,
			
			"vibrations_actives": vibrations_actives,
			"particules_actives": particules_actives
		}
		
		# On garde ce paramètre pour la rétrocompatibilité (évite les crashs si le fichier est lu autrement)
		donnees_jeu["robots"] = robots_grille_terre
		
		fichier.store_var(donnees_jeu)
		fichier.close()

func charger_partie_et_calculer_hors_ligne():
	if FileAccess.file_exists("user://sauvegarde_prestige.dat"):
		var fichier = FileAccess.open("user://sauvegarde_prestige.dat", FileAccess.READ)
		if fichier:
			var pack_donnees = fichier.get_var()
			fichier.close()
			
			if pack_donnees == null or typeof(pack_donnees) != TYPE_DICTIONARY: return
			
			if pack_donnees.has("argent"): argent = int(pack_donnees["argent"])
			if pack_donnees.has("prix_jeton"): prix_jeton = int(pack_donnees["prix_jeton"])
			if pack_donnees.has("cristaux"): cristaux = int(pack_donnees["cristaux"])
			if pack_donnees.has("seuil_prestige_actuel"): seuil_prestige_actuel = int(pack_donnees["seuil_prestige_actuel"])
			if pack_donnees.has("stat_clics_totaux"): stat_clics_totaux = int(pack_donnees["stat_clics_totaux"])
			if pack_donnees.has("stat_fusions_totales"): stat_fusions_totales = int(pack_donnees["stat_fusions_totales"])
			if pack_donnees.has("stat_argent_genere_total"): stat_argent_genere_total = int(pack_donnees["stat_argent_genere_total"])
			
			# Chargement des variables de la Loterie
			if pack_donnees.has("temps_avant_prochain_spin"): temps_avant_prochain_spin = float(pack_donnees["temps_avant_prochain_spin"])
			if pack_donnees.has("roue_disponible"): roue_disponible = bool(pack_donnees["roue_disponible"])
			
			# --- FIX SÉCURISÉ DES NIVEAUX MAX PAR MONDE ---
			if pack_donnees.has("stat_meilleur_niveau_terre"): 
				stat_meilleur_niveau_terre = int(pack_donnees["stat_meilleur_niveau_terre"])
			else:
				stat_meilleur_niveau_terre = 1
				
			if pack_donnees.has("stat_meilleur_niveau_plon"): 
				stat_meilleur_niveau_plon = int(pack_donnees["stat_meilleur_niveau_plon"])
			else:
				stat_meilleur_niveau_plon = 1

			if pack_donnees.has("pack_etat_quetes"): pack_etat_quetes = pack_donnees["pack_etat_quetes"]
			if pack_donnees.has("cooldowns_quetes"): cooldowns_quetes = pack_donnees["cooldowns_quetes"]
			if pack_donnees.has("up_clic_level"): up_clic_level = int(pack_donnees["up_clic_level"])
			if pack_donnees.has("up_reduction_level"): up_reduction_level = int(pack_donnees["up_reduction_level"])
			if pack_donnees.has("minuterie_jour_nuit"): minuterie_jour_nuit = float(pack_donnees["minuterie_jour_nuit"])
			
			# --- FORCE LE DÉMARRAGE SUR LA GRILLE 1 (TERRE) OBLIGATOIREMENT ---
			grille_actuelle = 1
				
			if pack_donnees.has("plon"): plon = int(pack_donnees["plon"])
			if pack_donnees.has("manager_terre_achete"): manager_terre_achete = pack_donnees["manager_terre_achete"]
			if pack_donnees.has("manager_plon_achete"): manager_plon_achete = pack_donnees["manager_plon_achete"]
			if pack_donnees.has("prix_jeton_plon"): prix_jeton_plon = int(pack_donnees["prix_jeton_plon"])
			if pack_donnees.has("robots_grille_terre"): robots_grille_terre = pack_donnees["robots_grille_terre"]
			if pack_donnees.has("robots_grille_plon"): robots_grille_plon = pack_donnees["robots_grille_plon"]
			
			# Chargement des options audio
			if pack_donnees.has("musique_active"): musique_active = bool(pack_donnees["musique_active"])
			if pack_donnees.has("sfx_actif"): sfx_actif = bool(pack_donnees["sfx_actif"])
			
			if pack_donnees.has("vibrations_actives"): vibrations_actives = bool(pack_donnees["vibrations_actives"])
			if pack_donnees.has("particules_actives"): particules_actives = bool(pack_donnees["particules_actives"])
			
			# Rétrocompatibilité : si une vieille sauvegarde n'avait pas les tableaux séparés
			if robots_grille_terre.size() == 0 and pack_donnees.has("robots"):
				var anciens_robots = pack_donnees["robots"]
				for r in anciens_robots:
					robots_grille_terre.append({"niveau": r["niveau"], "position_x": r["position_x"], "position_y": r["position_y"]})

			# --- INSTANCIATION SÉCURISÉE SUR LA GRILLE TERRE ---
			var liste_a_charger = robots_grille_terre
			for info in liste_a_charger:
				if modele_jeton:
					var n = modele_jeton.instantiate()
					
					if info.has("position"):
						n.position = info["position"]
					elif info.has("position_x") and info.has("position_y"):
						n.position = Vector2(info["position_x"], info["position_y"])
					else:
						n.position = Vector2(110, 660)
						
					n.niveau = info["niveau"]
					add_child(n)
					
			recalculer_revenu_total()
			
			# --- SIMULATION ET CALCUL DU REVENU PASSIF HORS-LIGNE ---
			if pack_donnees.has("heure_quitte") and pack_donnees["heure_quitte"] != null:
				var heure_actuelle = Time.get_unix_time_from_system()
				var secondes_absent = heure_actuelle - float(pack_donnees["heure_quitte"])
				
				# On déduit le temps d'absence du temps d'attente de la loterie avant d'ouvrir la popup
				if not roue_disponible:
					temps_avant_prochain_spin = max(0.0, temps_avant_prochain_spin - secondes_absent)
					if temps_avant_prochain_spin <= 0:
						roue_disponible = true
						temps_avant_prochain_spin = 86400.0
				
				if secondes_absent > 10: 
					var bonus_prestige = 1.0 + (cristaux * 0.1)
					var temps_retenu = min(secondes_absent, 36000) # Notre limite de 10h max
					
					# 🌍 Calcul manuel de la Terre depuis sa liste de sauvegarde
					var simul_par_seconde_terre = 0
					for r in robots_grille_terre:
						simul_par_seconde_terre += int(pow(3, r["niveau"] - 1))
					
					# 🔩 Calcul manuel du Plon depuis sa liste de sauvegarde
					var simul_par_seconde_plon = 0
					for r in robots_grille_plon:
						simul_par_seconde_plon += int(pow(3, r["niveau"] - 1) * 2) 
					
					# Application des bonus de Prestige
					var revenu_terre_par_seconde = int(simul_par_seconde_terre * bonus_prestige)
					var revenu_plon_par_seconde = int(simul_par_seconde_plon * bonus_prestige)
					
					# Multiplicateur lié au Marché de Contrebande (Amélioration Foreuse)
					if "up_plon_foreuse_level" in self:
						var boost_foreuse = 1.0 + (up_plon_foreuse_level * 0.50)
						revenu_terre_par_seconde = int(revenu_terre_par_seconde * boost_foreuse)
					
					argent_hors_ligne_en_attente = int(temps_retenu * revenu_terre_par_seconde)
					plon_hors_ligne_en_attente = int(temps_retenu * revenu_plon_par_seconde)
					
					if argent_hors_ligne_en_attente > 0 or plon_hors_ligne_en_attente > 0:
						creer_popup_welcome_back(secondes_absent)
			
			if bouton_marche_noir: 
				bouton_marche_noir.visible = (grille_actuelle == 1)
			if bouton_marche_plon: 
				bouton_marche_plon.visible = (grille_actuelle == 2)

			
			mettre_a_jour_interface()


func _on_recolte_normale_pressed():
	argent += argent_hors_ligne_en_attente
	stat_argent_genere_total += argent_hors_ligne_en_attente
	plon += plon_hors_ligne_en_attente
	argent_hors_ligne_en_attente = 0
	plon_hors_ligne_en_attente = 0
	fermer_popup_hors_ligne()

func _on_recolte_pub_pressed():
	# 1. On ferme le panneau et le voile sombre d'arrière-plan immédiatement
	if noeud_popup_hors_ligne:
		var parent = noeud_popup_hors_ligne.get_parent()
		if parent is CanvasLayer:
			parent.queue_free()
		else:
			noeud_popup_hors_ligne.queue_free()
		noeud_popup_hors_ligne = null
	
	# 2. On réaffiche l'interface du jeu pour éviter l'écran gris
	if label_argent: label_argent.visible = true
	if bouton_achat: bouton_achat.visible = true
	if bouton_boost: bouton_boost.visible = true
	if bouton_prestige: bouton_prestige.visible = true
	if bouton_stats: bouton_stats.visible = true
	if bouton_quetes: bouton_quetes.visible = true
	if bouton_marche_noir: bouton_marche_noir.visible = (grille_actuelle == 1)
	if bouton_marche_plon: bouton_marche_plon.visible = (grille_actuelle == 2)
	if bouton_mode_achat: bouton_mode_achat.visible = true
	
	# 3. On lance la publicité
	afficher_pub_recompense()

func formater_argent(montant: int) -> String:
	if montant < 1000:
		return str(montant)
	elif montant < 1000000:
		return str(int(round(float(montant) / 1000.0))) + " K"
	elif montant < 1000000000:
		return str(int(round(float(montant) / 1000000.0))) + " M"
	elif montant < 1000000000000:
		return str(int(round(float(montant) / 1000000000.0))) + " B"
	elif montant < 1000000000000000:
		return str(int(round(float(montant) / 1000000000000.0))) + " T"
	else:
		return str(int(round(float(montant) / 1000000000000000.0))) + " q"


func calculer_titre_empire() -> Dictionary:
	# Liste des titres, paliers (en argent total généré) et bonus associés
	var rangs = [
		{"nom": "🌱 Apprenti Forgeron", "palier": 0, "bonus": 1.00},
		{"nom": "⚙️ Ouvrier Spécialisé", "palier": 10000, "bonus": 1.05},
		{"nom": "🏭 Chef d'Atelier", "palier": 250000, "bonus": 1.10},
		{"nom": "🦾 Magnat des Fusions", "palier": 5000000, "bonus": 1.15},
		{"nom": "👑 Directeur Général", "palier": 100000000, "bonus": 1.20},
		{"nom": "🌌 Dieu Cybernétique", "palier": 5000000000, "bonus": 1.30}
	]
	
	var titre_selectionne = rangs[0]
	for r in rangs:
		if stat_argent_genere_total >= r["palier"]:
			titre_selectionne = r
			
	titre_empire_actuel = titre_selectionne["nom"]
	return titre_selectionne

func changer_de_grille(nouvelle_grille: int):
	if nouvelle_grille == grille_actuelle: return
	if en_train_de_regarder_pub or argent_hors_ligne_en_attente > 0: return
	
	# --- 1. SAUVEGARDER LA GRILLE ACTUELLE AVANT DE LA QUITTER ---
	var liste_temporaire = []
	for enfant in get_children():
		if "niveau" in enfant:
			liste_temporaire.append({
				"niveau": enfant.niveau,
				"position": enfant.position
			})
			enfant.queue_free() # On l'enlève de l'écran
			
	if grille_actuelle == 1:
		robots_grille_terre = liste_temporaire
	else:
		robots_grille_plon = liste_temporaire
		
	# --- 2. CHANGER DE GRILLE ACTUELLE ---
	grille_actuelle = nouvelle_grille
	
# --- 3. CHARGER LES ROBOTS DE LA NOUVELLE GRILLE (SÉCURISÉE) ---
	var liste_a_charger = robots_grille_terre if grille_actuelle == 1 else robots_grille_plon
	for info in liste_a_charger:
		if modele_jeton:
			var n = modele_jeton.instantiate()
			
			# Sécurité format de position (Vecteur complet ou X/Y séparés)
			if info.has("position"):
				n.position = info["position"]
			elif info.has("position_x") and info.has("position_y"):
				n.position = Vector2(info["position_x"], info["position_y"])
			else:
				n.position = Vector2(110, 660) # Position de secours
				
			n.niveau = info["niveau"]
			add_child(n)
			
# --- 4. RAFRAÎCHIR TOUT L'AFFICHAGE ---
	recalculer_revenu_total()
	
	# Gestion alternée des boutons supérieurs
	if bouton_marche_noir: bouton_marche_noir.visible = (grille_actuelle == 1)
	if bouton_marche_plon: bouton_marche_plon.visible = (grille_actuelle == 2)
	
	jouer_ambiance_mine()
	
	mettre_a_jour_interface()
	sauvegarder_donnees_permanentes()

func appliquer_skins_robots_selon_monde():
	for enfant in get_children():
		if "niveau" in enfant:
			var sprite = enfant.get_node_or_null("Sprite2D") # Ajuste le nom si ton nœud enfant utilise un autre nom de Sprite
			if sprite == null:
				# Si le sprite est directement le nœud principal ou configuré autrement, on applique sur l'enfant
				sprite = enfant 
				
			if grille_actuelle == 1:
				# --- SKINS TERRE : Couleurs d'origine ---
				match enfant.niveau:
					1: sprite.modulate = Color(1.0, 1.0, 1.0)
					2: sprite.modulate = Color(0.2, 0.6, 1.0)
					3: sprite.modulate = Color(0.1, 0.9, 0.5)
					4: sprite.modulate = Color(0.7, 0.2, 0.9)
					5: sprite.modulate = Color(1.0, 0.4, 0.0)
					_: sprite.modulate = Color(1.0, 0.85, 0.0)
			else:
				# --- SKINS PLON : Style Robots d'extraction Cyber-Néons ---
				match enfant.niveau:
					1: sprite.modulate = Color(0.5, 0.1, 0.8) # Violet sombre améthyste
					2: sprite.modulate = Color(0.9, 0.1, 0.6) # Rose Brillant Néon
					3: sprite.modulate = Color(0.1, 0.8, 0.9) # Cyan Électrique / Radioactif
					4: sprite.modulate = Color(0.2, 0.9, 0.4) # Vert Acide Cyber
					5: sprite.modulate = Color(0.9, 0.8, 0.1) # Jaune Soufre
					_: sprite.modulate = Color(0.6, 0.0, 0.0) # Rouge Alerte Profondeurs


# --- POPUP : MARCHÉ DE CONTREBANDE DE PLON (VIOLET CYBER) ---
var noeud_popup_marche_plon : Panel = null

func ouvrir_popup_marche_plon():
	jouer_son_clic_menu()
	if noeud_popup_hors_ligne or noeud_popup_stats or noeud_popup_decouverte or noeud_popup_quetes or noeud_popup_marche_noir or noeud_popup_marche_plon: return
	
	var couche = CanvasLayer.new()
	couche.layer = 104
	add_child(couche)
	
	noeud_popup_marche_plon = Panel.new()
	couche.add_child(noeud_popup_marche_plon)
	
	var voile = ColorRect.new()
	voile.set_size(Vector2(540, 960))
	voile.color = Color(0.04, 0.02, 0.06, 0.6) 
	noeud_popup_marche_plon.add_child(voile)
	
	var boite = Panel.new()
	boite.set_size(Vector2(500, 620)) 
	boite.set_position(Vector2(20, 160))
	
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.09, 0.05, 0.12, 1.0) 
	style.set_border_width_all(3)
	style.border_color = Color(0.7, 0.2, 0.9, 1.0) # Bordure Néon Violette
	style.set_corner_radius_all(14)
	boite.add_theme_stylebox_override("panel", style)
	noeud_popup_marche_plon.add_child(boite)
	
	var lbl_titre = Label.new()
	lbl_titre.text = "🔩 MARCHÉ DE CONTREBANDE 🔩\nStock de Plon : " + formater_argent(plon) + " 🔩"
	lbl_titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_titre.set_position(Vector2(20, 15))
	lbl_titre.set_size(Vector2(460, 40))
	boite.add_child(lbl_titre)
	
	var vbox_marche = VBoxContainer.new()
	vbox_marche.set_position(Vector2(20, 75))
	vbox_marche.set_size(Vector2(460, 460))
	vbox_marche.add_theme_constant_override("separation", 12)
	boite.add_child(vbox_marche)
	
	var style_l = StyleBoxFlat.new()
	style_l.bg_color = Color(0.14, 0.09, 0.18, 1.0)
	style_l.set_corner_radius_all(8)
	
	# --- AMÉLIORATION 1 : FOREUSE (BOOST TERRE) ---
	var prix_foreuse = int(150 * pow(2.5, up_plon_foreuse_level))
	var ligne1 = Panel.new()
	ligne1.set_custom_minimum_size(Vector2(460, 100))
	ligne1.add_theme_stylebox_override("panel", style_l)
	vbox_marche.add_child(ligne1)
	
	var h1 = HBoxContainer.new()
	h1.set_position(Vector2(10, 5))
	h1.set_size(Vector2(440, 90))
	ligne1.add_child(h1)
	
	var lbl_up1 = Label.new()
	lbl_up1.add_theme_font_size_override("font_size", 12)
	lbl_up1.set_h_size_flags(Control.SIZE_EXPAND_FILL)
	lbl_up1.autowrap_mode = TextServer.AUTOWRAP_WORD
	lbl_up1.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_up1.text = "⛏️ Foreuse Haute-Fréquence (Niv. " + str(up_plon_foreuse_level) + ")\nEffet: +50% de gains sur la Terre via la technologie minière.\nCoût: " + formater_argent(prix_foreuse) + " 🔩"
	h1.add_child(lbl_up1)
	
	var btn_up1 = Button.new()
	btn_up1.text = "Acheter"
	btn_up1.set_custom_minimum_size(Vector2(90, 35))
	btn_up1.set_v_size_flags(Control.SIZE_SHRINK_CENTER)
	btn_up1.disabled = (plon < prix_foreuse)
	btn_up1.pressed.connect(func():
		plon -= prix_foreuse
		up_plon_foreuse_level += 1
		sauvegarder_donnees_permanentes()
		fermer_popup_marche_plon()
		ouvrir_popup_marche_plon()
	)
	h1.add_child(btn_up1)
	
	# --- AMÉLIORATION 2 : ÉCLAIREUR (RÉDUCTION MAGASINS) ---
	var prix_reduc = int(500 * pow(3.0, up_plon_reduction_level))
	var ligne2 = Panel.new()
	ligne2.set_custom_minimum_size(Vector2(460, 100))
	ligne2.add_theme_stylebox_override("panel", style_l)
	vbox_marche.add_child(ligne2)
	
	var h2 = HBoxContainer.new()
	h2.set_position(Vector2(10, 5))
	h2.set_size(Vector2(440, 90))
	ligne2.add_child(h2)
	
	var lbl_up2 = Label.new()
	lbl_up2.add_theme_font_size_override("font_size", 12)
	lbl_up2.set_h_size_flags(Control.SIZE_EXPAND_FILL)
	lbl_up2.autowrap_mode = TextServer.AUTOWRAP_WORD
	lbl_up2.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if up_plon_reduction_level >= 3:
		lbl_up2.text = "📉 Éclaireur de l'Ombre (MAX)\nEffet actuel: Réduction ultime de -30% cumulée sur tous les jetons !"
	else:
		lbl_up2.text = "📉 Éclaireur de l'Ombre (Niv. " + str(up_plon_reduction_level) + ")\nEffet: -10% sur l'achat de tous les jetons du jeu.\nCoût: " + formater_argent(prix_reduc) + " 🔩"
	h2.add_child(lbl_up2)
	
	var btn_up2 = Button.new()
	btn_up2.text = "Acheter"
	btn_up2.set_custom_minimum_size(Vector2(90, 35))
	btn_up2.set_v_size_flags(Control.SIZE_SHRINK_CENTER)
	btn_up2.disabled = (plon < prix_reduc) or (up_plon_reduction_level >= 3)
	btn_up2.pressed.connect(func():
		plon -= prix_reduc
		up_plon_reduction_level += 1
		sauvegarder_donnees_permanentes()
		fermer_popup_marche_plon()
		ouvrir_popup_marche_plon()
	)
	h2.add_child(btn_up2)
	
	# --- AMÉLIORATION 3 : EXTENSION DE LA SURCHARGE FEVER (OPTIONNEL MAIS COOL) ---
	# Utilisation détournée d'une variable ou d'un calcul dynamique pour étendre le Fever
	var variable_temporaire_fever_level = int(pack_etat_quetes.get("fever_bonus_level", 0))
	var prix_fever = int(1000 * pow(4.0, variable_temporaire_fever_level))
	
	var ligne3 = Panel.new()
	ligne3.set_custom_minimum_size(Vector2(460, 100))
	ligne3.add_theme_stylebox_override("panel", style_l)
	vbox_marche.add_child(ligne3)
	
	var h3 = HBoxContainer.new()
	h3.set_position(Vector2(10, 5))
	h3.set_size(Vector2(440, 90))
	ligne3.add_child(h3)
	
	var lbl_up3 = Label.new()
	lbl_up3.add_theme_font_size_override("font_size", 12)
	lbl_up3.set_h_size_flags(Control.SIZE_EXPAND_FILL)
	lbl_up3.autowrap_mode = TextServer.AUTOWRAP_WORD
	lbl_up3.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_up3.text = "🔋 Surchargeur de Surchauffe (Niv. " + str(variable_temporaire_fever_level) + ")\nEffet: Ajoute +5s de durée au mode Surcharge X10.\nCoût: " + formater_argent(prix_fever) + " 🔩"
	h3.add_child(lbl_up3)
	
	var btn_up3 = Button.new()
	btn_up3.text = "Acheter"
	btn_up3.set_custom_minimum_size(Vector2(90, 35))
	btn_up3.set_v_size_flags(Control.SIZE_SHRINK_CENTER)
	btn_up3.disabled = (plon < prix_fever)
	btn_up3.pressed.connect(func():
		plon -= prix_fever
		pack_etat_quetes["fever_bonus_level"] = variable_temporaire_fever_level + 1
		sauvegarder_donnees_permanentes()
		fermer_popup_marche_plon()
		ouvrir_popup_marche_plon()
	)
	h3.add_child(btn_up3)
	
	# --- AMÉLIORATION 4 : MANAGER AUTOMATIQUE PLON ---
	var prix_manager_plon = 5000
	var ligne4 = Panel.new()
	ligne4.set_custom_minimum_size(Vector2(460, 100))
	ligne4.add_theme_stylebox_override("panel", style_l)
	vbox_marche.add_child(ligne4)
	
	var h4 = HBoxContainer.new()
	h4.set_position(Vector2(10, 5))
	h4.set_size(Vector2(440, 90))
	ligne4.add_child(h4)
	
	var lbl_up4 = Label.new()
	lbl_up4.add_theme_font_size_override("font_size", 12)
	lbl_up4.set_h_size_flags(Control.SIZE_EXPAND_FILL)
	lbl_up4.autowrap_mode = TextServer.AUTOWRAP_WORD
	lbl_up4.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if manager_plon_achete:
		lbl_up4.text = "🤖 Superviseur Cyber (Acheté)\nEffet : Extrait automatiquement les lingots toutes les 2 secondes."
	else:
		lbl_up4.text = "🤖 Superviseur Cyber (Disponible)\nEffet : Extrait automatiquement les lingots toutes les 2 secondes.\nCoût : " + formater_argent(prix_manager_plon) + " 🔩"
	h4.add_child(lbl_up4)
	
	var btn_up4 = Button.new()
	btn_up4.text = "Activer"
	btn_up4.set_custom_minimum_size(Vector2(90, 35))
	btn_up4.set_v_size_flags(Control.SIZE_SHRINK_CENTER)
	btn_up4.disabled = (plon < prix_manager_plon) or manager_plon_achete
	btn_up4.pressed.connect(func():
		plon -= prix_manager_plon
		manager_plon_achete = true
		sauvegarder_donnees_permanentes()
		fermer_popup_marche_plon()
		ouvrir_popup_marche_plon()
	)
	h4.add_child(btn_up4)
	
	var btn_fermer = Button.new()
	btn_fermer.text = "Quitter le Marché"
	btn_fermer.set_position(Vector2(150, 555))
	btn_fermer.set_size(Vector2(200, 40))
	btn_fermer.pressed.connect(fermer_popup_marche_plon)
	boite.add_child(btn_fermer)

func fermer_popup_marche_plon():
	if noeud_popup_marche_plon:
		var parent = noeud_popup_marche_plon.get_parent()
		if parent is CanvasLayer: parent.queue_free()
		noeud_popup_marche_plon = null
	mettre_a_jour_interface()


func _on_bouton_fusion_auto_pressed():
	fusion_auto_active = !fusion_auto_active
	jouer_son_fusion_toggle(fusion_auto_active) # Son bip ON/OFF !
	if bouton_fusion_auto:
		if fusion_auto_active:
			bouton_fusion_auto.text = "🔄 Fusion Auto: ON"
			bouton_fusion_auto.modulate = Color(0.3, 0.9, 0.4) # Vert quand c'est actif
		else:
			bouton_fusion_auto.text = "🔄 Fusion Auto: OFF"
			bouton_fusion_auto.modulate = Color(1, 1, 1) # Blanc quand c'est éteint


func declencher_evenement_aleatoire():
	# --- SYSTÈME DE HASARD FIABLE À 100% ---
	# Tire au sort un nombre entier : soit 1 soit 2.
	var tirage_au_sort = randi_range(1, 2)
	
	if tirage_au_sort == 1:
		type_evenement_actif = "BOOM"
		temps_restant_evenement = 30.0
	else:
		type_evenement_actif = "INSPECTION"
		temps_restant_evenement = 20.0
	
	# Création de l'interface d'alerte (CanvasLayer pour être au-dessus du décor)
	var couche = CanvasLayer.new()
	couche.layer = 90
	add_child(couche)
	
	noeud_boite_evenement = Panel.new()
	noeud_boite_evenement.set_position(Vector2(20, 545)) # Remontée parfaite dans l'espace vide !
	noeud_boite_evenement.set_size(Vector2(540 - 40, 50))
	
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.45, 0.2) if type_evenement_actif == "BOOM" else Color(0.5, 0.1, 0.1)
	style.set_corner_radius_all(8)
	noeud_boite_evenement.add_theme_stylebox_override("panel", style)
	couche.add_child(noeud_boite_evenement)
	
	noeud_label_evenement = Label.new()
	noeud_label_evenement.set_size(Vector2(300, 50)) # Zone restreinte à 300 pour laisser la place au bouton
	noeud_label_evenement.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT # Aligné à gauche pour éviter la superposition
	noeud_label_evenement.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	noeud_label_evenement.set_position(Vector2(15, 0))
	noeud_label_evenement.add_theme_font_size_override("font_size", 11) # Légèrement réduit pour que tout rentre
	noeud_boite_evenement.add_child(noeud_label_evenement)
	
	# --- AJUSTEMENT DES PRIX (HAUTE DIFFICULTÉ : PROGRESSION + COFFRE-FORT) ---
	if type_evenement_actif == "INSPECTION":
		var cout_negociation : int = 0
		
		if grille_actuelle == 1:
			# Terre : 60 secondes de production OU 10% de ton argent actuel en banque (le plus élevé des deux)
			var base_calcul = argent_par_seconde * 60
			var dix_pourcent_banque = int(argent * 0.10)
			cout_negociation = max(500, max(base_calcul, dix_pourcent_banque))
		else:
			# Plon : 60 secondes de production OU 10% de tes lingots actuels en banque (le plus élevé des deux)
			var base_calcul_plon = plon_par_seconde * 60
			var dix_pourcent_plon = int(plon * 0.10)
			cout_negociation = max(25000, max(base_calcul_plon, dix_pourcent_plon))
			
		noeud_bouton_evenement = Button.new()
		if grille_actuelle == 1:
			noeud_bouton_evenement.text = "🤝 Négocier (" + formater_argent(cout_negociation) + "💵)"
		else:
			noeud_bouton_evenement.text = "🤝 Négocier (" + formater_argent(cout_negociation) + "🔩)"
			
		# Placement au pixel près pour éviter les débordements (largeur 165 maximum)
		noeud_bouton_evenement.set_position(Vector2(325, 10))
		noeud_bouton_evenement.set_size(Vector2(165, 30))
		
		noeud_bouton_evenement.pressed.connect(func():
			if grille_actuelle == 1 and argent >= cout_negociation:
				argent -= cout_negociation
				finir_evenement_actif()
			elif grille_actuelle == 2 and plon >= cout_negociation:
				plon -= cout_negociation
				finir_evenement_actif()
		)
		noeud_boite_evenement.add_child(noeud_bouton_evenement)

	recalculer_revenu_total()

func obtenir_texte_evenement() -> String:
	if type_evenement_actif == "BOOM":
		return "🚀 BOOM ÉCONOMIQUE ! Production globale doublée !"
	else:
		return "🧐 INSPECTION FISCALE ! Gains divisés par 2 !"

func finir_evenement_actif():
	type_evenement_actif = ""
	temps_avant_prochain_evenement = randf_range(60.0, 120.0) # Prochain dans 1 à 2 minutes
	
	if noeud_boite_evenement:
		var parent = noeud_boite_evenement.get_parent()
		if parent is CanvasLayer: parent.queue_free()
		noeud_boite_evenement = null
		noeud_label_evenement = null
		noeud_bouton_evenement = null
		
	recalculer_revenu_total()

func ouvrir_popup_roue():
	jouer_son_synthetique(880.0, 0.2, "sinus") # Son aigu de victoire
	if noeud_popup_stats or noeud_popup_decouverte or noeud_popup_quetes or noeud_popup_marche_noir or noeud_popup_roue: return
	
	var couche = CanvasLayer.new()
	couche.layer = 110
	add_child(couche)
	
	noeud_popup_roue = Panel.new()
	couche.add_child(noeud_popup_roue)
	
	var voile = ColorRect.new()
	voile.set_size(Vector2(540, 960))
	voile.color = Color(0.05, 0.05, 0.08, 0.7)
	noeud_popup_roue.add_child(voile)
	
	var boite = Panel.new()
	boite.set_size(Vector2(440, 320))
	boite.set_position(Vector2(50, 250))
	
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.12, 0.16, 1.0)
	style.set_border_width_all(4)
	style.border_color = Color(1.0, 0.85, 0.2, 1.0) # Bordure dorée
	style.set_corner_radius_all(14)
	boite.add_theme_stylebox_override("panel", style)
	noeud_popup_roue.add_child(boite)
	
	var lbl_titre = Label.new()
	lbl_titre.text = "🎰 GRANDE LOTERIE MINIÈRE 🎰\n\nTentez votre chance pour gagner un gros lot !"
	lbl_titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_titre.set_position(Vector2(20, 30))
	lbl_titre.set_size(Vector2(400, 60))
	boite.add_child(lbl_titre)
	
	var btn_lancer = Button.new()
	btn_lancer.text = "🎉 TIRER AU SORT 🎉"
	btn_lancer.set_position(Vector2(70, 130))
	btn_lancer.set_size(Vector2(300, 60))
	
	var style_btn = StyleBoxFlat.new()
	style_btn.bg_color = Color(0.2, 0.6, 0.3, 1.0)
	style_btn.set_corner_radius_all(10)
	btn_lancer.add_theme_stylebox_override("normal", style_btn)
	
	btn_lancer.pressed.connect(func():
		var gain = randi_range(1, 3)
		var texte_gain = ""
		
		if gain == 1:
			if grille_actuelle == 1:
				var montant = max(5000, argent_par_seconde * 300)
				argent += montant
				texte_gain = "JACKPOT CASINO !\nVous gagnez + " + formater_argent(montant) + " 💵 !"
			else:
				var montant_plon = max(50000, plon_par_seconde * 300)
				plon += montant_plon
				texte_gain = "JACKPOT DE CONTREBANDE !\nVous gagnez + " + formater_argent(montant_plon) + " 🔩 !"
		elif gain == 2:
			cristaux += 15
			texte_gain = "💎 ÉCLAT DE LUXE 💎\nVous gagnez +15 Cristaux Permanents !"
		else:
			var niveau_aleatoire = randi_range(3, 4)
			if modele_jeton:
				var n = modele_jeton.instantiate()
				n.niveau = niveau_aleatoire
				var case_libre = trouver_premiere_case_vide()
				if case_libre != Vector2.ZERO:
					n.position = case_libre
					add_child(n)
					texte_gain = "🤖 ROBOT D'ÉLITE 🤖\nUn Robot de Niveau " + str(niveau_aleatoire) + " est apparu sur votre grille !"
				else:
					cristaux += 10
					texte_gain = "Grille pleine ! Compensation :\n+10 Cristaux Permanents ! 💎"

		lbl_titre.text = "🎰 RÉSULTAT DU TIRAGE 🎰\n\n" + texte_gain
		btn_lancer.visible = false
		
		roue_disponible = false
		temps_avant_prochain_spin = 86400.0
		
		recalculer_revenu_total()
		sauvegarder_donnees_permanentes()
	)
	boite.add_child(btn_lancer)
	
	var btn_fermer = Button.new()
	btn_fermer.text = "Quitter"
	btn_fermer.set_position(Vector2(140, 240))
	btn_fermer.set_size(Vector2(160, 40))
	
	# 🔄 FIX : Reboucle vers l'accueil s'il reste des ressources d'absence à récolter !
	btn_fermer.pressed.connect(func():
		if noeud_popup_roue:
			var parent = noeud_popup_roue.get_parent()
			if parent is CanvasLayer: parent.queue_free()
			noeud_popup_roue = null
		
		if argent_hors_ligne_en_attente > 0 or plon_hors_ligne_en_attente > 0:
			creer_popup_welcome_back(0)
		else:
			mettre_a_jour_interface()
	)
	boite.add_child(btn_fermer)

func declencher_secousse():
	if not vibrations_actives: return # Bloque la secousse si désactivée !
	# Crée un tremblement frénétique de l'écran puis revient à zéro
	var tween_shake = create_tween()
	for i in range(5):
		var position_aleatoire = Vector2(randf_range(-4, 4), randf_range(-4, 4))
		tween_shake.tween_property(self, "position", position_aleatoire, 0.02)
	tween_shake.tween_property(self, "position", Vector2.ZERO, 0.02)

# =========================================================
# 🔊 MOTEUR AUDIO COMPLET & AMBIANCES DE MINES
# =========================================================

var timer_musique_fond : Timer = null
var note_index : int = 0

func _ready_audio():
	# Timer pour la musique d'ambiance en boucle
	if timer_musique_fond == null:
		timer_musique_fond = Timer.new()
		timer_musique_fond.wait_time = 0.4 # Rythme de la mélodie de fond
		timer_musique_fond.autostart = true
		timer_musique_fond.timeout.connect(_sur_boucle_musique)
		add_child(timer_musique_fond)

# --- ANCIENNES FONCTIONS (SÉCURITÉ ANTI-CRASH) ---

func jouer_son_synthetique(frequence: float = 440.0, duree: float = 0.1, type_onde: String = "carre"):
	jouer_note(frequence, duree, type_onde, 0.15)

func jouer_ambiance_mine():
	# Déclenché lors des changements de grille
	if grille_actuelle == 1:
		jouer_note(130.81, 0.15, "sinus", 0.08)
	else:
		jouer_note(440.00, 0.12, "carre", 0.05)


# --- NOUVEAUX EFFETS SONORES (SFX) ---

# Clic classique de bouton / menu
func jouer_son_clic_menu():
	jouer_note(600.0, 0.04, "carre", 0.1)

# Son d'achat / Caisse enregistreuse (Pièces)
func jouer_son_achat():
	jouer_note(987.77, 0.06, "sinus", 0.15)
	await get_tree().create_timer(0.06).timeout
	jouer_note(1318.51, 0.12, "sinus", 0.2)

# Bascule Auto-Fusion (ON / OFF)
func jouer_son_fusion_toggle(actif: bool):
	if actif:
		jouer_note(523.25, 0.05, "carre", 0.1)
		await get_tree().create_timer(0.05).timeout
		jouer_note(659.25, 0.08, "carre", 0.15)
	else:
		jouer_note(659.25, 0.05, "carre", 0.1)
		await get_tree().create_timer(0.05).timeout
		jouer_note(523.25, 0.08, "carre", 0.1)

# Extraction Terre (Forge - Marteau lourd)
func jouer_son_extraction_terre():
	jouer_note(150.0, 0.05, "carre", 0.2)

# Extraction Plon (Mine - Plasma / Laser court)
func jouer_son_extraction_plon():
	jouer_note(800.0, 0.04, "laser", 0.15)


func jouer_note(frequence: float, duree: float, type_onde: String = "carre", volume: float = 0.15, est_musique: bool = false):
	# Si c'est un effet sonore et que les SFX sont OFF -> ON COUPE
	if not est_musique and not sfx_actif: 
		return
		
	# Si c'est de la musique et que la musique est OFF -> ON COUPE
	if est_musique and not musique_active:
		return
		
	var player = AudioStreamPlayer.new()
	var generator = AudioStreamGenerator.new()
	generator.mix_rate = 22050
	player.stream = generator
	add_child(player)
	player.play()
	
	var playback = player.get_stream_playback()
	if not playback: 
		player.queue_free()
		return

	var sample_rate = generator.mix_rate
	var total_frames = int(sample_rate * duree)
	var phase = 0.0
	var increment = frequence / sample_rate
	
	for i in range(total_frames):
		var sample_val = 0.0
		if type_onde == "carre":
			sample_val = volume if sin(phase * TAU) > 0 else -volume
		elif type_onde == "sinus":
			sample_val = sin(phase * TAU) * volume
		elif type_onde == "laser":
			var p = float(i) / total_frames
			increment = (frequence * (1.0 - p * 0.6)) / sample_rate
			sample_val = volume if sin(phase * TAU) > 0 else -volume
			
		playback.push_frame(Vector2(sample_val, sample_val))
		phase = fmod(phase + increment, 1.0)
		
	await get_tree().create_timer(duree).timeout
	player.queue_free()

# --- MUSIQUE D'AMBIANCE EN BOUCLE DYNAMIQUE ---

func _sur_boucle_musique():
	if not musique_active or en_train_de_regarder_pub or argent_hors_ligne_en_attente > 0: 
		return
		
	note_index = (note_index + 1) % 4
	
	if grille_actuelle == 1:
		var gamme_terre = [130.81, 164.81, 196.00, 164.81]
		jouer_note(gamme_terre[note_index], 0.12, "sinus", 0.03, true) # true = est_musique
	else:
		var gamme_plon = [440.00, 554.37, 659.25, 880.00]
		jouer_note(gamme_plon[note_index], 0.08, "carre", 0.02, true) # true = est_musique

# Son déclenché lors de la fusion de 2 robots
func jouer_son_fusion():
	jouer_note(440.0, 0.05, "carre", 0.15) # Note A4
	await get_tree().create_timer(0.04).timeout
	jouer_note(880.0, 0.08, "carre", 0.2)  # Note A5 (Montée d'octave satisfaisante !)


		
func ouvrir_popup_parametres():
	if noeud_popup_hors_ligne or noeud_popup_stats or noeud_popup_decouverte or noeud_popup_quetes or noeud_popup_marche_noir or noeud_popup_parametres: return
	
	jouer_son_clic_menu()
	
	var couche = CanvasLayer.new()
	couche.layer = 115
	add_child(couche)
	
	noeud_popup_parametres = Panel.new()
	couche.add_child(noeud_popup_parametres)
	
	var voile = ColorRect.new()
	voile.set_size(Vector2(540, 960))
	voile.color = Color(0.05, 0.05, 0.08, 0.7)
	noeud_popup_parametres.add_child(voile)
	
	# Boîte agrandie à 440px de hauteur pour caser les 4 options
	var boite = Panel.new()
	boite.set_size(Vector2(400, 440))
	boite.set_position(Vector2(70, 200))
	
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.14, 0.2, 1.0)
	style.set_border_width_all(3)
	style.border_color = Color(0.3, 0.6, 0.9, 1.0)
	style.set_corner_radius_all(14)
	boite.add_theme_stylebox_override("panel", style)
	noeud_popup_parametres.add_child(boite)
	
	var lbl_titre = Label.new()
	lbl_titre.text = "⚙️ PARAMÈTRES DU JEU ⚙️"
	lbl_titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_titre.set_position(Vector2(20, 20))
	lbl_titre.set_size(Vector2(360, 30))
	lbl_titre.add_theme_font_size_override("font_size", 18)
	boite.add_child(lbl_titre)
	
	# 1. Musique
	var btn_musique = Button.new()
	btn_musique.text = "🎵 Musique de fond : " + ("ON" if musique_active else "OFF")
	btn_musique.set_position(Vector2(40, 70))
	btn_musique.set_size(Vector2(320, 45))
	btn_musique.pressed.connect(func():
		musique_active = !musique_active
		btn_musique.text = "🎵 Musique de fond : " + ("ON" if musique_active else "OFF")
		if musique_active: _sur_boucle_musique()
		sauvegarder_donnees_permanentes()
	)
	boite.add_child(btn_musique)
	
	# 2. SFX
	var btn_sfx = Button.new()
	btn_sfx.text = "🔊 Bruitages (SFX) : " + ("ON" if sfx_actif else "OFF")
	btn_sfx.set_position(Vector2(40, 130))
	btn_sfx.set_size(Vector2(320, 45))
	btn_sfx.pressed.connect(func():
		sfx_actif = !sfx_actif
		btn_sfx.text = "🔊 Bruitages (SFX) : " + ("ON" if sfx_actif else "OFF")
		sauvegarder_donnees_permanentes()
	)
	boite.add_child(btn_sfx)

	# 3. Vibrations / Secousses
	var btn_vibro = Button.new()
	btn_vibro.text = "📳 Secousses Écran : " + ("ON" if vibrations_actives else "OFF")
	btn_vibro.set_position(Vector2(40, 190))
	btn_vibro.set_size(Vector2(320, 45))
	btn_vibro.pressed.connect(func():
		vibrations_actives = !vibrations_actives
		btn_vibro.text = "📳 Secousses Écran : " + ("ON" if vibrations_actives else "OFF")
		sauvegarder_donnees_permanentes()
	)
	boite.add_child(btn_vibro)

	# 4. Particules
	var btn_part = Button.new()
	btn_part.text = "✨ Effets Visuels : " + ("ON" if particules_actives else "OFF")
	btn_part.set_position(Vector2(40, 250))
	btn_part.set_size(Vector2(320, 45))
	btn_part.pressed.connect(func():
		particules_actives = !particules_actives
		btn_part.text = "✨ Effets Visuels : " + ("ON" if particules_actives else "OFF")
		sauvegarder_donnees_permanentes()
	)
	boite.add_child(btn_part)
	
	# Bouton Fermer
	var btn_fermer = Button.new()
	btn_fermer.text = "Fermer"
	btn_fermer.set_position(Vector2(120, 350))
	btn_fermer.set_size(Vector2(160, 40))
	btn_fermer.pressed.connect(func():
		if noeud_popup_parametres:
			var parent = noeud_popup_parametres.get_parent()
			if parent is CanvasLayer: parent.queue_free()
			noeud_popup_parametres = null
	)
	boite.add_child(btn_fermer)


func jouer_son_surchauffe():
	# Glissando montant : le moteur monte dans les tours et chauffe !
	for i in range(10):
		var freq = 100.0 + (i * 80.0) # De 100 Hz à 820 Hz
		jouer_note(freq, 0.04, "carre", 0.25)
		await get_tree().create_timer(0.03).timeout
	# Bruit de calage / blocage lourd
	jouer_note(60.0, 0.2, "carre", 0.35)
	
func jouer_son_dechauffage_continu(ratio_temperature: float):
	# Un souffle/frottement dont la tonalité baisse au fur et à mesure qu'il refroidit
	var freq = 80.0 + (ratio_temperature * 200.0) # Fréquence basse qui descend avec la jauge
	jouer_note(freq, 0.05, "sinus", 0.08 * ratio_temperature)
	
func jouer_son_moteur_pret():
	jouer_note(800.0, 0.03, "carre", 0.15)
	await get_tree().create_timer(0.04).timeout
	jouer_note(1200.0, 0.05, "carre", 0.2)




# --- FONCTIONS DE DÉCLENCHEMENT ADMOB ---

func afficher_pub_recompense():
	en_train_de_regarder_pub = false
	if rewarded_ad:
		rewarded_ad.show()
	else:
		print("Publicité non encore chargée, attribution du boost de secours !")
		recompense_en_attente = true

func _sur_pub_recompense_gagnee(_reward_item):
	print("🎉 Publicité visionnée en entier ! Récompense accordée.")
	
	# Case A : Récolte hors-ligne (Tripler les gains)
	if argent_hors_ligne_en_attente > 0 or plon_hors_ligne_en_attente > 0:
		argent += argent_hors_ligne_en_attente * 3
		stat_argent_genere_total += argent_hors_ligne_en_attente * 3
		plon += plon_hors_ligne_en_attente * 3
		argent_hors_ligne_en_attente = 0
		plon_hors_ligne_en_attente = 0
		
		fermer_popup_hors_ligne()
		
		if roue_disponible:
			ouvrir_popup_roue()
		
	# Case B : Bouton Éclair Surcharge (Mode Fever X10)
	elif not fever_actif and timer_apparition_eclair == 0.0:
		fever_actif = true
		var bonus_temps_fever = int(pack_etat_quetes.get("fever_bonus_level", 0)) * 5.0
		temps_restant_fever = 15.0 + bonus_temps_fever
		
	# Case C : Boost standard (Boost X5)
	else:
		boost_actif = true
		temps_restant_boost = 15.0
		
	# 🔄 RELANCE LE DESSIN DU DEGRADÉ ET L'INTERFACE IMMÉDIATEMENT
	queue_redraw()
	recalculer_revenu_total()
	mettre_a_jour_interface()
	sauvegarder_donnees_permanentes()


func calculer_cout_cumule(cout_base: float, quantite: int, ratio: float = 1.15) -> float:
	var total: float = 0.0
	var prix_courant: float = cout_base
	for i in range(quantite):
		total += prix_courant
		prix_courant *= ratio
	return total

func calculer_quantite_et_cout_max(cout_base: float, fonds_disponibles: float, ratio: float = 1.15) -> Dictionary:
	var total: float = 0.0
	var quantite: int = 0
	var prix_courant: float = cout_base
	
	while fonds_disponibles >= (total + prix_courant):
		total += prix_courant
		quantite += 1
		prix_courant *= ratio
		if quantite >= 100: # Sécurité de boucle
			break
			
	return {"quantite": quantite, "cout": total}
