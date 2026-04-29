# TODO для tutorial-примера roguelike на Dart

Этот документ определяет отдельный tutorial-oriented TODO для примера, который
должен позволить написать на Dart полный аналог Python tutorial `tcod/v2`.

Исходный tutorial:

- https://rogueliketutorials.com/tutorials/tcod/v2/

Расположение примера в репозитории:

- `example/`

Правила этого TODO:

- Он не зависит от текущего состояния `dart_tcod`.
- Он должен регулярно сверяться с оригинальным tutorial `tcod/v2` и по
  возможности максимально близко повторять его структуру, порядок шагов и
  реализацию, адаптируя только то, что действительно требуется из-за различий
  между Python и Dart или из-за API `dart_tcod`.
- Он перечисляет требуемые публичные возможности и методы, а не текущие
  реализации, внутренние классы или ограничения репозитория.
- Gameplay-логика, ECS/компоненты, inventory, save/load и menu system
  предполагаются частью самого примера, а не `tcod`-обертки.
- Tutorial-пример должен активно использовать комментарии, поясняющие ключевые
  шаги, структуру и нетривиальные решения, чтобы код оставался учебным.
- Для самого tutorial-примера не нужно писать тесты, если это не запрошено
  явно отдельным требованием.
- Если для очередной главы нужна новая возможность, она добавляется сюда как
  требуемый публичный метод или тип.

## Required API Surface

- [x] `TcodTileset.loadTilesheet(path, columns, rows, charmap)`
- [x] `TcodContext.create(options, {tileset})`
- [x] `TcodContext.present(console)`
- [x] `TcodContext.pollEvent()`
- [x] `TcodContext.waitForEvent({timeout})`
- [x] `TcodConsole.create(width, height)`
- [x] `TcodConsole.clear()`
- [x] `TcodConsole.setChar(x, y, codePoint)`
- [x] `TcodConsole.setForeground(x, y, color)`
- [x] `TcodConsole.setBackground(x, y, color)`
- [x] `TcodConsole.putCharEx(x, y, codePoint, foreground, background)`
- [x] `TcodConsole.print(x, y, string, {foreground, background, alignment, backgroundFlag})`
- [x] `TcodConsole.printRect(x, y, width, height, string, {foreground, background, alignment, backgroundFlag}) -> int`
- [x] `TcodConsole.getHeightRect(x, y, width, height, string) -> int`
- [x] `TcodConsole.drawRect(x, y, width, height, {codePoint, foreground, background, backgroundFlag})`
- [x] `TcodConsole.drawFrame(x, y, width, height, {title, foreground, background, backgroundFlag, clear})`
- [x] `TcodConsole.tilesRgb`
- [x] `TcodMap.create(width, height)`
- [x] `TcodMap.setProperties(x, y, {isTransparent, isWalkable})`
- [x] `TcodMap.computeFov(originX, originY, {radius, lightWalls, algorithm})`
- [x] `TcodMap.isInFov(x, y)`
- [x] `TcodPath.createFromMap(map, {diagonalCost})`
- [x] `TcodPath.compute(originX, originY, destinationX, destinationY)`
- [x] `TcodPath.walk()`
- [x] `TcodPath.isEmpty`
- [ ] `TcodRandom.create({seed, algorithm})`
- [ ] `TcodRandom.nextInt(min, max)`
- [ ] `TcodRandom.nextDouble(min, max)`

## Chapter TODO

### Part 1: окно, тайлсет, игрок, движение

- Оригинал: https://rogueliketutorials.com/tutorials/tcod/v2/part-1/

- Нужные методы:
  - [x] `TcodTileset.loadTilesheet`
  - [x] `TcodContext.create`
  - [x] `TcodConsole.create`
  - [x] `TcodContext.present`
  - [x] `TcodContext.waitForEvent`
  - [x] `TcodConsole.clear`
  - [x] `TcodConsole.putCharEx`
- Результат:
  - [x] открыть окно;
  - [x] отрисовать `@`;
  - [x] двигать игрока по стрелкам/WASD;
  - [x] закрывать приложение по `Escape` и quit event.

### Part 2: сущности, карта, рендер

- Оригинал: https://rogueliketutorials.com/tutorials/tcod/v2/part-2/

- Нужные методы:
  - [x] `TcodConsole.tilesRgb`
  - [x] `TcodConsole.print`
- Результат:
  - [x] отделить сущности от рендера;
  - [x] хранить карту тайлов;
  - [x] рисовать стены, пол и сущности;
  - [x] запрещать проход через блокирующие клетки.

### Part 3: генерация подземелья

- Оригинал: https://rogueliketutorials.com/tutorials/tcod/v2/part-3/

- Нужные методы:
  - [x] базовые консольные draw-операции из предыдущих частей;
  - [x] `TcodRandom.nextInt`
- Результат:
  - [x] генерировать комнаты и коридоры;
  - [x] размещать игрока;
  - [x] получить новый dungeon на старте игры.

### Part 4: field of view

- Оригинал: https://rogueliketutorials.com/tutorials/tcod/v2/part-4/

- Нужные методы:
  - [x] `TcodMap.create`
  - [x] `TcodMap.setProperties`
  - [x] `TcodMap.computeFov`
  - [x] `TcodMap.isInFov`
- Результат:
  - [x] пересчитывать видимость от игрока;
  - [x] скрывать невидимые сущности;
  - [x] различать `visible` и `explored` tiles.

### Part 5: враги, bump, очередность ходов

- Оригинал: https://rogueliketutorials.com/tutorials/tcod/v2/part-5/

- Нужные методы:
  - API предыдущих частей.
- Результат:
  - [x] враги размещаются на карте;
  - [x] bump в занятую клетку запускает атаку, а не движение;
  - [x] после хода игрока выполняются ходы врагов.

### Part 6: бой, смерть, AI, pathfinding

- Оригинал: https://rogueliketutorials.com/tutorials/tcod/v2/part-6/

- Нужные методы:
  - [x] `TcodPath.createFromMap`
  - [x] `TcodPath.compute`
  - [x] `TcodPath.walk`
  - [x] `TcodPath.isEmpty`
- Результат:
  - [x] враги умеют идти к игроку;
  - [x] melee наносит урон;
  - [x] сущности умирают и меняют состояние;

### Part 7: интерфейс

- Оригинал: https://rogueliketutorials.com/tutorials/tcod/v2/part-7/

- Нужные методы:
  - [x] `TcodConsole.print`
  - [x] `TcodConsole.printRect`
  - [x] `TcodConsole.getHeightRect`
  - [x] `TcodConsole.drawRect`
  - [x] `TcodConsole.drawFrame`
- Результат:
  - [x] вынести игровые цвета в отдельный tutorial-модуль;
  - [x] заменить текстовый HP на цветную полоску HP;
  - [x] уменьшить высоту карты, чтобы освободить нижнюю UI-область;
  - [x] добавить базовый `message log` с накоплением и стэкингом сообщений;
  - [x] выводить welcome-сообщение в `message log`;
  - [x] заменить `print` в атаке и смерти на цветные сообщения в `message log`;
  - [x] выводить `message log` в нижней UI-области;
  - [x] отслеживать позицию мыши в координатах тайлов;
  - [x] показывать имена видимых сущностей под курсором мыши;
  - [x] добавить экран истории сообщений, открываемый клавишей `v`, со скроллом.

### Part 8: предметы и инвентарь

- Оригинал: https://rogueliketutorials.com/tutorials/tcod/v2/part-8/

- Нужные методы:
  - [x] `TcodConsole.print`
  - [x] `TcodConsole.drawFrame`
  - [x] события клавиатуры.
- Результат:
  - [x] выполнить рефакторы после Part 7: `BaseAI` как action, `parent`
        вместо прямой привязки компонента к entity, перенос item-parent в
        `GameMap`/`Inventory`;
  - [x] расширить цвета для invalid/impossible/error/healing сообщений;
  - [x] добавить `Fighter.heal` и `Fighter.takeDamage`;
  - [x] добавить исключение `Impossible` и обработку невозможных действий без
        траты хода игрока;
  - [x] игнорировать `Impossible` во время ходов AI;
  - [x] добавить `Consumable` и `HealingConsumable`;
  - [x] добавить `Item` и фабрику `healthPotion`;
  - [x] генерировать healing potions в комнатах через `maxItemsPerRoom`;
  - [x] добавить `Inventory` с capacity, списком items и drop-логикой;
  - [x] добавить inventory игроку и пустые inventory врагам;
  - [x] добавить `GameMap.items`;
  - [x] добавить `PickupAction` и подбор предметов клавишей `g`;
  - [x] добавить `ItemAction` для активации предметов;
  - [x] добавить `AskUserEventHandler` для временных режимов ввода;
  - [x] добавить inventory menu с выбором предмета по буквам `a-z`;
  - [x] открыть use menu клавишей `i`;
  - [x] открыть drop menu клавишей `d`;
  - [x] использовать healing potion и удалять его из inventory после успешного
        применения;
  - [x] не расходовать healing potion и ход, если HP уже полный;
  - [x] убрать отдельный `EscapeAction`, если выход уже обрабатывается
        event-handler'ами.

### Part 9: target selection и ranged items

- Оригинал: https://rogueliketutorials.com/tutorials/tcod/v2/part-9/

- Нужные методы:
  - [x] mouse events;
  - [x] `TcodConsole.drawFrame`;
  - [x] `TcodMap.isInFov`.
- Результат:
  - [x] расширить цвета для ranged/status эффектов;
  - [x] добавить `Entity.distance`;
  - [x] добавить `LightningDamageConsumable`;
  - [x] добавить `lightningScroll` и генерировать его вместо части healing
        potions;
  - [x] добавить confirm keys для target selection;
  - [x] добавить `SelectIndexHandler` с курсором выбора клетки, управлением
        клавиатурой/мышью и модификаторами скорости;
  - [x] добавить `LookHandler`, открываемый клавишей `/`;
  - [x] добавить `ConfusedEnemy`, который временно ходит случайно и потом
        возвращает прежний AI;
  - [x] добавить `SingleRangedAttackHandler` для выбора одной цели;
  - [x] добавить `ConfusionConsumable`;
  - [x] добавить `confusionScroll` и генерировать его через item chances;
  - [x] запретить targeted scrolls по невидимой клетке, пустой клетке или
        самому игроку, где это требуется оригиналом;
  - [x] добавить `AreaRangedAttackHandler` с подсветкой области действия;
  - [x] добавить `FireballDamageConsumable`;
  - [x] добавить `fireballScroll` и генерировать его через item chances;
  - [x] наносить fireball-урон всем actors в радиусе, включая игрока, и не
        расходовать scroll, если целей нет.

### Part 10: save/load

- Оригинал: https://rogueliketutorials.com/tutorials/tcod/v2/part-10/

- Нужные методы:
  - прямых `tcod`-методов не требуется сверх уже имеющихся.
- Результат:
  - [x] расширить цвета для main menu;
  - [x] добавить `QuitWithoutSaving`;
  - [x] добавить `BaseEventHandler` и `ActionOrHandler`, чтобы handlers могли
        возвращать action или следующий handler;
  - [x] перевести input handlers на возврат нового handler вместо прямой
        записи в `engine.eventHandler`;
  - [x] переносить переход в game-over handler в общий action handling после
        смерти игрока;
  - [x] хранить активный handler в `main`, а не в `Engine`;
  - [x] убрать `eventHandler` из `Engine`;
  - [x] вынести создание новой игры в `setup_game.newGame`;
  - [x] добавить main menu с background image и пунктами `new game`,
        `continue`, `quit`;
  - [x] запускать приложение с main menu вместо немедленного создания dungeon;
  - [x] добавить сохранение `Engine` в `savegame.sav`;
  - [x] сохранять игру при штатном выходе и unexpected exception, если активен
        игровой handler;
  - [x] добавить `PopupMessage` для ошибок загрузки;
  - [x] добавить загрузку `savegame.sav` из main menu;
  - [x] показывать popup, если save отсутствует или не загрузился;
  - [x] при game over удалять `savegame.sav` и выходить без сохранения;
  - [x] добавить `*.sav` в `.gitignore`.

### Part 11: этажи и progression

- Оригинал: https://rogueliketutorials.com/tutorials/tcod/v2/part-11/

- Нужные методы:
  - [x] `TcodRandom.nextInt`;
  - [x] text/frame helpers.
- Результат:
  - [x] добавить tile `downStairs` и хранить `downstairsLocation` на карте;
  - [x] размещать лестницу в последней комнате этажа;
  - [x] показывать текущий dungeon level в UI;
  - [x] добавить `GameWorld` с `currentFloor` и `generateFloor`;
  - [x] генерировать новый этаж через `GameWorld.generateFloor`;
  - [x] добавить `TakeStairsAction` и спуск по клавише `>`;
  - [x] лечить игрока на половину `maxHp` при спуске и писать сообщение;
  - [x] добавить `Level` component с `currentLevel`, XP, `xpGiven` и порогом следующего уровня;
  - [x] выдавать игроку XP за смерть врагов;
  - [x] добавить `LevelUpAction` и `LevelUpEventHandler`;
  - [x] выбирать бонус level up: Constitution, Strength или Agility;
  - [x] блокировать обычные действия, пока игрок не выбрал level-up бонус;
  - [x] добавить `CharacterScreenEventHandler` по клавише `c`;
  - [x] показывать в character screen level, XP, XP до следующего уровня, attack и defense.

### Part 12: scaling difficulty

- Оригинал: https://rogueliketutorials.com/tutorials/tcod/v2/part-12/

- Нужные методы:
  - [x] `TcodRandom.nextInt`.
- Результат:
  - [x] добавить `maxItemsByFloor` и `maxMonstersByFloor`;
  - [x] добавить helper для выбора максимального значения по текущему этажу;
  - [x] передавать в `placeEntities` номер этажа вместо фиксированных лимитов;
  - [x] убрать фиксированные `maxMonstersPerRoom` и `maxItemsPerRoom` из `GameWorld`/setup;
  - [x] добавить weighted tables `itemChances` и `enemyChances`;
  - [x] сделать helper weighted random selection для сущностей по этажу;
  - [x] генерировать monsters/items через weighted tables;
  - [x] постепенно повышать число монстров и предметов по этажам;
  - [x] постепенно открывать новые предметы по этажам;
  - [x] увеличивать шанс troll на глубоких этажах.

### Part 13: equipment

- Оригинал: https://rogueliketutorials.com/tutorials/tcod/v2/part-13/

- Нужные методы:
  - [x] `TcodConsole.print`
  - [x] `TcodConsole.drawFrame`
- Результат:
  - [x] добавить `EquipmentType` для weapon/armor;
  - [x] добавить `Equippable` component с `powerBonus`, `defenseBonus` и типом слота;
  - [x] добавить equippable variants: Dagger, Sword, Leather Armor, Chain Mail;
  - [x] сделать `Item` совместимым и с `Consumable`, и с `Equippable`;
  - [x] не активировать `ItemAction`, если у item нет consumable;
  - [x] добавить `Equipment` component со слотами weapon/armor;
  - [x] считать `powerBonus` и `defenseBonus` из экипированных предметов;
  - [x] добавить `itemIsEquipped`, `equipToSlot`, `unequipFromSlot` и `toggleEquip`;
  - [x] добавить `Equipment` component всем actor factories;
  - [x] заменить `Fighter.power/defense` на computed значения из base stat + equipment bonus;
  - [x] обновить level-up, чтобы он повышал `basePower`/`baseDefense`;
  - [x] добавить factories для dagger, sword, leather armor и chain mail;
  - [x] добавить sword и chain mail в floor-based `itemChances`;
  - [x] добавить `EquipAction`;
  - [x] в inventory menu показывать `(E)` рядом с экипированными предметами;
  - [x] при выборе equippable item из inventory выполнять equip/unequip;
  - [x] при drop экипированного предмета сначала unequip;
  - [x] выдавать игроку стартовые dagger и leather armor;
  - [x] экипировать стартовые предметы без сообщений в message log.

## Acceptance

- [ ] На основе этого API можно реализовать полный аналог tutorial `tcod/v2`
      на Dart.
- [ ] В TODO не фиксируются детали текущей реализации пакета, внутренние
      классы, roadmap или существующие ограничения.
- [ ] Tutorial-пример сопровождается достаточным количеством комментариев,
      чтобы по коду можно было последовательно проходить главы как учебный
      материал.
- [ ] Если какой-то chapter требует новую возможность, она добавляется сюда
      как требуемый публичный метод или тип.

## Assumptions

- [ ] `tcod`-слой должен давать только низко- и среднеуровневые примитивы:
      окно, консоль, ввод, FOV, pathfinding, RNG, цвета и текстовые draw
      helpers.
- [ ] Более высокоуровневые gameplay-системы остаются на стороне примера.
- [ ] Новые convenience-методы добавляются только если они реально сокращают
      код tutorial-примера, а не расширяют API без необходимости.
