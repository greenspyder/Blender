# MCP do Codespace (2026-12-18) — sem segredo

Nenhum servidor existia (`cline config mcp` vazio). Instalado:

- Blender MCP oficial renomeado: `pipx install blender-mcp` (wrapper de
  `mcp-for-blender`), addon com `blender-mcp install-addon` em
  `~/.config/blender/4.2/scripts/addons/blender_mcp.py`. Servidor em
  `localhost:9876`; `BLENDER_PATH` aponta o binário 4.2.15 em `/tmp`.
- Godot AI: `npm i -g @coding-solo/godot-mcp`; `GODOT_PATH` aponta
  `/home/codespace/godot/godot` (4.7.2).

Configuração aplicada em `~/.cline/data/settings/cline_mcp_settings.json`
(sem chave de API):

```json
{
  "mcpServers": {
    "blender": {"command": "blender-mcp", "args": [], "env": {"BLENDER_PATH": "/tmp/blender-4.2.15-linux-x64/blender"}},
    "godot-ai": {"command": "godot-mcp", "args": [], "env": {"GODOT_PATH": "/home/codespace/godot/godot", "PROJECT_PATH": "/workspaces/Blender/DynamicInteraction/game"}}
  }
}
```

Blender precisa de GUI (Xvfb serve): o servidor não sobe em `-b`.
Comando usado: `DISPLAY=:99 XDG_RUNTIME_DIR=/tmp/xdg blender --factory-startup
--python start_mcp.py` (habilita o addon e chama `BlenderMCPServer.start`).
Godot precisa de display para `run_project`; Xvfb `:99`.

Ferramentas provadas: Blender `get_addon_status`, `get_scene_info`,
`execute_blender_code`; Godot `get_godot_version`, `run_project`,
`get_debug_output`, `stop_project`. O estado de processo do Godot só
persiste na mesma sessão MCP (o cliente Cline mantém a sessão; o probe
manual precisa de um só processo).
