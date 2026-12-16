# 2. Архитектура и структура проекта

Проект построен по многослойной архитектуре с однонаправленной зависимостью: **Frames (UI) → Services → Repositories / Validators / Mappers → Database**.

## Структура каталогов

```text
Warehouse/
├── Project/
│   └── Warehouse.dpr                 # Точка входа, конфигурация БД и запуск приложения
└── Source/
    ├── Core/                         # Слой бизнес-логики и моделей представления
    │   ├── Constants/
    │   │   └── uMessages.pas         # Централизованные строковые константы (resourcestring)
    │   ├── Mappers/
    │   │   ├── uGoodMapper.pas       # Преобразование TGoodEntity / DTO <-> TGoodItem
    │   │   ├── uWarehouseMapper.pas  # Преобразование TWarehouseEntity <-> TWarehouseItem
    │   │   └── uPlaceMapper.pas      # Преобразование TPlaceEntity <-> TPlaceItem
    │   ├── Models/
    │   │   ├── uGoodItem.pas         # Модель товара для TGrid (включает вычисление TotalCost)
    │   │   ├── uGoodLocationItem.pas # Модель остатков товара по местам хранения
    │   │   ├── uWarehouseItem.pas    # Модель склада для TGrid
    │   │   ├── uPlaceItem.pas        # Модель места хранения для TGrid
    │   │   └── uDeliveryModels.pas   # Модели ручного распределения поставки
    │   ├── Services/
    │   │   ├── uNavigation.pas       # Менеджер стековой навигации между фреймами (Nav)
    │   │   ├── uGoodsService.pas     # Бизнес-логика товаров и их размещения
    │   │   ├── uWarehousesService.pas# Бизнес-логика складов
    │   │   ├── uPlacesService.pas    # Бизнес-логика мест хранения и контроль вместимости
    │   │   └── uDeliveryService.pas  # Бизнес-логика создания поставок (авто и ручной режимы)
    │   └── Validators/
    │       ├── uBaseValidator.pas    # Базовый generic-валидатор (проверка Id)
    │       ├── uGoodValidator.pas    # Правила валидации товаров
    │       ├── uWarehouseValidator.pas # Правила валидации складов и их лимитов
    │       ├── uPlaceValidator.pas   # Правила валидации мест хранения и их лимитов
    │       └── uDeliveryValidator.pas# Правила валидации параметров поставки
    ├── Data/                         # Слой доступа к данным
    │   ├── Dtos/
    │   │   ├── uGoodStockDto.pas     # DTO агрегированных остатков товара
    │   │   └── uGoodLocationDto.pas  # DTO размещения товара по складам/местам/партиям
    │   ├── Entities/
    │   │   ├── uBaseEntity.pas       # Базовый класс сущности БД (Id)
    │   │   ├── uGoodEntity.pas       # Сущность таблицы Goods
    │   │   ├── uWarehouseEntity.pas  # Сущность таблицы Warehouses
    │   │   ├── uPlaceEntity.pas      # Сущность таблицы Places
    │   │   ├── uBatchEntity.pas      # Сущность таблицы Batches
    │   │   └── uBatchAllocationEntity.pas # Сущность таблицы BatchAllocations
    │   ├── Repositories/
    │   │   ├── uBaseRepository.pas   # Базовый generic-репозиторий (GetAll, GetById, Delete)
    │   │   ├── uGoodsRepository.pas  # Запросы к таблице Goods и агрегация остатков
    │   │   ├── uWarehousesRepository.pas # Запросы к таблице Warehouses
    │   │   ├── uPlacesRepository.pas # Запросы к таблице Places и подсчет занятости
    │   │   └── uDeliveryRepository.pas # Транзакционное создание партии и распределений
    │   ├── uDbConnection.pas         # Фабрика подключений TFDConnection к SQLite
    │   └── uDbInitializer.pas        # Создание таблиц при запуске
    ├── Forms/
    │   └── Main/
    │       └── uMain.pas             # Главная форма-контейнер приложения
    └── Frames/                       # Слой пользовательского интерфейса (FMX Frames)
        ├── Base/
        │   └── uBaseFrame.pas        # Базовый класс фрейма с хуками OnEnter / OnResume
        ├── Goods/
        │   ├── uGoods.pas            # Экран списка товаров и управления ими
        │   └── uGoodLocations.pas    # Экран просмотра мест хранения конкретного товара
        ├── Warehouses/
        │   └── uWarehouses.pas       # Экран списка складов и управления ими
        ├── Places/
        │   └── uPlaces.pas           # Экран мест хранения внутри выбранного склада
        └── Delivery/
            └── uDelivery.pas         # Экран оформления поставки (партии)
```

## Ключевые архитектурные решения
* **Разделение Entity и Item:** классы `*Entity` описывают таблицы БД, а структуры `*Item` (`record`) используются в UI-таблицах (`TGrid`). Преобразование выполняется через `*Mapper`.
* **Generic-репозиторий (`TBaseRepository<T>`):** инкапсулирует открытие соединений, выполнение параметризованных запросов (`ExecuteCommand`, `ExecuteInsert`, `ExecuteQueryList`) и базовые операции `GetAll`, `GetById`, `Delete`.
* **Выделенная валидация (`*Validator`):** бизнес-правила и проверки целостности вынесены из сущностей и UI в отдельные классы валидаторов и вызываются на уровне сервисов.
* **Стековая навигация (`Nav`):** переходы между экранами выполняются через `Nav.Push(FrameClass, Params)` и возврат через `Nav.Pop` с автоматическим обновлением данных в `OnResume`.
* **Централизация сообщений (`uMessages.pas`):** все тексты ошибок и уведомлений вынесены в блок `resourcestring`.
