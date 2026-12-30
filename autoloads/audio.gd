extends Node
## Global audio player (autoload "Audio").
## Owns the music, UI sound-effect and object voice-over players.

# Music
const MAIN_BGM: AudioStream = preload("res://assets/audio/music/main_bgm.mp3")
const LEVELS_BGM: AudioStream = preload("res://assets/audio/music/levels_bgm.wav")
const BOSS_BGM: AudioStream = preload("res://assets/audio/music/boss_battle_bgm.wav")

# Button clicks
const WOOD_BTN_SFX: AudioStream = preload("res://assets/audio/sfx/wood_click_sfx.mp3")
const CLOSE_BTN_SFX: AudioStream = preload("res://assets/audio/sfx/close_button_sfx.mp3")
const NORMAL_BTN_SFX: AudioStream = preload("res://assets/audio/sfx/button_clicked_sfx.mp3")
const LEVEL_BTN_SFX: AudioStream = preload("res://assets/audio/sfx/levels_btn_sfx.mp3")

# Gameplay effects
const HINT_SFX: AudioStream = preload("res://assets/audio/sfx/hint_sfx.mp3")
const INCORRECT_SFX: AudioStream = preload("res://assets/audio/sfx/incorrect_sfx.mp3")
const FREEZE_SFX: AudioStream = preload("res://assets/audio/sfx/freeze_sfx.wav")
const CORRECT_SFX: AudioStream = preload("res://assets/audio/sfx/object_found_sfx.mp3")
const BOOK_FLIP_SFX: AudioStream = preload("res://assets/audio/sfx/word_def_sfx.mp3")

# Results
const SUCCESS_SFX: AudioStream = preload("res://assets/audio/sfx/victory_sfx.wav")
const FAIL_SFX: AudioStream = preload("res://assets/audio/sfx/failed_sfx.wav")
const DAILY_TASK_CLAIM_SFX: AudioStream = preload("res://assets/audio/sfx/claim_reward_dt_sfx.wav")

const OBJECT_VOICE_VOLUME_DB := 13.0
const VOICE_DIR := "res://assets/audio/voice_overs/"
## Object node name -> voice-over file. Loaded lazily so ~90 clips are not
## kept in memory for the whole session.
const OBJECT_VOICES := {
	"Angkla": VOICE_DIR + "angkla.wav",
	"Antipara": VOICE_DIR + "antipara.wav",
	"Atsa": VOICE_DIR + "atsa.wav",
	"Bag": VOICE_DIR + "bag.wav",
	"Bahandi": VOICE_DIR + "bahandi.wav",
	"Balde": VOICE_DIR + "balde.wav",
	"Banig": VOICE_DIR + "banig.wav",
	"Baol": VOICE_DIR + "baol.wav",
	"Barel": VOICE_DIR + "barel.wav",
	"Barko": VOICE_DIR + "barko.wav",
	"Baso": VOICE_DIR + "baso.wav",
	"Bisikleta": VOICE_DIR + "bisikleta.wav",
	"Bituon": VOICE_DIR + "bituon.wav",
	"Bola": VOICE_DIR + "bola.wav",
	"Bomba": VOICE_DIR + "bomba.wav",
	"Botas": VOICE_DIR + "botas.wav",
	"Botilya": VOICE_DIR + "botilya.wav",
	"Bukag": VOICE_DIR + "bukag.wav",
	"Bulsita": VOICE_DIR + "bulsita.wav",
	"Bungo": VOICE_DIR + "bungo.wav",
	"Duyan": VOICE_DIR + "duyan.wav",
	"Eroplano": VOICE_DIR + "eroplano.wav",
	"Espada": VOICE_DIR + "espada.wav",
	"Globo": VOICE_DIR + "globo.wav",
	"Gwantes": VOICE_DIR + "gwantes.wav",
	"Hagdanan": VOICE_DIR + "hagdanan.wav",
	"Kaban": VOICE_DIR + "kaban.wav",
	"Kadena": VOICE_DIR + "kadena.wav",
	"Kahig": VOICE_DIR + "kahig.wav",
	"Kalo": VOICE_DIR + "kalo.wav",
	"Kandila": VOICE_DIR + "kandila.wav",
	"Karitilya": VOICE_DIR + "karitilya.wav",
	"Kariton": VOICE_DIR + "kariton.wav",
	"Karton": VOICE_DIR + "karton.wav",
	"Katulganan": VOICE_DIR + "katolganan.wav",
	"Kodak": VOICE_DIR + "kodak.wav",
	"Kumpas": VOICE_DIR + "kompas.wav",
	"Korona": VOICE_DIR + "korona.wav",
	"Kuhit": VOICE_DIR + "kuhit.wav",
	"Kutsara": VOICE_DIR + "kutsara.wav",
	"Kutsilyo": VOICE_DIR + "kutsilyo.wav",
	"Kuwadro": VOICE_DIR + "kuwadro.wav",
	"Lamesa": VOICE_DIR + "lamesa.wav",
	"Lampara": VOICE_DIR + "lampara.wav",
	"Largabista": VOICE_DIR + "largabista.wav",
	"Ligid": VOICE_DIR + "ligid.wav",
	"Lingkuranan": VOICE_DIR + "lingkuranan.wav",
	"Lumay": VOICE_DIR + "lumay.wav",
	"Lutuanan": VOICE_DIR + "lutuanan.wav",
	"Maleta": VOICE_DIR + "maleta.wav",
	"Mansanas": VOICE_DIR + "mansanas.wav",
	"Mapa": VOICE_DIR + "mapa.wav",
	"Orasan": VOICE_DIR + "orasan.wav",
	"Pakwan": VOICE_DIR + "pakwan.wav",
	"Pala": VOICE_DIR + "pala.wav",
	"Pana": VOICE_DIR + "pana.wav",
	"Pangtabas": VOICE_DIR + "pangtabas.wav",
	"Papel": VOICE_DIR + "papel.wav",
	"Payong": VOICE_DIR + "payong.wav",
	"Pigurin": VOICE_DIR + "pigurin.wav",
	"Pluma": VOICE_DIR + "pluma.wav",
	"Plurira": VOICE_DIR + "plurira.wav",
	"Regadera": VOICE_DIR + "regadera.wav",
	"Regalo": VOICE_DIR + "regalo.wav",
	"Sako": VOICE_DIR + "sako.wav",
	"Salag": VOICE_DIR + "salag.wav",
	"Salbabida": VOICE_DIR + "salbabida.wav",
	"Samin": VOICE_DIR + "samin.wav",
	"Sanggot": VOICE_DIR + "sanggot.wav",
	"Sapatos": VOICE_DIR + "sapatos.wav",
	"Sigarilyo": VOICE_DIR + "sigarilyo.wav",
	"Sikoy": VOICE_DIR + "sikoy.wav",
	"Silhig": VOICE_DIR + "silhig.wav",
	"Sinsilyo": VOICE_DIR + "sinsilyo.wav",
	"Sista": VOICE_DIR + "sista.wav",
	"Tawo-tawo": VOICE_DIR + "tawo_tawo.wav",
	"Teleskopyo": VOICE_DIR + "teleskopyo.wav",
	"Tibod": VOICE_DIR + "tibud.wav",
	"Timaan": VOICE_DIR + "timaan.wav",
	"Timbangan": VOICE_DIR + "timbangan.wav",
	"Tinidor": VOICE_DIR + "tinidor.wav",
	"Tirador": VOICE_DIR + "tirador.wav",
	"Tolda": VOICE_DIR + "tolda.wav",
	"Tropeo": VOICE_DIR + "tropeyo.wav",
	"Troso": VOICE_DIR + "troso.wav",
	"Tsarira": VOICE_DIR + "tsarira.wav",
	"Tsinelas": VOICE_DIR + "tsinelas.wav",
	"Yawi": VOICE_DIR + "yawi.wav",
}

var _voice_cache: Dictionary = {}

@onready var bgm_node: AudioStreamPlayer = $MainMenuBGM
@onready var sfx_node: AudioStreamPlayer = $SFX
@onready var object_sfx_node: AudioStreamPlayer = $Object


func play_sfx(sfx: AudioStream) -> void:
	_play(sfx_node, sfx)


func play_bgm(bgm: AudioStream) -> void:
	_play(bgm_node, bgm)


## Starts `bgm` unless it is already the current track (avoids restarting it).
func ensure_bgm(bgm: AudioStream) -> void:
	if bgm_node.stream != bgm:
		play_bgm(bgm)


## Plays the voice-over for a hidden object, by its node name.
func play_object_voice(object_name: String) -> void:
	var voice := get_object_voice(object_name)
	if voice == null:
		push_warning("No voice-over for object '%s'" % object_name)
		return
	object_sfx_node.volume_db = OBJECT_VOICE_VOLUME_DB
	_play(object_sfx_node, voice)


func get_object_voice(object_name: String) -> AudioStream:
	if not OBJECT_VOICES.has(object_name):
		return null
	if not _voice_cache.has(object_name):
		_voice_cache[object_name] = load(OBJECT_VOICES[object_name])
	return _voice_cache[object_name]


func _play(player: AudioStreamPlayer, stream: AudioStream) -> void:
	player.stop()
	player.stream = stream
	player.play()
