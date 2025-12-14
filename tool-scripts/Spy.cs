using Godot;

// [GlobalClass] makes this appear in the inspector as a new Node
[Tool]
[GlobalClass]
public partial class Spy : Node2D
{
	[Export] public Color Color = Colors.Red;

	Node _notTool;

	[Export]
	public Node NotTool
	{
		get => _notTool;
		set
		{
			if (value == null)
				_notTool = null;
			else if (value.Get("radius").VariantType == Variant.Type.Int)
				_notTool = value;
			else
				GD.PrintErr($"NotTool does not have a radius property of type int, it is \"{value.Get("radius").VariantType}\"");
		}
	}

	int previous;
	Timer timer;
	// Called when the node enters the scene tree for the first time.
	public override void _Ready()
	{
		// if this is actual game running, then spy deletes itself
		if (!Engine.IsEditorHint())
		{
			// Hide for one frame where we are not deleted yet
			Hide();
			// Delete this in the next frame
			QueueFree();
			// don't run anything after this, like creating a timer
			return;
		}
		// GD.Print("starting");
		if (NotTool == null)
			GD.PrintErr("NotTool is null, please assign it in the inspector.");

		timer = new Timer
		{
			WaitTime = 1.0,   // run every 1 second
		};
		AddChild(timer);

		timer.Timeout += OnTimerTimeout; // connect the signal
		timer.Start();
	}

	// you could do all of this in _Process, but only updating every second is more efficient
	private void OnTimerTimeout()
	{
		if (NotTool is null) return;

		// don't redraw unless the radius has changed, for extra performance
		if (previous != (int)NotTool.Get("radius"))
		{
			previous = (int)NotTool.Get("radius");
			QueueRedraw();
		}
	}

	public override void _Draw()
	{
		DrawCircle(Vector2.Zero, previous, Color);
	}
}
