using Godot;

[Tool]
public partial class YesTool : Node2D
{
	private int _radius = 100;

	// As soon as you change Wander, we redraw the circle
	[Export]
	public int Radius
	{
		get => _radius;
		set
		{
			_radius = value;
			QueueRedraw();
		}
	}

	// No custom set get, so when you change the color nothing changes automatically
	// You can change wander and then it will redraw with new color
	[Export] public Color Color = Colors.Red;

	public override void _Draw()
	{
		DrawCircle(Vector2.Zero, Radius, Color);
	}
}