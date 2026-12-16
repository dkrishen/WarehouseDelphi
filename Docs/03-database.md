# 3. Схема базы данных

База данных SQLite состоит из 6 таблиц. Поддержка внешних ключей (`PRAGMA foreign_keys = ON`) активируется при каждом подключении.

## Таблицы

### 1. `Goods` (Номенклатура товаров)

| Поле | Тип | Ограничения | Описание |
| :--- | :--- | :--- | :--- |
| `Id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` | Уникальный идентификатор товара |
| `Name` | `TEXT` | `NOT NULL` | Наименование товара |
| `Cost` | `REAL` | `NOT NULL DEFAULT 0` | Стоимость за единицу товара |

### 2. `Warehouses` (Склады)

| Поле | Тип | Ограничения | Описание |
| :--- | :--- | :--- | :--- |
| `Id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` | Уникальный идентификатор склада |
| `Name` | `TEXT` | `NOT NULL` | Наименование склада |
| `Capacity` | `INTEGER` | `NOT NULL DEFAULT 0` | Максимальная вместимость склада (в ед.) |

### 3. `Places` (Места хранения внутри склада)

| Поле | Тип | Ограничения | Описание |
| :--- | :--- | :--- | :--- |
| `Id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` | Уникальный идентификатор места |
| `WarehouseId` | `INTEGER` | `NOT NULL`, `FK -> Warehouses(Id) ON DELETE CASCADE` | Ссылка на родительский склад |
| `Name` | `TEXT` | `NOT NULL` | Название ячейки / зоны / полки |
| `Capacity` | `INTEGER` | `NOT NULL DEFAULT 0` | Максимальная вместимость места (в ед.) |

### 4. `Batches` (Партии поставок — паттерн Flyweight)
Хранит общие метаданные партии без дублирования информации при распределении товара по разным местам хранения.

| Поле | Тип | Ограничения | Описание |
| :--- | :--- | :--- | :--- |
| `Id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` | Уникальный идентификатор партии |
| `BatchNumber` | `TEXT` | `NOT NULL` | Уникальный номер партии (`BATCH-YYYYMMDD-HHNNSS-ZZZ`) |
| `GoodId` | `INTEGER` | `NOT NULL`, `FK -> Goods(Id) ON DELETE RESTRICT` | Ссылка на товар в партии |
| `InitialAmount` | `INTEGER` | `NOT NULL` | Исходное количество товара при поступлении |
| `CreatedAt` | `TEXT` | `NOT NULL` | Дата и время создания партии (`yyyy-mm-dd hh:nn:ss.zzz`) |

### 5. `BatchAllocations` (Размещение партий по местам хранения)
Связывает партии с конкретными местами хранения. В одном месте (`Place`) могут одновременно храниться разные товары или одинаковые товары из разных партий.

| Поле | Тип | Ограничения | Описание |
| :--- | :--- | :--- | :--- |
| `Id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` | Уникальный идентификатор записи размещения |
| `BatchId` | `INTEGER` | `NOT NULL`, `FK -> Batches(Id) ON DELETE CASCADE` | Ссылка на партию |
| `PlaceId` | `INTEGER` | `NOT NULL`, `FK -> Places(Id) ON DELETE RESTRICT` | Ссылка на место хранения |
| `Amount` | `INTEGER` | `NOT NULL DEFAULT 0` | Текущий остаток товара данной партии на данном месте |

### 6. `StockMovements` (Журнал складских операций)
Хранит хронологическую историю всех изменений остатков по партиям и местам хранения для аудита и восстановления состояния системы на любую дату и время.

| Поле | Тип | Ограничения | Описание |
| :--- | :--- | :--- | :--- |
| `Id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` | Уникальный идентификатор записи лога |
| `OperationType` | `TEXT` | `NOT NULL` | Тип операции (`DELIVERY`, `MOVEMENT`, `DISPATCH`) |
| `BatchId` | `INTEGER` | `NOT NULL`, `FK -> Batches(Id) ON DELETE RESTRICT` | Ссылка на партию |
| `GoodId` | `INTEGER` | `NOT NULL`, `FK -> Goods(Id) ON DELETE RESTRICT` | Ссылка на товар |
| `PlaceId` | `INTEGER` | `NOT NULL`, `FK -> Places(Id) ON DELETE RESTRICT` | Ссылка на место хранения |
| `DeltaAmount` | `INTEGER` | `NOT NULL` | Изменение количества (`+` приход, `-` расход) |
| `CreatedAt` | `TEXT` | `NOT NULL` | Точная дата и время операции (`yyyy-mm-dd hh:nn:ss.zzz`) |
| `Note` | `TEXT` | `NULL` | Дополнительный комментарий (например, номер партии) |

**Индексы:**
* `IDX_StockMovements_CreatedAt` по полю `StockMovements(CreatedAt)` для ускорения хронологических выборок и срезов на дату.
