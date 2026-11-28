extends Resource
const Piece=preload("res://cloth/garment_profile.gd")
@export var id:String
@export var label:String
@export var compatible_characters:PackedStringArray
@export var pieces:Array[Resource]=[]

func compatible(character_id:String,sources:Dictionary)->bool:
    if id.is_empty() or pieces.is_empty() or (not compatible_characters.is_empty() and not character_id in compatible_characters):return false
    var used:Dictionary={}
    for piece in pieces:
        if not piece is Piece or not piece.valid():return false
        for slot in piece.meshes:
            if used.has(slot) or not sources.has(slot):return false
            if piece.replacements.has(slot) and not piece.replacements[slot] is ArrayMesh:return false
            used[slot]=true
    return true

func by_mesh()->Dictionary:
    var result:Dictionary={}
    for piece in pieces:
        for slot in piece.meshes:result[slot]=piece
    return result
