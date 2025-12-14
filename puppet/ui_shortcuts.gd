@tool
extends GridContainer

@export var tab_stop: int = 48:
    set(value):
        tab_stop = value
        for child in get_children():
            _on_child_added(child)

# when a label is added, we will give it default tab stop position
func _ready() -> void:
    connect("child_entered_tree", Callable(self, "_on_child_added"))

func _on_child_added(child) -> void:
    if child is Label:
        child.tab_stops = [tab_stop]