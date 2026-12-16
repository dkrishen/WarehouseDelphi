# 2. Архитектура и структура проекта

Проект построен по многослойной архитектуре с однонаправленной зависимостью: **Frames (UI) → Services → Repositories / Validators / Mappers → Database**.

## Структура каталогов

```text
Warehouse/
├── Project/
│   └── Warehouse.dpr                   # Точка входа, конфигурация БД и запуск приложения
└── Source/
    ├── Core/                           # Слой бизнес-логики и моделей представления
    │   ├── Constants/
    │   │   ├── uMessages.pas           # Централизованные строковые константы (resourcestring)
    │   │   └── uStockConstants.pas     # Константы типов складских операций (DELIVERY, MOVEMENT, DISPATCH)
    │   ├── Mappers/
    │   │   ├── uGoodMapper.pas         # Преобразование TGoodEntity / DTO <-> TGoodItem
    │   │   ├── uWarehouseMapper.pas    # Преобразование TWarehouseEntity <-> TWarehouseItem
    │   │   ├── uPlaceMapper.pas        # Преобразование TPlaceEntity <-> TPlaceItem
    │   │   ├── uMovementMapper.pas     # Преобразование TStockAllocationRow -> TStockAllocationItem
    │   │   └── uStockMovementMapper.pas# Преобразование DTO журнала и среза остатков в Item-модели
    │   ├── Models/
    │   │   ├── uGoodItem.pas           # Модель товара для TGrid (включает расчет TotalCost)
    │   │   ├── uGoodLocationItem.pas   # Модель остатков товара по местам хранения и партиям
    │   │   ├── uWarehouseItem.pas      # Модель склада для TGrid
    │   │   ├── uPlaceItem.pas          # Модель места хранения для TGrid
    │   │   ├── uDeliveryModels.pas     # Модели ручного распределения поставки
    │   │   ├── uMovementModels.pas     # Модели доступных остатков для перемещения
    │   │   ├── uDispatchModels.pas     # Модели фильтрации партий и ручной отгрузки
    │   │   ├── uStockMovementItem.pas  # Модель строки журнала операций для TGrid
    │   │   └── uStockSnapshotItem.pas  # Модель строки среза остатков на дату (включает TotalCost)
    │   ├── Services/
    │   │   ├── uNavigation.pas         # Менеджер стековой навигации между фреймами (Nav)
    │   │   ├── uGoodsService.pas       # Бизнес-логика товаров и их размещения
    │   │   ├── uWarehousesService.pas  # Бизнес-логика складов
    │   │   ├── uPlacesService.pas      # Бизнес-логика мест хранения и контроль вместимости
    │   │   ├── uDeliveryService.pas    # Бизнес-логика поставок и транзакционное логирование
    │   │   ├── uMovementService.pas    # Бизнес-логика перемещения товаров между местами/складами
    │   │   ├── uDispatchService.pas    # Бизнес-логика отгрузки товаров (FIFO и ручной режимы)
    │   │   └── uStockMovementsService.pas # Логирование движений, история и Event Sourcing срезы
    │   └── Validators/
    │       ├── uBaseValidator.pas      # Базовый generic-валидатор (проверка Id)
    │       ├── uGoodValidator.pas      # Правила валидации товаров
    │       ├── uWarehouseValidator.pas # Правила валидации складов и их лимитов
    │       ├── uPlaceValidator.pas     # Правила валидации мест хранения и их лимитов
    │       ├── uDeliveryValidator.pas  # Правила валидации параметров поставки
    │       ├── uMovementValidator.pas  # Правила валидации перемещения и проверки вместимости
    │       └── uDispatchValidator.pas  # Правила валидации отгрузки и проверки наличия остатков
    ├── Data/                           # Слой доступа к данным
    │   ├── Dtos/
    │   │   ├── uGoodStockDto.pas       # DTO агрегированных остатков товара
    │   │   ├── uGoodLocationDto.pas    # DTO размещения товара по складам/местам/партиям
    │   │   ├── uMovementDto.pas        # DTO текущих размещений по партиям для перемещения
    │   │   ├── uDispatchDto.pas        # DTO остатков с датой партии для сортировки FIFO
    │   │   ├── uStockMovementDto.pas   # DTO записи истории операций с JOIN-полями
    │   │   └── uStockSnapshotDto.pas   # DTO реконструкции остатков из StockMovements
    │   ├── Entities/
    │   │   ├── uBaseEntity.pas         # Базовый класс сущности БД (Id)
    │   │   ├── uGoodEntity.pas       # Сущность таблицы Goods
    │   │   ├── uWarehouseEntity.pas  # Сущность таблицы Warehouses
    │   │   ├── uPlaceEntity.pas      # Сущность таблицы Places
    │   │   ├── uBatchEntity.pas      # Сущность таблицы Batches
    │   │   ├── uBatchAllocationEntity.pas # Сущность таблицы BatchAllocations
    │   │   └── uStockMovementEntity.pas# Сущность таблицы журнала StockMovements
    │   ├── Repositories/
    │   │   ├── uBaseRepository.pas     # Базовый generic-репозиторий (GetAll, GetById, Delete)
    │   │   ├── uGoodsRepository.pas    # Запросы к таблице Goods и агрегация остатков
    │   │   ├── uWarehousesRepository.pas # Запросы к таблице Warehouses и проверка занятости
    │   │   ├── uPlacesRepository.pas   # Запросы к таблице Places и подсчет занятости
    │   │   ├── uDeliveryRepository.pas # Сохранение партии и её распределений по местам
    │   │   ├── uMovementRepository.pas # Перевод остатков между записями BatchAllocations
    │   │   ├── uDispatchRepository.pas # Выборка остатков по FIFO и списание с мест
    │   │   └── uStockMovementsRepository.pas # Запись, чтение истории и Event Sourcing агрегация
    │   ├── uDbConnection.pas           # Фабрика подключений и менеджер транзакций (TDbManager)
    │   └── uDbInitializer.pas          # Создание таблиц и индексов при запуске
    ├── Forms/
    │   └── Main/
    │       └── uMain.pas               # Главная форма-контейнер приложения
    └── Frames/                         # Слой пользовательского интерфейса (FMX Frames)
        ├── Base/
        │   └── uBaseFrame.pas          # Базовый класс фрейма с хуками OnEnter / OnResume
        ├── Goods/
        │   ├── uGoods.pas              # Экран списка товаров и управления ими
        │   └── uGoodLocations.pas    # Экран просмотра мест хранения конкретного товара
        ├── Warehouses/
        │   └── uWarehouses.pas         # Экран списка складов и управления ими
        ├── Places/
        │   └── uPlaces.pas             # Экран мест хранения внутри выбранного склада
        ├── Delivery/
        │   └── uDelivery.pas           # Экран оформления поставки (партии)
        ├── Movement/
        │   └── uMovement.pas           # Экран перемещения товаров между местами и складами
        ├── Dispatch/
        │   └── uDispatch.pas           # Экран отгрузки товаров (FIFO и ручное списание)
        └── History/
            ├── uHistory.pas            # Экран хронологического журнала операций
            └── uStockSnapshot.pas      # Экран сводного отчета остатков на дату и время
```

## Ключевые архитектурные решения
* **Разделение Entity и Item:** классы `*Entity` описывают таблицы БД, структуры `*Row` (DTO) отражают результаты агрегирующих `JOIN`-запросов, а структуры `*Item` (`record`) используются в UI-таблицах (`TGrid`). Преобразование выполняется через `*Mapper`.
* **Сервисные транзакции (`TDbManager.ExecuteInTransaction`):** управление транзакциями вынесено на уровень сервисов с помощью `threadvar`-соединения. Это позволяет объединять операции разных репозиториев (изменение остатков в `BatchAllocations` и запись событий в `TStockMovementsService`) в одну атомарную транзакцию без утечки объектов FireDAC в слой бизнес-логики.
* **Event Sourcing и журналирование событий:** каждое изменение остатков (`DELIVERY`, `MOVEMENT`, `DISPATCH`) фиксируется на уровне сервисов в таблице `StockMovements` с типом операции, знаковой дельтой количества (`DeltaAmount`) и точной временной меткой (`yyyy-mm-dd hh:nn:ss.zzz`). Сводный отчет на дату (`uStockSnapshot`) не использует текущие остатки из `BatchAllocations`, а полностью реконструирует состояние складов путем суммирования событий `SUM(DeltaAmount)` до выбранного момента времени.
* **Generic-репозиторий (`TBaseRepository<T>`):** инкапсулирует работу с соединениями (с учетом активной транзакции), выполнение параметризованных запросов и базовые операции `GetAll`, `GetById`, `Delete`.
* **Выделенная валидация (`*Validator`):** бизнес-правила и проверки целостности вынесены в отдельные классы валидаторов и вызываются на уровне сервисов.
* **Стековая навигация (`Nav`):** переходы между экранами выполняются через `Nav.Push(FrameClass, Params)` и возврат через `Nav.Pop` с автоматическим обновлением данных в `OnResume`.
