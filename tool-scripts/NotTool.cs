using Godot;

public partial class NotTool : Node2D
{
	[Export] public int radius = 10;
	// Called every frame. 'delta' is the elapsed time since the previous frame.
	public override void _Process(double delta)
	{
		Rotate((float)delta);
	}
}
