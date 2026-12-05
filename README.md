# Protocol Zero

Protocol Zero is a 2D sci-fi role-playing game developed using Godot Engine and GDScript. The game combines space exploration, planetary exploration, turn-based combat, character management, and story-driven interactions.

Players can navigate through space, visit planets, interact with NPCs, manage their party, and engage in tactical battles against different types of enemies.

## Features

### Space Exploration

- Spaceship movement with acceleration, rotation, and inertia
- Ship energy management and regeneration
- Orbiting planets and asteroid belts
- Spaceship weapons with shooting cooldowns and recoil
- Planetary navigation and landing
- Dynamic camera effects

### Planetary Exploration

- Top-down character movement
- NPC interactions and dialogue
- Party members following the player
- Enemy encounters
- Interactive environments
- Shops and item trading

### Turn-Based Combat

- Party-based tactical combat
- Turn order management
- Character health and ability points
- Damage and healing abilities
- Enemy-specific combat behavior
- Tactical target selection
- Boss encounters

### Character and Inventory Management

- Party composition management
- Character statistics and levels
- Inventory management
- Consumable items
- In-game currency
- Item purchasing and selling

### Additional Systems

- JSON-based save and load system
- Story event tracking
- Scene management and transitions
- Global audio management
- Interactive user interfaces

## Technology Stack

| Component | Technology |
| --- | --- |
| Game Engine | Godot Engine 4.6 |
| Programming Language | GDScript |
| Rendering | Godot Forward+ |
| Game Architecture | Scene-based architecture |
| Communication | Godot Signals |
| Data Persistence | JSON |
| Version Control | Git |

## Game Architecture

The project follows a modular, scene-based architecture. Core gameplay systems are separated into dedicated components, while global managers handle shared game state and communication between scenes.

```mermaid
flowchart TD
    Game[Protocol Zero]
    Game --> Space[Space Exploration]
    Game --> Planets[Planetary Exploration]
    Game --> Combat[Turn-Based Combat]
    Game --> Managers[Global Systems]

    Space --> Ship[Spaceship Controller]
    Space --> Environment[Planets and Asteroids]
    Space --> Weapons[Space Combat]

    Planets --> Player[Player Controller]
    Planets --> NPC[NPC Interactions]
    Planets --> Shops[Shops]

    Combat --> Turns[Turn Management]
    Combat --> AI[Enemy AI]
    Combat --> Abilities[Ability System]

    Managers --> Party[Party Management]
    Managers --> Inventory[Inventory Management]
    Managers --> Save[Save and Load]
    Managers --> Dialogue[Dialogue System]
    Managers --> Story[Story Tracking]
    Managers --> Audio[Audio Management]
```

## Technical Highlights

### Enemy AI

The combat system implements distinct behaviors for different enemy types.

Enemy decisions are based on character health, available targets, probability-based decision-making, and enemy-specific combat logic.

Support enemies can identify injured allies and prioritize healing, while offensive enemies can prioritize weakened player characters or select alternative targets.

### Extensible Ability System

Character abilities are implemented using a shared base ability class and specialized implementations for damage and healing.

This structure allows new abilities to be introduced without significantly modifying the core combat system.

### Persistent Game State

The save and load system uses JSON serialization to preserve game progress, including:

- Character statistics
- Active party members
- Player inventory
- In-game currency
- Defeated enemies
- Current scene
- Player position

### Global Game Management

Godot's Autoload system is used to maintain shared game state across different scenes.

Dedicated managers handle combat, party composition, inventory, dialogue, audio, input, story events, scene transitions, and game persistence.

## Project Structure

```text
Protocol Zero/
├── assets/                 # Game assets
├── src/
│   ├── global/             # Global game managers
│   ├── planets/
│   │   ├── abilities/      # Character abilities
│   │   ├── battle/         # Combat systems and enemy AI
│   │   ├── enemy/          # Enemy behavior and spawning
│   │   ├── Interactables/  # Interactive objects
│   │   ├── NPC/            # NPC behavior and shops
│   │   ├── player/         # Player and follower controllers
│   │   └── UI/             # Planetary user interfaces
│   └── space/
│       ├── combat/         # Spaceship weapons and effects
│       ├── core/           # Shared space-related components
│       ├── environment/    # Planets and asteroids
│       ├── ship/           # Spaceship controller
│       └── ui/             # Space navigation interface
├── project.godot
└── README.md
```

## Controls

| Key | Action |
| --- | --- |
| W, A, S, D | Character movement |
| A / D | Spaceship rotation |
| W | Spaceship thrust |
| Space | Fire spaceship weapon |
| E | Interact |
| I | Open inventory |

## Getting Started

### Requirements

- Godot Engine 4.6
- Git (optional)

### Running the Project

1. Clone or download the repository.
2. Open Godot Engine.
3. Import the `project.godot` file.
4. Wait for the engine to finish importing the project assets.
5. Press `F5` to launch the game.

## Assets

The project uses a combination of third-party and AI-generated assets.

Third-party assets remain subject to their respective licenses and ownership rights.

## Project Status

Protocol Zero is an independent game development project exploring the implementation of interconnected RPG mechanics, tactical combat, space exploration, and persistent game systems.
