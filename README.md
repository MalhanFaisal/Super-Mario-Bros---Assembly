# Super Power Mario Bros (Assembly Edition)

A fully functional, x86 assembly-based platformer built using MASM and the Irvine32 library. Experience classic platforming action with a modern twist, featuring multiple levels, power-ups, and an epic final boss fight!

## 🚀 Features

- **Classic Platforming**: Pixel-perfect (character-based) platforming with gravity, variable jump heights, and collision physics.
- **NEW: Fire Mario Power-up**: Seek out the Fire Flower ('f') to transform and gain the ability to shoot fireballs.
- **NEW: Epic Boss Fight**: Face off against Bowser in a final arena battle. Features a Boss Health Bar and hit-flash animations.
- **Power-ups & Items**: Collect Coins for points, or hit `?` blocks to find Mushrooms and Invincibility stars.
- **High Score Persistence**: Your highest score is automatically saved to [highscore.dat](cci:7://file:///c:/Users/Administrator/Downloads/Game/Game/highscore.dat:0:0-0:0) and persists between gaming sessions.
- **Atmospheric Visuals**: Includes environmental decorations like clouds and castle motifs, all rendered in the Windows console.
- **3D-ish Audio**: Integrated BGM and SFX using the Windows Multimedia API for an immersive experience.

## 🕹️ Controls

| Key | Action |
|-----|--------|
| **A / D** | Move Left / Right |
| **Space** | Jump |
| **R** | Run (Increased Speed) |
| **F** | **Shoot Fireball** (Fire Mario state only) |
| **P** | Pause Game |
| **Esc** | Exit to Main Menu |

## 🛠️ Build Instructions

To build this project from source, you will need **MASM (Microsoft Macro Assembler)** and the **Irvine32 library**.

1. Install the Irvine32 library (recommended path: `C:\Irvine`).
2. Open a Developer Command Prompt for Visual Studio.
3. Run the included build script:
   ```powershell
   ./build.bat
