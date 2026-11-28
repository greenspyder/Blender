extends Resource
const Character=preload("res://rig/character_profile.gd")
@export var characters:Array[Character]=[]

func entries()->Dictionary:
    var result:Dictionary={}
    for character in characters:
        if character==null or character.model==null or character.character_id.is_empty():continue
        if not result.has(character.character_id):result[character.character_id]=character
    return result
