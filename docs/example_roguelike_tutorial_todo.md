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
  - [ ] вынести игровые цвета в отдельный tutorial-модуль;
  - [ ] заменить текстовый HP на цветную полоску HP;
  - [ ] уменьшить высоту карты, чтобы освободить нижнюю UI-область;
  - [ ] добавить базовый `message log` с накоплением и стэкингом сообщений;
  - [ ] выводить welcome-сообщение в `message log`;
  - [ ] заменить `print` в атаке и смерти на цветные сообщения в `message log`;
  - [ ] выводить `message log` в нижней UI-области;
  - [ ] отслеживать позицию мыши в координатах тайлов;
  - [ ] показывать имена видимых сущностей под курсором мыши;
  - [ ] добавить экран истории сообщений, открываемый клавишей `v`, со скроллом.

### Part 8: предметы и инвентарь

- Оригинал: https://rogueliketutorials.com/tutorials/tcod/v2/part-8/

- Нужные методы:
  - [x] `TcodConsole.print`
  - [x] `TcodConsole.drawFrame`
  - [x] события клавиатуры.
- Результат:
  - [ ] выполнить рефакторы после Part 7: `BaseAI` как action, `parent`
        вместо прямой привязки компонента к entity, перенос item-parent в
        `GameMap`/`Inventory`;
  - [ ] расширить цвета для invalid/impossible/error/healing сообщений;
  - [ ] добавить `Fighter.heal` и `Fighter.takeDamage`;
  - [ ] добавить исключение `Impossible` и обработку невозможных действий без
        траты хода игрока;
  - [ ] игнорировать `Impossible` во время ходов AI;
  - [ ] добавить `Consumable` и `HealingConsumable`;
  - [ ] добавить `Item` и фабрику `healthPotion`;
  - [ ] генерировать healing potions в комнатах через `maxItemsPerRoom`;
  - [ ] добавить `Inventory` с capacity, списком items и drop-логикой;
  - [ ] добавить inventory игроку и пустые inventory врагам;
  - [ ] добавить `GameMap.items`;
  - [ ] добавить `PickupAction` и подбор предметов клавишей `g`;
  - [ ] добавить `ItemAction` для активации предметов;
  - [ ] добавить `AskUserEventHandler` для временных режимов ввода;
  - [ ] добавить inventory menu с выбором предмета по буквам `a-z`;
  - [ ] открыть use menu клавишей `i`;
  - [ ] открыть drop menu клавишей `d`;
  - [ ] использовать healing potion и удалять его из inventory после успешного
        применения;
  - [ ] не расходовать healing potion и ход, если HP уже полный;
  - [ ] убрать отдельный `EscapeAction`, если выход уже обрабатывается
        event-handler'ами.

### Part 9: target selection и ranged items

- Оригинал: https://rogueliketutorials.com/tutorials/tcod/v2/part-9/

- Нужные методы:
  - [x] mouse events;
  - [x] `TcodConsole.drawFrame`;
  - [x] `TcodMap.isInFov`.
- Результат:
  - [ ] расширить цвета для ranged/status эффектов;
  - [ ] добавить `Entity.distance`;
  - [ ] добавить `LightningDamageConsumable`;
  - [ ] добавить `lightningScroll` и генерировать его вместо части healing
        potions;
  - [ ] добавить confirm keys для target selection;
  - [ ] добавить `SelectIndexHandler` с курсором выбора клетки, управлением
        клавиатурой/мышью и модификаторами скорости;
  - [ ] добавить `LookHandler`, открываемый клавишей `/`;
  - [ ] добавить `ConfusedEnemy`, который временно ходит случайно и потом
        возвращает прежний AI;
  - [ ] добавить `SingleRangedAttackHandler` для выбора одной цели;
  - [ ] добавить `ConfusionConsumable`;
  - [ ] добавить `confusionScroll` и генерировать его через item chances;
  - [ ] запретить targeted scrolls по невидимой клетке, пустой клетке или
        самому игроку, где это требуется оригиналом;
  - [ ] добавить `AreaRangedAttackHandler` с подсветкой области действия;
  - [ ] добавить `FireballDamageConsumable`;
  - [ ] добавить `fireballScroll` и генерировать его через item chances;
  - [ ] наносить fireball-урон всем actors в радиусе, включая игрока, и не
        расходовать scroll, если целей нет.

### Part 10: save/load

- Оригинал: https://rogueliketutorials.com/tutorials/tcod/v2/part-10/

- Нужные методы:
  - прямых `tcod`-методов не требуется сверх уже имеющихся.
- Результат:
  - [ ] расширить цвета для main menu;
  - [ ] добавить `QuitWithoutSaving`;
  - [ ] добавить `BaseEventHandler` и `ActionOrHandler`, чтобы handlers могли
        возвращать action или следующий handler;
  - [ ] перевести input handlers на возврат нового handler вместо прямой
        записи в `engine.eventHandler`;
  - [ ] переносить переход в game-over handler в общий action handling после
        смерти игрока;
  - [ ] хранить активный handler в `main`, а не в `Engine`;
  - [ ] убрать `eventHandler` из `Engine`;
  - [ ] вынести создание новой игры в `setupGame.newGame`;
  - [ ] добавить main menu с background image и пунктами `new game`,
        `continue`, `quit`;
  - [ ] запускать приложение с main menu вместо немедленного создания dungeon;
  - [ ] добавить сохранение `Engine` в `savegame.sav`;
  - [ ] сохранять игру при штатном выходе и unexpected exception, если активен
        игровой handler;
  - [ ] добавить `PopupMessage` для ошибок загрузки;
  - [ ] добавить загрузку `savegame.sav` из main menu;
  - [ ] показывать popup, если save отсутствует или не загрузился;
  - [ ] при game over удалять `savegame.sav` и выходить без сохранения;
  - [ ] добавить `*.sav` в `.gitignore`.

### Part 11: этажи и progression

- Оригинал: https://rogueliketutorials.com/tutorials/tcod/v2/part-11/

- Нужные методы:
  - [x] `TcodRandom.nextInt`;
  - [x] text/frame helpers.
- Результат:
  - [ ] добавить tile `downStairs` и хранить `downstairsLocation` на карте;
  - [ ] размещать лестницу в последней комнате этажа;
  - [ ] показывать текущий dungeon level в UI;
  - [ ] добавить `GameWorld` с `currentFloor` и `generateFloor`;
  - [ ] генерировать новый этаж через `GameWorld.generateFloor`;
  - [ ] добавить `TakeStairsAction` и спуск по клавише `>`;
  - [ ] лечить игрока на половину `maxHp` при спуске и писать сообщение;
  - [ ] добавить `Level` component с `currentLevel`, XP, `xpGiven` и порогом следующего уровня;
  - [ ] выдавать игроку XP за смерть врагов;
  - [ ] добавить `LevelUpAction` и `LevelUpEventHandler`;
  - [ ] выбирать бонус level up: Constitution, Strength или Agility;
  - [ ] блокировать обычные действия, пока игрок не выбрал level-up бонус;
  - [ ] добавить `CharacterScreenEventHandler` по клавише `c`;
  - [ ] показывать в character screen level, XP, XP до следующего уровня, attack и defense.

### Part 12: scaling difficulty

- Оригинал: https://rogueliketutorials.com/tutorials/tcod/v2/part-12/

- Нужные методы:
  - [x] `TcodRandom.nextInt`.
- Результат:
  - [ ] добавить `maxItemsByFloor` и `maxMonstersByFloor`;
  - [ ] добавить helper для выбора максимального значения по текущему этажу;
  - [ ] передавать в `placeEntities` номер этажа вместо фиксированных лимитов;
  - [ ] убрать фиксированные `maxMonstersPerRoom` и `maxItemsPerRoom` из `GameWorld`/setup;
  - [ ] добавить weighted tables `itemChances` и `enemyChances`;
  - [ ] сделать helper weighted random selection для сущностей по этажу;
  - [ ] генерировать monsters/items через weighted tables;
  - [ ] постепенно повышать число монстров и предметов по этажам;
  - [ ] постепенно открывать новые предметы по этажам;
  - [ ] увеличивать шанс troll на глубоких этажах.

### Part 13: equipment

- Оригинал: https://rogueliketutorials.com/tutorials/tcod/v2/part-13/

- Нужные методы:
  - [x] `TcodConsole.print`
  - [x] `TcodConsole.drawFrame`
- Результат:
  - [ ] добавить `EquipmentType` для weapon/armor;
  - [ ] добавить `Equippable` component с `powerBonus`, `defenseBonus` и типом слота;
  - [ ] добавить equippable variants: Dagger, Sword, Leather Armor, Chain Mail;
  - [ ] сделать `Item` совместимым и с `Consumable`, и с `Equippable`;
  - [ ] не активировать `ItemAction`, если у item нет consumable;
  - [ ] добавить `Equipment` component со слотами weapon/armor;
  - [ ] считать `powerBonus` и `defenseBonus` из экипированных предметов;
  - [ ] добавить `itemIsEquipped`, `equipToSlot`, `unequipFromSlot` и `toggleEquip`;
  - [ ] добавить `Equipment` component всем actor factories;
  - [ ] заменить `Fighter.power/defense` на computed значения из base stat + equipment bonus;
  - [ ] обновить level-up, чтобы он повышал `basePower`/`baseDefense`;
  - [ ] добавить factories для dagger, sword, leather armor и chain mail;
  - [ ] добавить sword и chain mail в floor-based `itemChances`;
  - [ ] добавить `EquipAction`;
  - [ ] в inventory menu показывать `(E)` рядом с экипированными предметами;
  - [ ] при выборе equippable item из inventory выполнять equip/unequip;
  - [ ] при drop экипированного предмета сначала unequip;
  - [ ] выдавать игроку стартовые dagger и leather armor;
  - [ ] экипировать стартовые предметы без сообщений в message log.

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
