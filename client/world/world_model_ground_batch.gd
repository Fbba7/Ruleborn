## The ground pieces of the models a WorldModel batch holds, drawn as one
## (world_model_ground_batch.gdshader), under the batch. Their sun is turned
## by whatever lights the models (WorldModel.by_hour, the shadow patches),
## on each model's own ground piece; this keeps the joined pieces' sun the
## same as the first model's, so the two never disagree.
extends MeshInstance3D

## The first held model's ground piece material, whose sun this follows.
var source: ShaderMaterial


func _process(_delta: float) -> void:
	follow()


## Takes the source's sun, when it has turned.
func follow() -> void:
	if source == null or material_override == null:
		return
	var to: Variant = source.get_shader_parameter("sun")
	var mat := material_override as ShaderMaterial
	if to != null and to != mat.get_shader_parameter("sun"):
		mat.set_shader_parameter("sun", to)
