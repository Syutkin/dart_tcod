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
- [ ] `TcodMap.create(width, height)`
- [ ] `TcodMap.setProperties(x, y, {isTransparent, isWalkable})`
- [ ] `TcodMap.computeFov(originX, originY, {radius, lightWalls, algorithm})`
- [ ] `TcodMap.isInFov(x, y)`
- [ ] `TcodPath.createFromMap(map, {diagonalCost})`
- [ ] `TcodPath.compute(originX, originY, destinationX, destinationY)`
- [ ] `TcodPath.walk()`
- [ ] `TcodPath.isEmpty`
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
  - [ ] `TcodRandom.nextInt`
- Результат:
  - [ ] генерировать комнаты и коридоры;
  - [ ] размещать игрока и сущности;
  - [ ] получить новый dungeon на старте игры.

### Part 4: field of view

- Оригинал: https://rogueliketutorials.com/tutorials/tcod/v2/part-4/

- Нужные методы:
  - [ ] `TcodMap.create`
  - [ ] `TcodMap.setProperties`
  - [ ] `TcodMap.computeFov`
  - [ ] `TcodMap.isInFov`
- Результат:
  - [ ] пересчитывать видимость от игрока;
  - [ ] скрывать невидимые сущности;
  - [ ] различать `visible` и `explored` tiles.

### Part 5: враги, bump, очередность ходов

- Оригинал: https://rogueliketutorials.com/tutorials/tcod/v2/part-5/

- Нужные методы:
  - API предыдущих частей.
- Результат:
  - [ ] враги размещаются на карте;
  - [ ] bump в занятую клетку запускает атаку, а не движение;
  - [ ] после хода игрока выполняются ходы врагов.

### Part 6: бой, смерть, AI, pathfinding

- Оригинал: https://rogueliketutorials.com/tutorials/tcod/v2/part-6/

- Нужные методы:
  - [ ] `TcodPath.createFromMap`
  - [ ] `TcodPath.compute`
  - [ ] `TcodPath.walk`
  - [ ] `TcodPath.isEmpty`
- Результат:
  - [ ] враги умеют идти к игроку;
  - [ ] melee наносит урон;
  - [ ] сущности умирают и меняют состояние;
  - [ ] появляется базовый `message log`.

### Part 7: интерфейс

- Оригинал: https://rogueliketutorials.com/tutorials/tcod/v2/part-7/

- Нужные методы:
  - [x] `TcodConsole.print`
  - [x] `TcodConsole.printRect`
  - [x] `TcodConsole.getHeightRect`
  - [x] `TcodConsole.drawRect`
  - [x] `TcodConsole.drawFrame`
- Результат:
  - [ ] полоска HP;
  - [ ] область сообщений;
  - [ ] подписи под курсором мыши;
  - [ ] простые UI-панели без ручной посимвольной отрисовки.

### Part 8: предметы и инвентарь

- Оригинал: https://rogueliketutorials.com/tutorials/tcod/v2/part-8/

- Нужные методы:
  - [x] `TcodConsole.print`
  - [x] `TcodConsole.drawFrame`
  - [x] события клавиатуры.
- Результат:
  - [ ] подбирать предметы;
  - [ ] открывать inventory screen;
  - [ ] использовать и выбрасывать предметы.

### Part 9: target selection и ranged items

- Оригинал: https://rogueliketutorials.com/tutorials/tcod/v2/part-9/

- Нужные методы:
  - [x] mouse events;
  - [x] `TcodConsole.drawFrame`;
  - [ ] `TcodMap.isInFov`.
- Результат:
  - [ ] выбрать цель мышью;
  - [ ] поддержать `single-target` и `area targeting`;
  - [ ] запретить применение в невидимую область.

### Part 10: save/load

- Оригинал: https://rogueliketutorials.com/tutorials/tcod/v2/part-10/

- Нужные методы:
  - прямых `tcod`-методов не требуется сверх уже имеющихся.
- Результат:
  - [ ] сохранить сериализуемое состояние игры;
  - [ ] загрузить его обратно;
  - [ ] иметь main menu с `new game` / `continue`.

### Part 11: этажи и progression

- Оригинал: https://rogueliketutorials.com/tutorials/tcod/v2/part-11/

- Нужные методы:
  - [ ] `TcodRandom.nextInt`;
  - [x] text/frame helpers.
- Результат:
  - [ ] лестница на следующий этаж;
  - [ ] реген/награда за спуск;
  - [ ] XP и level up;
  - [ ] `character screen`.

### Part 12: scaling difficulty

- Оригинал: https://rogueliketutorials.com/tutorials/tcod/v2/part-12/

- Нужные методы:
  - [ ] `TcodRandom.nextInt`
- Результат:
  - [ ] рост числа и силы монстров по этажам;
  - [ ] рост качества/числа предметов;
  - [ ] `floor-based tables` для генерации.

### Part 13: equipment

- Оригинал: https://rogueliketutorials.com/tutorials/tcod/v2/part-13/

- Нужные методы:
  - [x] `TcodConsole.print`
  - [x] `TcodConsole.drawFrame`
- Результат:
  - [ ] слоты оружия и брони;
  - [ ] `equip`/`unequip`;
  - [ ] бонусы к силе и защите;
  - [ ] отображение экипировки в UI.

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
