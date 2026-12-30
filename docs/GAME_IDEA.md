# Tombie: game idea

**Target:** Cloud9 × JetBrains: Sky's The Limit Hackathon 2026, Category 3 (Event Mini Game).

**Team:** two people.

**Tools:** Godot, JetBrains tools and Codex Business.

This document records the team's current design decisions. It describes the intended game, not a claim that these features are already implemented. Where older planning documents disagree, this concept takes precedence; those documents still need to be updated as implementation progresses.

## The pitch

Tombie is a short, single-player third-person adventure for a Cloud9 event booth. An adventurer runs without stopping through an underground ancient tomb while skeletons chase from behind. Players steer through a partly unpredictable 3D maze, avoid traps and choose an exit without knowing which second maze awaits. Escape the second maze to win; enter a dead end and the skeletons catch you immediately.

The goal is a run of approximately two minutes, short enough to invite another attempt or hand the controls to the next visitor. A score gives players a reason to replay; its rules are still to be decided.

## How a run plays

1. The player starts in the first underground maze and runs forward automatically.
2. They steer smoothly left and right, navigating junctions and corridors that can rise or descend. Movement is free rather than restricted to lanes. They cannot voluntarily stop or slow down.
3. Skeletons pursue from behind. Traps and obstacles demand quick reactions, including jumping. If an obstacle or collision reduces the player's progress, the skeletons can close the gap and catch them; the precise penalty for each trap remains open.
4. A small corner minimap shows only the nearby area, in the spirit of a Need for Speed minimap. It helps with immediate navigation without revealing the entire maze.
5. The first maze has several recognizable exits. Each leads to a different second maze, but its destination is a surprise to the player.
6. The player escapes the second maze to win. Entering a dead end causes an immediate loss, as does being caught by the skeletons.
7. A result screen shows the outcome and score and lets the next player start quickly.

There are two rounds for the initial game. A third round is a possible future addition, not part of the current scope.

## Replayability and presentation

- Vary maze layouts or their elements between runs so players cannot simply memorize one route. Preserve navigable paths and fair, readable hazards; the generation method is undecided.
- Build distinct second mazes for the different first-maze exits. Their specific themes and number are open decisions.
- Use dark, warm colors and an adventurous ancient-tomb atmosphere. Make paths, traps and exits readable at running speed.
- Support both keyboard and controller. Exact bindings, camera behavior and additional avoidance moves remain to be designed.
- Keep the game approachable for a booth visitor and use original names, artwork, assets and presentation where inspired by Riot titles, as required by the category.

## Current project and gap

The repository contains a playable Godot third-person prototype with a runner, jump, camera, stone maze, minimap, three collectible relics, one gate, a timer and a result screen. It currently uses player-controlled movement rather than automatic running. An earlier separate overhead prototype includes skeletons and traps; those features are not yet part of the third-person game. See the [README](../README.md) for how to run both prototypes.

The concept still needs automatic running and smooth steering, controller support, the third-person skeleton chase and traps, immediate dead-end defeat, nearby-only mapping, maze variation, multiple first-stage exits and distinct playable second mazes. The existing prototype's relic requirement and scoring are not settled requirements for the new design.

## Open design questions

- How should scores be calculated, and should they persist in a local leaderboard?
- How does each trap affect progress or cause defeat? Which avoidance moves besides jumping are needed?
- How are dead ends identified and signaled fairly before immediate defeat?
- How many exits and distinct second mazes are feasible for the two-person team?
- Should approximately two minutes be a hard time limit or a target completion time?
- Which parts of the maze change between runs, and how is every generated route validated?
