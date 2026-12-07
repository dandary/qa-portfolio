# Чек-лист: Swag Labs (https://www.saucedemo.com)

Окружение: Windows 11, Chromium-based браузер, декабрь 2026.
Основной прогон — `standard_user`; последняя колонка — результат тех же проверок под `problem_user` / `error_user`.
Статус: ✅ — пройдено, ❌ — дефект (ссылка на баг), ⏭ — не проверялось.

**Итог прогона standard_user:** 26 ✅ · 1 ❌ · 2 ⏭ (+ п.29 с замечанием). Найдено 10 дефектов — [баг-репорты](bug-reports.md).

## Авторизация
| # | Проверка | standard_user | problem_user / error_user |
|---|---|---|---|
| 1 | Вход с валидными данными `standard_user` → открывается каталог | ✅ |  |
| 2 | Вход с неверным паролем → сообщение об ошибке, остаёмся на форме | ✅ |  |
| 3 | Вход с пустыми полями → «Username is required» | ✅ |  |
| 4 | Вход без пароля → «Password is required» | ✅ |  |
| 5 | Вход `locked_out_user` → сообщение о блокировке | ⏭ |  |
| 6 | Пароль скрыт символами в поле ввода | ✅ |  |
| 7 | Прямой переход на /inventory.html без входа → редирект на логин | ✅ |  |
| 8 | Выход (Logout) → возврат на логин, кнопка «Назад» не открывает каталог | ✅ |  |

## Каталог
| # | Проверка | standard_user | problem_user / error_user |
|---|---|---|---|
| 9 | Отображаются все товары: фото, название, описание, цена | ✅ |  |
| 10 | Картинка соответствует товару | ✅ | ❌ [BUG-009](bug-reports.md) (problem_user) |
| 11 | Сортировка по имени A→Z и Z→A | ✅ | ❌ [BUG-007](bug-reports.md) (problem_user), [BUG-008](bug-reports.md) (error_user) |
| 12 | Сортировка по цене low→high и high→low | ✅ | ❌ BUG-007, BUG-008 |
| 13 | Клик по названию открывает карточку нужного товара | ✅ | ❌ [BUG-006](bug-reports.md) (problem_user) |
| 14 | «Add to cart» меняется на «Remove», счётчик корзины +1 | ✅ | ❌ [BUG-003](bug-reports.md) (problem_user, error_user) |
| 15 | «Remove» в каталоге уменьшает счётчик | ✅ | ❌ [BUG-005](bug-reports.md) (problem_user, error_user) |

## Корзина
| # | Проверка | standard_user | problem_user / error_user |
|---|---|---|---|
| 16 | В корзине все добавленные товары с правильными ценами | ✅ |  |
| 17 | Удаление товара из корзины | ✅ |  |
| 18 | «Continue Shopping» возвращает в каталог, корзина сохраняется | ✅ |  |
| 19 | Состояние корзины сохраняется после перезагрузки страницы | ✅ |  |
| 20 | Checkout с пустой корзиной (ожидание: запрещено или предупреждение) | ❌ [BUG-010](bug-reports.md) |  |

## Оформление заказа
| # | Проверка | standard_user | problem_user / error_user |
|---|---|---|---|
| 21 | Пустые поля First/Last name, Zip → сообщения об ошибке | ✅ | ❌ [BUG-004](bug-reports.md) (error_user) |
| 22 | Валидные данные → переход на шаг Overview | ✅ | ❌ [BUG-001](bug-reports.md) (problem_user) |
| 23 | Overview: Item total = сумма цен товаров | ✅ |  |
| 24 | Tax и Total рассчитаны корректно | ✅ |  |
| 25 | «Finish» → страница «Thank you for your order», корзина очищена | ✅ | ❌ [BUG-002](bug-reports.md) (error_user) |
| 26 | «Cancel» на любом шаге возвращает без оформления заказа | ✅ |  |

## Общее
| # | Проверка | standard_user | problem_user / error_user |
|---|---|---|---|
| 27 | Меню: All Items, About, Logout, Reset App State работают | ✅ |  |
| 28 | В Console (DevTools) нет ошибок JS при основных действиях | ✅ | ❌ ошибки в Console у error_user (см. BUG-002, 003, 005) |
| 29 | В Network нет запросов с кодами 4xx/5xx при основных действиях | ✅ * |  |
| 30 | Вёрстка в Firefox и Edge совпадает с Chrome | ⏭ |  |

\* При прямой загрузке или обновлении страницы (например, /inventory.html) сервер отвечает 404 и затем перенаправляет на `/?/inventory.html` — особенность хостинга SPA на GitHub Pages; для пользователя незаметно, но мешает мониторингу ошибок.

⏭ п.5 — проверить вход `locked_out_user` вручную; п.30 — прогнать в Firefox и Edge.
