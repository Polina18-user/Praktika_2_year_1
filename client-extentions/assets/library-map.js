const API_BASE = 'http://localhost:8000';

class LibraryMap extends HTMLElement {
  connectedCallback() {
    this.innerHTML = `<div class="map-container" style="width: 100%; height: 500px; background: #eee;">Загрузка карты...</div>`;
    this._container = this.querySelector('.map-container');
    this._initMap();
  }

    async _initMap() {
    try {
      // 1. Ключ Яндекса с бэкенда
      const configResponse = await fetch(`${API_BASE}/api/config`);
      if (!configResponse.ok) throw new Error(`Конфиг недоступен: HTTP ${configResponse.status}`);
      const config = await configResponse.json();
      const apiKey = config.yandexApiKey;
      if (!apiKey) throw new Error('Бэкенд не отдал YANDEX_MAPS_API_KEY — проверьте .env');

      // 2. Скрипт Яндекс.Карт
      await this._loadYmapsScript(apiKey);

      // 3. Данные библиотек
      const dataResponse = await fetch(`${API_BASE}/pr_cbs_map`);
      if (!dataResponse.ok) throw new Error(`Данные недоступны: HTTP ${dataResponse.status}`);
      const data = await dataResponse.json();
      const items = data.items ?? [];

      // 4. Импортируем пакет со стандартным маркером
      //    (он не входит в основной модуль и подгружается отдельно)
      const { YMapDefaultMarker } = await ymaps3.import('@yandex/ymaps3-markers@0.0.1');

      const { YMap, YMapDefaultSchemeLayer, YMapDefaultFeaturesLayer } = ymaps3;

      this._container.innerHTML = '';

      const map = new YMap(this._container, {
        location: { center: [30.3141, 59.9634], zoom: 13 },
        zoomRange: { min: 12, max: 15 },
        behaviors: ['drag', 'scrollZoom']
      });
      map.addChild(new YMapDefaultSchemeLayer());
      map.addChild(new YMapDefaultFeaturesLayer());

      // 5. Маркеры
      items.forEach(lib => {
        const lat = Number(lib.lat);
        const lon = Number(lib.lon);
        if (!Number.isFinite(lat) || !Number.isFinite(lon)) return;

        map.addChild(new YMapDefaultMarker({
          coordinates: [lon, lat],
          title: lib.name ?? '',
          subtitle: lib.address ?? '',
          color: 'green',
          size: 'normal'
        }));
      });

      this._map = map;
    }
    catch (error) {
      this._container.innerHTML = `<p style="color:red; padding: 20px;">Ошибка загрузки карты: ${error.message}</p>`;
      console.error(error);
    }
  }
  
  _loadYmapsScript(apiKey) {
    return new Promise((resolve, reject) => {
      if (window.ymaps3) {
        ymaps3.ready.then(resolve).catch(reject);
        return;
      }

      const script = document.createElement('script');
      script.src = `https://api-maps.yandex.ru/v3/?apikey=${encodeURIComponent(apiKey)}&lang=ru_RU`;
      script.onload = () => ymaps3.ready.then(resolve).catch(reject);
      script.onerror = () => reject(new Error('Не удалось загрузить скрипт Яндекс.Карт (проверьте ключ и интернет)'));

      // Страховка: если через 15 секунд ничего не произошло — не зависаем
      const timer = setTimeout(() => reject(new Error('Яндекс.Карты не ответили за 15 секунд')), 15000);
      const done = fn => arg => { clearTimeout(timer); fn(arg); };
      script.onload = done(script.onload);
      script.onerror = done(script.onerror);

      document.head.appendChild(script);
    });
  }
}

// Регистрируем элемент только один раз
if (!customElements.get('library-map')) {
  customElements.define('library-map', LibraryMap);
}