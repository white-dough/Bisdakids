# Bisdakids: Duwa sa Pagpangita<br>
### A sinugbuanong Binisaya mobile game applciation designed for improving the proficiency of Bisaya children.<br>

Premise: Bisaya young children nowadays are exposed to the various english multimedia entertainment such as Peppa Pig, Cocomelon, and more. Because of this, they are more proficient in the english language rather than their native tongue of bisaya.<br><br>

## Main Menu
![Bisdakids Main Menu](docs/screenshots/main_menu.png)
The entire game interface is immersed in Sinugbuanong Binisaya, providing players with an authentic language experience.<br>
## Gameplay
![Bisdakids Main Menu](docs/screenshots/gameplay.png)
Immerse yourself in a vibrant world filled with objects in Bisaya! Each item comes with a word definition and a pronunciation guide, ensuring an enriching learning journey. While the picture above depicts level 1, reaching level milestones like 5 unlocks the unique boss stage, adding a fresh twist to the classic hidden object gameplay.<br>
## Daily Task and other features
![Bisdakids Main Menu](docs/screenshots/daily_task.png)
Daily tasks keep players engaged, giving them a reason to return for more fun and learning. Explore other exciting features like shops, inventory, and stay tuned for more updates!
<br>
## Technology Stack
* Game Engine
  * Godot 4
* Programming Language
  * GDScript 4
  * PHP (for the API)
* Graphics
  * Adobe Illustrator
* Database (Cloud-hosted, Supabase)
  * PostgreSQL
* API
  * Home-brewed PHP API (Game to Database communication)
* Documentation
  * LaTeX <br><br><br>

## Project Structure
```
addons/        third-party editor plugins (AdMob, pinch/pan camera)
assets/        raw assets: audio/{music,sfx,voice_overs}, fonts/, textures/
autoloads/     global singletons: Game, PhpRequest, Audio, BannerAds, InterstitialAds
data/          JSON data (word definitions, default daily tasks)
docs/          README screenshots (ignored by Godot)
scenes/
  levels/      common/ (Level, BossLevel, HUD, results), level_1..4/, boss_1/
  ui/          main_menu, map, settings, account, store, inventory, daily_task, dialogs
  effects/     reusable particle scenes
scripts/       reusable classes: components/, data/ (LevelCatalog, ItemCatalog, ScenePaths), ui/ (ModalDialog), utils/
themes/        Theme / StyleBox resources
```
All files and folders use `snake_case`. Scene paths used at runtime live in `ScenePaths` and `LevelCatalog`.<br><br>

## OUR TEAM
Dwight Eyac - Project Manager, Technical Manager, Backend Engineer, Database Admin<br>

Gero Monica Alcover - Graphic Arts Lead, Frontend Engineer, Game Designer<br>

Moses Anthony Fat - Lead Frontend Engineer, Full-Stack Web Engineer, Software Developer<br>

Kimberly Paradero - Full-Stack Developer, Frontend Engineer, Systems Analyst<br>

John Carl Villanuvea - Audio Engineer, Bisaya Words, Graphic Artist<br>

## 
Short Explainer Video Link: [youtube link](https://www.youtube.com/watch?v=kKcznEgS6o0)
