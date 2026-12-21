# Audio: pooled AudioStreamPlayers for SFX (synthesized WAVs) and
# announcer lines (TTS clips, gracefully skipped when absent).
class_name BRAudioManager
extends Node

const SFX := {
	"punch": "res://audio/punch.wav",
	"kick": "res://audio/kick.wav",
	"heavy": "res://audio/heavy.wav",
	"whoosh": "res://audio/whoosh.wav",
	"block": "res://audio/block.wav",
	"clash": "res://audio/clash.wav",
	"dodge": "res://audio/dodge.wav",
	"special": "res://audio/special.wav",
	"ko": "res://audio/ko.wav",
	"click": "res://audio/click.wav",
	"victory": "res://audio/victory.wav",
	"ambient": "res://audio/ambient.wav",
}
const VOICE := {
	"intro": "res://audio/voice_intro.mp3",
	"fight": "res://audio/voice_fight.mp3",
	"ko": "res://audio/voice_ko.mp3",
	"victory": "res://audio/voice_victory.mp3",
}

var _pool: Array[AudioStreamPlayer3D] = []
var _streams := {}
var _voice_streams := {}
var _music: AudioStreamPlayer


func _ready() -> void:
	for key in SFX:
		var res: Resource = load(SFX[key])
		if res is AudioStream:
			_streams[key] = res
	for key in VOICE:
		if ResourceLoader.exists(VOICE[key]):
			var res: Resource = load(VOICE[key])
			if res is AudioStream:
				_voice_streams[key] = res
	for i in 12:
		var p := AudioStreamPlayer3D.new()
		p.max_distance = 60.0
		p.unit_size = 8.0
		add_child(p)
		_pool.append(p)
	_music = AudioStreamPlayer.new()
	_music.volume_db = -6.0
	add_child(_music)
	if _streams.has("ambient"):
		_music.stream = _streams["ambient"]
		_music.play()


func play_sfx(sfx_key: String, pos := Vector3.ZERO, volume_db := 0.0, pitch_range := 0.12) -> void:
	if not _streams.has(sfx_key):
		return
	for p in _pool:
		if not p.playing:
			p.stream = _streams[sfx_key]
			p.global_position = pos
			p.volume_db = volume_db
			p.pitch_scale = 1.0 + randf_range(-pitch_range, pitch_range)
			p.play()
			return


func play_voice(line: String) -> void:
	if not _voice_streams.has(line):
		return
	var vp := AudioStreamPlayer.new()
	vp.stream = _voice_streams[line]
	vp.bus = "Master"
	add_child(vp)
	vp.finished.connect(vp.queue_free)
	vp.play()
