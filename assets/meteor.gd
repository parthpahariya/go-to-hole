@tool
extends RefCounted

# Local +X follows the flight direction. Only the rocky head is solid.
static func draw(canvas: CanvasItem, age: float):
	var tail = -42.0 - 5.0 * sin(age * 28.0)
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(tail, 0), Vector2(-17, -4), Vector2(-28, -7),
		Vector2(-2, -9), Vector2(5, 0), Vector2(-2, 9),
		Vector2(-32, 6), Vector2(-17, 3)
	]), Color("ff4928"))
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(tail + 10, 0), Vector2(-4, -7), Vector2(3, 0), Vector2(-4, 7)
	]), Color("ffbf39"))
	canvas.draw_circle(Vector2.ZERO, 10, Color("fff1ad"))
	canvas.draw_circle(Vector2(-1, 0), 8, Color("b14332"))
	canvas.draw_circle(Vector2(-2, 1), 6, Color("47243e"))
	canvas.draw_circle(Vector2(1, -3), 2, Color("ff8735"))
	canvas.draw_circle(Vector2(-5, 3), 1.5, Color("ffbf39"))
