extends RefCounted
## Pictogramas vetoriais rasterizados uma vez por identificador.
const PATHS={
    "Personagem":"M5 21c0-5 3-7 7-7s7 2 7 7 M16 7a4 4 0 1 1-8 0a4 4 0 1 1 8 0",
    "Ações":"M4 13h4l3-8 3 14 3-8h4",
    "Vestuário":"M8 4l-6 4 3 5 3-2v9h8v-9l3 2 3-5-6-4c-1 4-7 4-8 0",
    "Ajustes":"M3 6h5m5 0h8M3 17h10m5 0h3 M12 6a2 2 0 1 1-4 0a2 2 0 1 1 4 0 M17 17a2 2 0 1 1-4 0a2 2 0 1 1 4 0",
    "center":"M3 9V4h5m8 0h5v5M3 15v5h5m8 0h5v-5 M15 12a3 3 0 1 1-6 0a3 3 0 1 1 6 0",
    "close":"M6 6l12 12M18 6L6 18", "more":"M7 10l5 5 5-5","on":"M4 12l5 5 11-12",
    "Em pé":"M12 3v2m0 3v6m-5-3 5-3 5 3m-5 3-3 7m3-7 3 7",
    "Sentada":"M10 3v2m0 3v5h7v7M5 10v7h8",
    "Agachada":"M15 3v2m-1 3-5 5 8 2-5 5H7",
    "Inclinação":"M17 3v2m-2 3-6 5-2 7m2-7 5 7m-2-10 6 1",
    "Caminhada":"M14 3v2m-1 3-3 6-5 6m5-6 5 2 2 5m-5-12 5 3 3-1",
    "Personalizada":"M5 20l4-1 12-12-4-4L5 15z",
    "Livre":"M4 20l6-6m0 0 2-7 4 4-5 5M4 4h4M4 4v4",
    "Oral / Frontal":"M12 3v2m0 2v3m-4 2 4-2 4 2M8 18h8M10 21h4",
    "Traseira / Nádegas":"M6 4v3m12-3v3M6 9c3 6 9 6 12 0M4 13c2 5 4 7 8 7s6-2 8-7",
    "Cadeira inclinada":"M4 20h8M8 20V9l8-4M16 5v8M6 14h6",
    "Frontal baixa":"M12 4v2m0 2v4m-4 1 4-2 4 2M8 16l-2 5m10-5 2 5",
    "De bruços elevada":"M3 16c2-4 5-6 9-6s7 2 9 6M8 10V7m8 3V7",
    "Em pé inclinada":"M16 4v2m-1 3-7 6-2 7m3-7 4 6",
    "Frontal aproximada":"M8 16c1-6 3-9 4-9s3 3 4 9M6 18h12M12 4v3",
    "Sobre superfície":"M4 18h16M7 18l2-8h6l2 8M9 10V7h6v3",
    "play":"M7 4l12 8-12 8z",
    "menu":"M4 7h16M4 12h16M4 17h16",
    "eye_open":"M2 12s4-6 10-6 10 6 10 6-4 6-10 6S2 12 2 12M15 12a3 3 0 1 1-6 0a3 3 0 1 1 6 0",
    "eye_closed":"M3 14c2.2-4 4.6-6 9-6s6.8 2 9 6M7 15.5c.6-1 1.4-1.6 2.2-1.6M12 16.2v-2.2M17 15.5c-.6-1-1.4-1.6-2.2-1.6",
    "hands_hip":"M6 17c0-3.2 1-5.2 2.4-5.2S11 13.8 11 17M13 17c0-3.2 1-5.2 2.4-5.2S18 13.8 18 17M4 19h16",
    "hands_chest":"M6 16c.8-4 2-6.2 3.2-6.2S12 12 12 16M12 16c.2-4 1.4-6.2 2.6-6.2S18 12 18 16M12 5v6",
    "hand_head":"M15 7a3 3 0 1 1-6 0a3 3 0 1 1 6 0M9 10c-2.6 1.4-4 4-4 7.2M9 10c2.4.8 5 .6 7.2-.4",
    "piece_advance":"M12 20V8M8 12l4-6 4 6M7 20h10",
    "hands_open_hip":"M3 13c1.6 2.4 2.6 3.2 3.6 3.2S9 15.4 9 13M15 13c0 2.4 1 3.2 2 3.2s2-.8 3.6-3.2M8 12h8"
}
static var cache:Dictionary={}
static func get_icon(key:String)->Texture2D:
    if not cache.has(key):
        var img:=Image.new()
        var path:String=PATHS.get(key,PATHS["Ações"])
        img.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24"><path d="%s" fill="none" stroke="#f5d6e7" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/></svg>'%path,2.)
        cache[key]=ImageTexture.create_from_image(img)
    return cache[key]
