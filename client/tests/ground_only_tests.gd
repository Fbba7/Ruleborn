extends "res://tests/run.gd"
## The ground's tests alone (tests/ground_tests.gd): a quick check outside
## the whole run.


func _run() -> void:
	GroundTests.new(check).run()
	quit()
