class LibraryMap extends HTMLElement {
  connectedCallback() {
    this.innerHTML = `<div class="map-container" style="width: 100%; height: 500px; background: #eee;">Загрузка карты...</div>`;
    this._container = this.querySelector('.map-container');
    this._initMap();
  }

  async _initMap() {
    try {
      // 1. Спрашиваем ключ у вашего Python-бэкенда
      const configResponse = await fetch('http://localhost:8000/api/config');
      const config = await configResponse.json();
      const apiKey = config.yandexApiKey;

      // 2. Загружаем Яндекс.Карты с этим ключом
      await this._loadYmapsScript(apiKey);
      
      // 3. Загружаем библиотеки из БД
      const dataResponse = await fetch('http://localhost:8000/library_map_service');
      const data = await dataResponse.json();

      // Достаем нужные компоненты из загруженного API Яндекса
      const { YMap, YMapDefaultSchemeLayer, YMapMarker } = ymaps3;
      // -------------------------------

      // Рисуем карту
      const map = new YMap(this._container, {
        // Меняем центр на Петроградский район (СПб) [долгота, широта]
        location: { center: [30.3141, 59.9634], zoom: 13 }, 
        
        // Ограничиваем зум, чтобы пользователи не "улетели" далеко от района.
        // Зум 13-14 отлично подходит для показа одного района города.
        zoomRange: { min: 12, max: 15 }, 
        behaviors: ['drag']
      });
      map.addChild(new YMapDefaultSchemeLayer());

      // 4. Добавляем маркеры
      data.items.forEach(lib => {
        if (!lib.lat || !lib.lon) return;
        
        const markerEl = document.createElement('div');
        // Присваиваем класс из нашего CSS
        markerEl.className = 'library-marker'; 
        // Можно вставить иконку книжки или просто первую букву библиотеки
        markerEl.innerHTML = `📚`; 
        markerEl.title = lib.name;

        map.addChild(new YMapMarker({ coordinates: [lib.lon, lib.lat] }, markerEl));
      });

      this._container.innerHTML = ''; // Очищаем текст "Загрузка..."
      this._container.appendChild(map.element); // Вставляем карту (в API 3.0 нужно так)

    } catch (error) {
      this._container.innerHTML = `<p style="color:red; padding: 20px;">Ошибка загрузки карты: ${error.message}</p>`;
      console.error(error);
    }
  }

  _loadYmapsScript(apiKey) {
    return new Promise((resolve) => {
      if (window.ymaps3) return resolve();
      const script = document.createElement('script');
      // Здесь подставляется переменная apiKey
      script.src = `https://api-maps.yandex.ru/v3/?apikey=${apiKey}&lang=ru_RU`;
      script.onload = () => ymaps3.ready.then(resolve);
      document.head.appendChild(script);
    });
  }
} // <--- ВОТ ЗДЕСЬ не хватало закрывающей скобки для класса LibraryMap

// Регистрируем наш элемент
customElements.define('library-map', LibraryMap);