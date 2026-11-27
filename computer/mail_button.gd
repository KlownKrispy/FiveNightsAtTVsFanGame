class_name MailButton
extends Button

@export var contents: EmailContents = preload("uid://bw3s5us4ymo0t")

signal email_pressed(outContents: EmailContents)

func _on_pressed() -> void:
	email_pressed.emit(contents)

func set_contents(c: EmailContents) -> void:
	contents = c
	text = c.subject
