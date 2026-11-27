extends Control

func _ready() -> void:
	EventBus.on_add_mail.connect(_add_mail)
	EventBus.on_add_mail.emit(preload("uid://bw3s5us4ymo0t"))
	EventBus.on_add_mail.emit(preload("uid://dwe7u1kl31nad"))

func _on_mail_exit_button_pressed() -> void:
	visible = false

const MAIL_BUTTON = preload("uid://cypvaakku33ko")
@onready var body_text: RichTextLabel = $MailViewer/BodyContainer/BodyText
@onready var meta_text: RichTextLabel = $MailViewer/MetaContainer/MetaText
@onready var messages: VBoxContainer = $PanelContainer/ScrollContainer/Messages

func _on_email_pressed(contents: EmailContents) -> void:
	meta_text.text = ""
	meta_text.add_text(contents.subject + "\n")
	meta_text.add_text("From: " + contents.sender + "\n")
	meta_text.add_text("To: " + contents.receiver + "\n")
	
	body_text.text = ""
	body_text.add_text(contents.body + "\n")

func _add_mail(contents: EmailContents) -> void:
	var mailButton: MailButton = MAIL_BUTTON.instantiate()
	messages.add_child(mailButton)
	messages.move_child(mailButton, 0)
	mailButton.set_contents(contents)
	mailButton.email_pressed.connect(_on_email_pressed)
