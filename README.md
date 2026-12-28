Проект "Портлет интерактивной карты библиотек Петроградского района"
Структура проекта.
```text
drwxrwxrwx  *     just now  📂 library_map_service/
drwxrwxrwx  *       2d ago  ├── 📂 backend FastAPI/
drwxrwxrwx  *      22h ago  │   ├── 📂 app/
-rw-rw-rw-  ?       2d ago  │   │   ├── 🐍 __init__.py
-rw-rw-rw-  M       1h ago  │   │   └── 🐍 main.py
-rw-rw-rw-  M      22h ago  │   ├── 🐳 Dockerfile
-rw-rw-rw-  M       2d ago  │   └── 📄 requirements.txt
drwxrwxrwx  *      22h ago  ├── 📂 client-extentions/
drwxrwxrwx  *       2d ago  │   ├── 📂 assets/
-rw-rw-rw-          2d ago  │   │   ├── 🎨 library-map.css
-rw-rw-rw-  M      19m ago  │   │   └── 🟨 library-map.js
drwxrwxrwx  *      49m ago  │   └── 📂 library-map/
-rw-rw-rw-  ?      22h ago  │       ├── 📄 client-extension.yaml
-rw-rw-rw-  M      22h ago  │       ├── 🌐 index.html
-rw-rw-rw-  ?      31m ago  │       └── 🌐 test-key.html
-rw-rw-rw-  M      22h ago  ├── 📄 docker-compose.yml
-rw-rw-rw-          2d ago  ├── 📖 README.md
-rw-rw-rw-  ?      23h ago  ├── 🗄️ schema.sql
-rw-rw-rw-  ?      23h ago  └── 🗄️ seed.sql
```
P.S. для такого красивого дерева использовала: 
```
pip install ltree-cli
```
```
ltree -F block -o tree.md
```

За что отвечает каждая папка/файл?

**library\_map\_service/** — корень проекта. Здесь лежат общие для всего проекта вещи: `.env` с настройками подключения и ключом, `docker-compose.yml` (обычный способ запуска), SQL-скрипты создания и наполнения БД, README. Из этой папки запускается Docker и читается `.env`.

**backend FastAPI/** — весь сервер. Отдельная папка, потому что бэкенд — самостоятельная часть: свой `requirements.txt`, свой `Dockerfile`, свой код. Внутри только он и ничего клиентского.

**backend FastAPI/app/** — Python-пакет приложения. Нужен, чтобы `uvicorn app.main:app` находил модуль `main` по имени пакета `app`, а не по пути к файлу.

**client-extentions/** — весь фронтенд и одновременно корень для Live Server. Внутри две ветки: статика виджета (`assets/`) и страницы расширения (`library-map/`). Папка названа с опечаткой — через «t»; это не мешает работе, но адрес страницы должен повторять написание буквально.

**client-extentions/assets/** — статика веб-компонента карты: стили маркеров и логика загрузки карты. Вынесена отдельно, чтобы её можно было подключать из любой страницы.

**client-extentions/library-map/** — само расширение: манифест и HTML-страницы. Здесь лежат точка входа (`index.html`) и диагностическая страница (`test-key.html`).


****init**.py**
пустой файл-маркер. Без него Python не считает папку `app` пакетом, и `uvicorn app.main:app` не запустится.

**main.py**
единственный файл бэкенда, в нём всё: чтение `.env`, подключение к PostgreSQL, два эндпоинта. `/api/config` отдаёт в браузер ключ Яндекс.Карт, `/pr_cbs_map` — список библиотек с координатами. Ключ БД и `.env` наружу не отдаются.

**requirements.txt** 
список Python-зависимостей бэкенда: FastAPI, uvicorn, psycopg (драйвер Postgres), python-dotenv, httpx. По нему ставится окружение командой `pip install -r`

**Dockerfile**
инструкция сборки контейнера бэкенда. Для запуска без docker-compose не нужен, нужен только при контейнерном запуске.

**library-map.js**
веб-компонент `<library-map>`. Он делает всё: запрашивает ключ у `/api/config`, подгружает скрипт `api-maps.yandex.ru/v3`, запрашивает данные у `/pr_cbs_map`, создаёт карту, добавляет слой подложки и слой маркеров, расставляет метки 📚. Здесь же обработка всех ошибок — именно сюда смотреть, если карта не появилась.

**library-map.css**
стили виджета. Главное в нём — размеры и шрифт для `.library-marker`: без них маркер схлопывается в ноль пикселей, и карта выглядит пустой, хотя метки на ней есть.

**test-key.html** 
диагностическая страница. Не часть продукта: в ней нет бэкенда и виджета, только ключ, скрипт Яндекса и карта. Нужна, чтобы проверить ключ и Referer в отрыве от проекта, и печатает, что именно произошло (`script.onload`, `script.onerror`, `ymaps3.ready`, «карта создана»). Из релиза её можно удалить. 
ТАМ карта Москвы дана в качестве примера.

**index.html**
рабочая страница расширения. Подключает `library-map.js`, `library-map.css` и тег `<library-map>`. Это то, что открывает пользователь.

**schema.sql** — DDL: создаёт таблицу `libraries` с колонками id, name, адресом и координатами. Выполняется один раз, до наполнения.

**seed.sql** — данные: 9 строк с библиотеками Санкт-Петербурга. Выполняется после `schema.sql`.

**README.md** — описание проекта и инструкция по запуску.

**`.env`** (в корне, в дереве не показан) — переменные окружения: `DATABASE_URL` и `YANDEX_MAPS_API_KEY`. В git не коммитится.


Есть файлы, которые добавлены в проект, но я их вообще никак не обрабатывала, так как разворачивала проект лишь локально: client-extension.yaml, docker-compose.yml. Их можно в дальнейшем доработать
**client-extension.yaml** — манифест расширения (имя, тип, точка входа, ресурсы). Нужен системе, которая ставит расширение; при локальной проверке через Live Server не используется.
**docker-compose.yml** — запуск двух контейнеров разом: Postgres и бэкенд. В тестовом режиме не используется (см. ниже), но именно он поднимает всё одной командой `docker compose up -d`


## 2. Запуск в тестовом режиме без docker-compose

Цель: развернуть Postgres одним контейнером, бэкенд запустить локально через uvicorn, фронтенд — через Live Server. Docker Desktop при этом нужен только для базы, поэтому его следует запустить.

### Шаг 1. Запустить Postgres одним контейнером

Docker Desktop должен быть запущен (`docker ps` отвечает без ошибки). Затем в корне проекта, `C:\Users\pd-fe\library_map_service`:

```
docker run -d --name library-db -e POSTGRES_USER=postgres -e POSTGRES_PASSWORD=postgres -e POSTGRES_DB=library_db -p 5432:5432 postgres:16
```

Проверить, что контейнер поднялся и порт проброшен:

```
docker ps
```

В строке контейнера должно быть `0.0.0.0:5432->5432/tcp` и статус `Up`.

### Шаг 2. Создать таблицу и загрузить данные

Схема, затем данные (PowerShell, из корня проекта):

```
Get-Content .\schema.sql -Raw | docker exec -i library-db psql -U postgres -d library_db -v ON_ERROR_STOP=1
Get-Content .\seed.sql   -Raw | docker exec -i library-db psql -U postgres -d library_db -v ON_ERROR_STOP=1
```

Если кириллица в названиях превратилась в кракозябры, повторить загрузку с явной кодировкой:

```
Get-Content .\seed.sql -Raw | docker exec -i -e PGCLIENTENCODING=UTF8 library-db psql -U postgres -d library_db
```

### Шаг 3. Убедиться, что данные в базе есть

```
docker exec -it library-db psql -U postgres -d library_db -c "SELECT count(*) FROM libraries;"
```

Должно вернуться `9`. Заодно посмотреть имена колонок — они должны совпадать с теми, что использует `SELECT` в `main.py`:

```
docker exec -it library-db psql -U postgres -d library_db -c "\d libraries"
```

### Шаг 4. Прописать `.env` в корне проекта

Файл лежит рядом с `docker-compose.yml`, без кавычек:

```
DATABASE_URL=postgresql://postgres:postgres@localhost:5432/library_db
YANDEX_MAPS_API_KEY=ваш-uuid-ключа-из-кабинета
```

Логин и пароль — те же, что в `-e POSTGRES_USER` / `-e POSTGRES_PASSWORD` на шаге 1. В кабинете Яндекса у ключа должно оставаться заполненным поле «Ограничение по HTTP Referer» (`localhost`).

### Шаг 5. Поднять бэкенд локально

Терминал 1, из папки бэкенда:

```
cd "backend FastAPI"
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
uvicorn app.main:app --reload
```

В логе должны появиться строка `[startup] YANDEX_KEY длина: 36` и сообщение о запуске на `http://127.0.0.1:8000`. Если длина 0 — `.env` не найден или лежит не в корне.

### Шаг 6. Проверить, что бэкенд отдаёт данные

Открыть в браузере по очереди:

```
http://localhost:8000/api/config
http://localhost:8000/pr_cbs_map
```

Первый адрес должен вернуть `{"yandexApiKey":"<ваш uuid>"}` — ключ латиницей, без кавычек внутри.

Второй — `{"items":[ ... ]}` с девятью объектами вида `{"id":1,"name":"...","lat":59.96,"lon":30.31}`. Числа должны быть именно числами, не `null` и не строкой с запятой. Если вместо этого пришёл `{"error":"..."}` — в тексте будет прямая причина: база не отвечает, таблица не создана, колонка названа иначе.

Это и есть проверка пункта «получаем данные».

### Шаг 7. Поднять фронтенд через Live Server

Терминал 2 (или кнопка Go Live в VS Code), корень — папка `client-extentions`:

```
cd client-extentions
```

В VS Code: правый клик по папке `client-extentions` → **Open with Live Server**. Порт по умолчанию 5500. Адрес страницы — с той же опечаткой, что в имени папки:

```
http://localhost:5500/library-map/index.html
```

Важно открывать именно по `http://localhost:5500`, а не по `file://` и не по `127.0.0.1`: в поле Referer ключа прописан `localhost`, и при другом адресе Яндекс ответит 403.

### Шаг 8. Проверить карту и метки

По порядку:

1. `http://localhost:5500/library-map/test-key.html` — должна появиться карта без меток и строки «карта создана», «window.ymaps3 = object». Если так — ключ и Referer рабочие, проблема была бы только в проекте.
2. `http://localhost:5500/library-map/index.html` — карта Санкт-Петербурга и **9 меток 📚**. Это проверка пункта «карта с отметками».

Если между шагами правились `.js` или `.css` — обновлять страницу через `Ctrl+F5`.

### Шаг 9. Диагностика, если что-то не так

* **Красный текст «Ошибка загрузки карты: ...»** — причина написана прямо в тексте; смотреть консоль бэкенда в терминале 1.
* **«Бэкенд не отдал YANDEX\_MAPS\_API\_KEY»** — шаг 4, затем перезапуск uvicorn (`--reload` не перечитывает `.env`).
* **«Данные недоступны: HTTP 500»** — вернуться к шагам 2–3, открыть `/pr_cbs_map` и прочитать поле `error`.
* **Карта есть, меток нет, ошибок нет** — в консоли браузера проверить ответ:

javascript

```javascript
fetch('http://localhost:8000/pr_cbs_map').then(r => r.json()).then(d => {
  console.log('элементов:', d.items?.length);
  console.table(d.items);
});
```

Если `items: 9`, а `lat`/`lon` числовые — дело в CSS: у `.library-marker` должны быть `font-size: 24px` и ненулевая высота, иначе эмодзи не видно.

* **403 в Network на `v3/?apikey=...`** — сверить Referer в Headers (`http://localhost:5500/`) и `apikey` в Request URL: там должен быть UUID, а не текст-заглушка.

### Остановить всё после проверки

```
Ctrl+C в терминале с uvicorn
docker stop library-db
```

Контейнер останется в системе; запустить снова — `docker start library-db`, данные в нём сохранятся.






