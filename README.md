# Minecraft Fantasy++ Custom v2.0 (168 модов + GGTU + Шейдеры, Fabric 1.20.1)

Точная копия актуальной сборки: **168 модов + 3 шейдера + 5 ресурспаков + все настроенные конфиги** (`176 / 176` файлов подтверждены по SHA-1 и SHA-512 через Modrinth API).

## Установка в 1 клик

### Способ 1 — Legacy Launcher / обычный `.minecraft`
1. Скачайте архив репозитория: **Code → Download ZIP** (или [main.zip](https://github.com/softyoga/minecraft-fantasy-plus-plus/archive/refs/heads/main.zip)) и распакуйте.
2. Запустите **`install.bat`**.
3. Выберите папку игры (по умолчанию `D:\Minecraft\game` или `%APPDATA%\.minecraft`).
4. В лаунчере выберите **`fabric-loader-0.16.14-1.20.1`**, выделите **`6144 МБ` (6 ГБ) ОЗУ** и запускайте.

### Способ 2 — Modrinth App / Prism Launcher
1. Скачайте **`Fantasy++-Custom-168-mods.mrpack`** из вкладки **Releases** (или из корня репозитория).
2. Импортируйте `.mrpack` — внутри уже **все 168 модов, шейдеры, ресурспаки и все конфиги**!

## Что внутри (v2.0 Custom)
- **Руды, броня и мечи:** `Mythic Metals`, `Alloy Forgery`, `Immersive Armors`, `Simply Swords`, `Marium's Soulslike Weaponry`, `Better Combat`, `Spell Engine` (`Paladins`, `Wizards`, `Archers`), `Trinkets`.
- **Уникальные статы на оружии и броне:** `Tierify` + `Necronomicon` *(редкость, перековка, разный урон/крит/скорость на каждом мече)*.
- **Зачарования и описания:** `Majrusz's Enchantments`, `Extra Enchantments and Curses`, `Enchantment Descriptions`.
- **Боссы, мобы и мутанты:** `Bosses of Mass Destruction`, `Aquamirae`, `Soulslike Weaponry`, `Mutant Monsters`, `Creeper Overhaul`, `Enderman Overhaul`, `Friends&Foes`, `Mobs of Mythology`, `More Mob Variants`, `Naturalist`.
- **Биомы, данжи и деревни:** `Regions Unexplored` (70+ биомов), `Terralith`, `Tectonic`, `Incendium`, `BetterNether`, `BetterEnd`, `When Dungeons Arise`, `Dungeons and Taverns`, `Towns and Towers`, `Structory`, `CTOV`, весь набор `YUNG's Better`.
- **Прокачка персонажа:** `Pufferfish's Skills` + `Pufferfish's Attributes` + `Default Skill Trees`.
- **Карта и ХП:** `JourneyMap` (`J`, уже с фиксом `common-networking 1.0.6` — без вылетов!), `Neat`, `Jade`.
- **Удалены:** `First-person Model`, `Xaero's World Map`, старый `common-networking 1.0.5`.
- **FPS, апскейлинг и генерация кадров:** `Sodium`, `Lithium`, `Starlight`, `FerriteCore`, `EntityCulling`, `ImmediatelyFast`, `MemoryLeakFix`, `Indium`, `Iris`, `ModernFix`, `MoreCulling`, `BadOptimizations`, `Krypton`, `Noisium`, **`GGTU 5.2.7`** (`TEMPORAL BALANCED` + **`Frame Gen X2`**).
- **Шейдеры:** `MakeUp - Ultra Fast 9.6c` *(активен по умолчанию без тяжёлых теней)*, `Complementary Reimagined r5.10.1`, `BSL v10.0`.
## Обновление v3.0.0-horror (ТОЛЬКО новые моды — копируй и вставь)
Скачай **`horror-balance-update.zip`** из релиза **[v3.0.0-horror](https://github.com/softyoga/minecraft-fantasy-plus-plus/releases/tag/v3.0.0-horror)** (`~140 МБ`):
1. Закрой Minecraft.
2. **УДАЛИ** из папки `mods` старый файл: **`ForgeConfigAPIPort-v8.0.2-1.20.1-Fabric.jar`**
3. **Скопируй** все 17 `.jar` из `horror-balance-update\mods\` → в свою папку `mods\`.
4. *(По желанию)* скопируй 2 ресурспака из `horror-balance-update\resourcepacks\` → в `resourcepacks\`.
5. Запускай игру (в `mods` станет `184` файла).