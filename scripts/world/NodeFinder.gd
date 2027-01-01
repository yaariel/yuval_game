class_name NodeFinder
extends RefCounted
## Finds the nodes of one class anywhere under a node, so rooms and World need no tree walk of their own.


## Every descendant of `parent` that is a `type` (a script class such as Signpost), in scene-tree order.
static func find_all(parent: Node, type: Script) -> Array[Node]:
	var found: Array[Node] = []
	for child in parent.get_children():
		if is_instance_of(child, type):
			found.append(child)
		found.append_array(find_all(child, type))
	return found
