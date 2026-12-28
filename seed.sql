-- ============================================================
-- Заполнение БД ЦБС Петроградского района (9 библиотек)
-- Координаты получены геокодированием и проверены визуально.
-- ============================================================

BEGIN;

INSERT INTO libraries (name, sigla_suffix, address, latitude, longitude, email)
VALUES
    ('ЦРБ им. А. С. Пушкина', 'C',
     'Большой пр. П.С., д. 73/36', 59.964944, 30.311071, 'petr-crb@mail.ru'),
    ('Библиотека на Карповке', 'L',
     'наб. р. Карповки, д. 28', 59.969443, 30.302429, 'bibllav@yandex.ru'),
    ('Библиотека Кировских островов', 'KO',
     'Кемская ул., д. 8/3', 59.973577, 30.260882, 'krest.bibl@mail.ru'),
    ('Библиотека им. В. И. Ленина', 'VIL',
     'ул. Воскова, д. 2', 59.957534, 30.302950, 'liblenina-reader@mail.ru'),
    ('Библиотека книжных героев', 'BKG',
     'ул. Ленина, д. 20', 59.962174, 30.303912, 'bkg_book@mail.ru'),
    ('Юношеская библиотека им. А. П. Гайдара', 'G',
     'Большой пр. П.С., д. 18А, 4 этаж', 59.955399, 30.294758, 'gaidara-spb@mail.ru'),
    ('2-я детская библиотека', 'D2',
     'Татарский пер., д. 1', 59.953209, 30.305843, '2child.library@mail.ru'),
    ('3-я районная библиотека', '2',
     'Троицкая пл. П.С., д. 1', 59.952921, 30.327852, 'troickaya1@mail.ru'),
    ('ЦРДБ: отдел для подростков и молодёжи', 'D',
     'Большой пр. П.С., д. 65, 2 этаж', 59.963773, 30.309257, 'petr-crdb@mail.ru');

INSERT INTO phones (library_id, phone_number, display_order)
SELECT l.id, p.phone_number, p.display_order
FROM (VALUES
    ('C', '8 (812) 346-26-07', 1),
    ('C', '8 (812) 417-34-25', 2),
    ('L', '8 (812) 346-09-17', 1),
    ('L', '8 (911) 989-45-87', 2),
    ('KO', '8 (812) 235-01-63', 1),
    ('KO', '8 (911) 989-43-28', 2),
    ('VIL', '8 (812) 232-40-62', 1),
    ('VIL', '8 (911) 989-45-28', 2),
    ('BKG', '8 (812) 246-77-78', 1),
    ('BKG', '8 (812) 246-77-79', 2),
    ('BKG', '8 (911) 989-42-56', 3),
    ('G', '8 (812) 235-35-96', 1),
    ('G', '8 (911) 989-36-20', 2),
    ('D2', '8 (812) 232-21-64', 1),
    ('D2', '8 (981) 745-12-07', 2),
    ('2', '8 (812) 232-58-36', 1),
    ('2', '8 (911) 989-35-91', 2),
    ('D', '8 (812) 232-41-29', 1),
    ('D', '8 (911) 989-45-20', 2)
) AS p(sigla_suffix, phone_number, display_order)
JOIN libraries l ON l.sigla_suffix = p.sigla_suffix;

INSERT INTO social_links (library_id, platform, display_name, url)
SELECT l.id, s.platform, s.display_name, s.url
FROM (VALUES
    ('C', 'vk', 'crbpushkina', 'https://vk.com/crbpushkina'),
    ('C', 'max', 'Центральная районная библиотека Пушкина',
     'https://max.ru/u/f9LHodD0cOIKIvb-TYZKFhBxogvYK-H1Y2lZsdN4U0EhEAD_SbpDRjF9AjM'),
    ('L', 'vk', 'libkarpovka', 'http://vk.com/libkarpovka'),
    ('L', 'max', 'Библиотека на Карповке',
     'https://max.ru/u/f9LHodD0cOKqS2WKO-_Shg7nKMeZVDSKnyG5gOXUOy_VIhPRulMnNAVLzk0'),
    ('KO', 'vk', 'islandlib', 'https://vk.com/islandlib'),
    ('KO', 'max', 'Библиотека Кировских островов',
     'https://max.ru/u/f9LHodD0cOIMqq_bcUxN5wTjmHtYce3o3XNevW-tSfEH9rBUGwVF1fdlGM4'),
    ('VIL', 'vk', 'liblenina', 'http://vk.com/liblenina'),
    ('VIL', 'max', 'Библиотека Ленина',
     'https://max.ru/u/f9LHodD0cOKqS2WKO-_Shg7nKMeZVDSKnyG5gOXUOy_VIhPRulMnNAVLzk0'),
    ('BKG', 'vk', 'crdbpetr', 'http://vk.com/crdbpetr'),
    ('BKG', 'max', 'bkg_books',
     'https://max.ru/u/f9LHodD0cOKiCQVS5SQIxUBJDV8Ogynq4qo0t4VLtMekUV-y6FApTqIXqao'),
    ('G', 'vk', 'gaidaralib', 'https://vk.com/gaidaralib'),
    ('G', 'max', 'Юношеская библиотека имени Аркадия Гайдара',
     'https://max.ru/u/f9LHodD0cOJ4pgJE4RTi7D4fUMwRTbQlZkuLZh0_nogcOOckS7cejPd3B6c'),
    ('D2', 'vk', 'izigorod', 'https://vk.com/izigorod'),
    ('D2', 'max', 'Библиотека на Кронверкском',
     'https://max.ru/u/f9LHodD0cOLKf6LvD4P_we-qvpvW-C8FIIuCHkqDQ1CsV_fGltQEz40ZH2g'),
    ('2', 'vk', 'troick_lib', 'https://vk.com/troick_lib'),
    ('2', 'max', 'Библиотека на Троицкой',
     'https://max.ru/u/f9LHodD0cOK2eyFrhuL8olFv_xft6ZEzGRhPImb5ZiibtxiS1ImbzBXrGdE'),
    ('D', 'vk', 'crdbyouth', 'https://vk.com/crdbyouth'),
    ('D', 'max', 'ЦРДБ Большой проспект',
     'https://max.ru/u/f9LHodD0cOKwIyb8bJ27jTtWu-j89ULzLyP0yDXS8Pg08NuNVWhnl1J1y-A')
) AS s(sigla_suffix, platform, display_name, url)
JOIN libraries l ON l.sigla_suffix = s.sigla_suffix;

INSERT INTO weekly_schedule (library_id, weekday_from, weekday_to, opens_at, closes_at)
SELECT l.id, w.weekday_from, w.weekday_to, w.opens_at::TIME, w.closes_at::TIME
FROM (VALUES
    ('C', 1, 6, '11:00', '19:00'),
    ('L', 1, 7, '10:00', '20:00'),
    ('KO', 2, 6, '11:00', '19:00'),
    ('KO', 7, 7, '12:00', '20:00'),
    ('VIL', 1, 7, '09:00', '21:00'),
    ('BKG', 1, 7, '10:00', '20:00'),
    ('G', 1, 5, '12:00', '20:00'),
    ('G', 6, 6, '11:00', '19:00'),
    ('D2', 1, 5, '10:00', '20:00'),
    ('D2', 6, 7, '11:00', '19:00'),
    ('2', 1, 4, '11:00', '19:00'),
    ('2', 7, 7, '11:00', '19:00'),
    ('D', 2, 6, '10:00', '20:00')
) AS w(sigla_suffix, weekday_from, weekday_to, opens_at, closes_at)
JOIN libraries l ON l.sigla_suffix = w.sigla_suffix;

INSERT INTO sanitary_days (library_id, weekday, occurrence, description, affects_open_status)
SELECT l.id, 4, -1, 'Последний четверг месяца — санитарный день', FALSE
FROM libraries l;

COMMIT;