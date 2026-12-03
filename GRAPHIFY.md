# Graphify project map

This repository is a local-first production toolkit for original Roblox story videos.

## Core flow

Story.lua holds narration-aligned shot data. SceneBuilder.lua builds the Roblox set and camera marks. ShortsDirector.client.lua reads story data, frames shots and shows dialogue captions. Studio capture produces numbered clips. post/assemble.py crops, joins, captions, normalizes and exports the final vertical MP4.

## Main nodes

- Story.lua: shot IDs, locations, camera mark IDs, duration, performance cue and line.
- SceneBuilder.lua: deterministic set geometry, environment lighting, actor slots and camera marks.
- ShortsDirector.client.lua: local camera timeline and in-game directing controls.
- post/assemble.py: deterministic editing boundary between Roblox footage and final deliverable.
- README.md: setup and operator instructions.

Keep source story facts and citations with each episode. Do not commit captured video, audio, credentials, private assets, or place files.
