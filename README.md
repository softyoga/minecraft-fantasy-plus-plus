# Minecraft Fantasy++ 1.4.1 Custom (168 модов, Fabric 1.20.1) + 100+ FPS Shaders

Кастомная сборка на базе **Fantasy++ 1.4.1** с прокачкой, кучей мобов/боссов, **JourneyMap** и максимальной оптимизацией под **Ryzen 5 2600X + RX 580 8 ГБ + 16 ГБ ОЗУ**.

> Сами `.jar` модов и `.zip` шейдеров не заливаются в git — `install.bat` скачивает все файлы напрямую с официального **Modrinth API** с проверкой **SHA-1**.

## Что в сборке
- **База (руды, броня, мечи, данжи, боссы):** `Mythic Metals`, `Alloy Forgery`, `Immersive Armors`, `Simply Swords`, `Marium's Soulslike Weaponry`, `Better Combat`, `Spell Engine` (`Paladins`, `Wizards`, `Archers`), `Bosses of Mass Destruction`, `Aquamirae`, `BetterNether`, `Dungeons and Taverns`, `Terralith`, `CTOV`, полный набор `YUNG's Better`.
- **Добавлены мобы и мутанты:** `Mutant Monsters`, `Creeper Overhaul`, `Enderman Overhaul` *(+ базовые `Friends&Foes`, `Mobs of Mythology`, `More Mob Variants`, `Naturalist`)*.
- **Добавлена прокачка персонажа:** `Pufferfish's Skills` + `Pufferfish's Attributes` + `Default Skill Trees`.
- **Добавлена карта:** `JourneyMap` (`J` — карта, миникарта, точки смерти).
- **Удалены:** `First-person Model` (тело от первого лица) и `Xaero's World Map` (заменён на `JourneyMap`).
- **Оптимизация (100+ FPS):** `Sodium`, `Lithium`, `Starlight`, `FerriteCore`, `EntityCulling`, `ImmediatelyFast`, `MemoryLeakFix`, `Indium`, `Iris`, **`ModernFix`**, **`MoreCulling`**, **`BadOptimizations`**, **`Krypton`**, **`Noisium`**.
- **Полоски ХП и HUD:** `Neat`, `Jade`.
- **Доп. биомы, данжи и деревни:** `Regions Unexplored`, `When Dungeons Arise`, `Towns and Towers`, `Structory`.
- **Уникальные статы оружия и брони:** `Tierify` *(редкость, перековка, разные характеристики на каждом мече и броне)*.
- **Новые зачарования и описания:** `Majrusz's Enchantments`, `Extra Enchantments and Curses`, `Enchantment Descriptions`.
- **Апскейлинг и генерация кадров:** `GGTU 5.2.7` (включены `TEMPORAL BALANCED` + `Frame Gen X2`, оверлей и низкая задержка).
- **Шейдеры:** `MakeUp - Ultra Fast` (настроен без тяжёлых теней для 100+ FPS), `Complementary Reimagined` и `BSL`.

## Установка в 1 клик (Legacy Launcher / `.minecraft`)
1. Скачайте архив репозитория (**Code → Download ZIP**) и распакуйте.
2. Запустите **`install.bat`**.
3. В лаунчере выберите **`fabric-loader-0.16.14-1.20.1`**, выделите **`6144 МБ` (6 ГБ) ОЗУ** и запускайте.

## Файлы репозитория
- `install.bat` / `install.ps1` — автоматический установщик.
- `Fantasy++-1.4.1.mrpack` — базовый манифест сборки (`9,5 МБ`).
- `configs/` — `iris.properties`, `sodium-options.json`, `MakeUp-UltraFast-9.6c.zip.txt`, `options.txt`, `resolutionscaler.json`.
- `changes.json` — полный список установленных `.jar` модов, шейдеров и изменений.
- `modlist.json` — манифест базовых модов со ссылками и SHA-1.

## Горячие клавиши
- **`J`** — карта JourneyMap.
- **`K`** — прокачка навыков / выключение шейдеров *(если совпадут, переназначьте в Настройки → Управление)*.
- **`O`** — выбор шейдера.
