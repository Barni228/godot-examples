Example of displaying a preview circle when you change a radius property

`YesTool` is a tool script, so when you change radius it automatically redraws the circle
`NotTool` is a not a tool script, but still when you change `radius` it redraws the circle, because it has a child tool script that redraws the circle every second

`Spy` is a custom node, that i created using `[GlobalClass]`

Note: originally this project was called `poop`, I did my best to change its name but there are still some references to that name
