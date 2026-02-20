extends Control

signal start(level)
signal start40(level)

func _on_PlayButton_pressed():
	emit_signal("start", $SpinBox.value)

func _on_40Line_pressed():
	emit_signal("start40", $SpinBox.value)
