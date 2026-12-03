# Roblox Shorts production project

Separate local project template; does not change the open game. Includes scene builder, camera director and data-driven story.

## Setup
1. Create and save a new Baseplate place as MountainManShorts.rbxl.
2. Install Rojo and its Studio plugin from their official sources. From this folder run rojo serve default.project.json and connect Studio. This syncs only this project.
3. In Studio Command Bar run: require(game.ServerScriptService.Shorts.SceneBuilder).Build()
4. Replace ActorSlots with custom R15 character rigs. Add expressive face textures and authored animation assets. Those art assets need to be authored for your channel.
5. In portrait test viewport, start play. F6 advances through shots, F7 replays, F8 restores player camera. Record shots as capture/01.mp4 through 11.mp4.

## Workflow
Edit shot data in src/ReplicatedStorage/Shorts/Story.lua. Each shot declares its camera mark, duration, performance cue and narration line. SceneBuilder creates the reusable mountain village set and camera marks. The director provides eased camera moves and captions. Record individual takes with Studio or your preferred capture tool.

Use post/assemble.py to concatenate per-shot clips, crop to 1080x1920, burn timed karaoke captions, mix narration, normalize loudness and export H.264. Provide a word-timed JSON file:

    [{"text":"This","start":0.1,"end":0.3}]

Run:

    python post/assemble.py --capture-dir capture --voice voice.wav --words words.json --out final-short.mp4

Review the export before upload. Nothing publishes automatically. The project gives the production backbone; channel-level character fidelity requires custom R15 rigs, faces, bespoke animation, and shot-specific acting.
