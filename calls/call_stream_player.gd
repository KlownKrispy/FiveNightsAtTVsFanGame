extends AudioStreamPlayer
@onready var finished_sound_player: AudioStreamPlayer = $FinishedSoundPlayer

func _ready() -> void:
	Night.night_changed.connect(_night_changed)
	_night_changed()
@onready var progress_bar: ProgressBar = $ProgressBar
@onready var call_label: RichTextLabel = $ProgressBar/CallLabel
@onready var duration: RichTextLabel = $ProgressBar/Duration
@onready var subtitle: RichTextLabel = $ProgressBar/Subtitle

func _update_subtitles():
	var time := get_playback_position()
	var subtitles := Night.get_current_night().nightCall.get_decoded_subtitles()
	for timestamp in subtitles:
		if time >= timestamp.start and time < timestamp.end:
			subtitle.text = subtitles[timestamp]
			subtitle.visible = true
			return
	subtitle.visible = false
	return

func _process(_delta: float) -> void:
	if playing:
		_update_subtitles()
		progress_bar.value = float(get_playback_position()) / stream.get_length()
		_update_duration_text()

func _night_changed() -> void:
	stream = Night.get_current_night().nightCall.audioFile
	_start_playing()

func _start_playing() -> void:
	play()
	progress_bar.visible = true
	call_label.text = Night.get_current_night().nightCall.numberLabel
	_update_duration_text()
	Night.callRunning = true

func _update_duration_text():
	duration.text = "%s / %s" % [
		_stringify_time(get_playback_position()),
		_stringify_time(stream.get_length())
	]

func _on_finished() -> void:
	progress_bar.visible = false
	finished_sound_player.play()
	Night.callRunning = false

func _stringify_time(seconds: float) -> String:
	var intSeconds := int(seconds)
	@warning_ignore("integer_division")
	var minutesPart := int(intSeconds / 60)
	var secondsPart := intSeconds % 60
	var secondsPartPrefix := ""
	if secondsPart < 10:
		secondsPartPrefix = "0"
	return "%d:%s%d" % [minutesPart, secondsPartPrefix, secondsPart]


func _on_mute_button_pressed() -> void:
	stop()
	_on_finished()
