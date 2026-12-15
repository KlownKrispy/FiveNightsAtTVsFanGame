class_name CallResource
extends Resource

@export var numberLabel: String = "Bossman"
@export var audioFile: AudioStream = null
@export var subtitleFile: String = ""

var _decoded: Dictionary[SubtitleTimestamp, String] = {}

class SubtitleTimestamp:
	var start: float = 0.0
	var end: float = 0.0
	func _init(s: float, e: float):
		self.start = s
		self.end = e
	func copy() -> SubtitleTimestamp:
		return SubtitleTimestamp.new(start, end)

var _done := false
func get_decoded_subtitles() -> Dictionary[SubtitleTimestamp, String]:
	if _done:
		return _decoded
	var file = FileAccess.open(subtitleFile, FileAccess.READ)
	var fixes: Array[SubtitleTimestamp] = []
	var starts: Array[float] = []
	while not file.eof_reached():
		var line := file.get_line()
		if line.is_empty():
			continue
		var spl := line.split(' ', false, 1)
		var text = spl[1]
		var timeString = spl[0]
		var spl2 := timeString.split('-', true, 1)
		var timeStartString = spl2[0]
		var timeEndString = spl2[1]
		var timeStart := _decode_timestamp(timeStartString)
		var timeEnd := _decode_timestamp(timeEndString)
		var timestamp = SubtitleTimestamp.new(timeStart, timeEnd)
		starts.append(timeStart)
		assert(timeStart >= 0)
		if timeEnd < 0:
			fixes.append(timestamp)
		_decoded[timestamp] = text
	starts.sort()
	for ts in fixes:
		var start := ts.start
		var idx = starts.find(start) + 1
		assert(idx > 0)
		var end := INF
		if idx < len(starts):
			end = starts[idx]
		var newTS = SubtitleTimestamp.new(start, end)
		_decoded[newTS] = _decoded[ts]
		_decoded.erase(ts)
	_done = true
	return _decoded

func _decode_timestamp(s: String) -> float:
	if s == '-':
		return -1.0
	var t := 0.0
	var segments := s.split(':')
	var l := len(segments)
	for i in l:
		var exponent := (l-i-1)
		t += (60**exponent) * float(segments[i])
	return t
