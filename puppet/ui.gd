extends Control

@onready var help_message: VBoxContainer = $MarginContainer/Text/HelpMessage

func _ready() -> void:
    help_message.hide()

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed(&"help"):
        help_message.visible = !help_message.visible