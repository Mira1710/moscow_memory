# Компоненты Figma в Rails

Источник: локальная копия `codiki.fig`, страница `design`. Названия взяты у исходных компонентов и наборов вариантов. Имена экземпляров и вложенных слоёв могут отличаться.

В `app/views/components` имя partial совпадает с Figma с учётом регистра: `M_Card` → `_M_Card.html.erb`. Вызывать: `render "components/M_Card"`. В HTML корневой класс также совпадает с именем компонента.

Классы `home-*` и `atlas-*` сохранены для существующего оформления и размещения. Они не заменяют имя компонента. Основные стили находятся в `main.css`, адаптивные — в `adaptive.css`.

## Используемые partials

| Figma | Исходный ID | Rails partial |
| --- | --- | --- |
| `Q_Account` | `23:47096` (верстка.fig) | `app/views/components/_Q_Account.html.erb` |
| `Q_Search` | `23:47083` (верстка.fig) | `app/views/components/_Q_Search.html.erb` |
| `A_Stat` | `1762:32407` | `app/views/components/_A_Stat.html.erb` |
| `A_Switch` | `1909:44553` | `app/views/components/_A_Switch.html.erb` |
| `A_Year` | `739:3690` | `app/views/components/_A_Year.html.erb` |
| `M_Card` | `1557:11804` | `app/views/components/_M_Card.html.erb` |
| `M_DoubleFull` | `1965:21936` | `app/views/components/_M_DoubleFull.html.erb` |
| `M_List` | `1950:19734` | `app/views/components/_M_List.html.erb` |
| `M_MarkMenuPoint` | `1594:13187` | `app/views/components/_M_MarkMenuPoint.html.erb` |
| `M_Menu` | `1546:11022` | `app/views/components/_M_Menu.html.erb` |
| `M_Sort` | `1841:35890` | `app/views/components/_M_Sort.html.erb` |
| `O_CardsList` | `1684:14861` | `app/views/components/_O_CardsList.html.erb` |
| `O_Footer` | `1737:29197` | `app/views/components/_O_Footer.html.erb` |
| `O_HeaderPage` | `1662:11563` | `app/views/components/_O_HeaderPage.html.erb` |
| `O_MarkMenu` | `1594:13561` | `app/views/components/_O_MarkMenu.html.erb` |
| `O_Search` | `1673:12451` | `app/views/components/_O_Search.html.erb` |
| `O_StatRow` | `1762:32465` | `app/views/components/_O_StatRow.html.erb` |
| `O_Timeline` | `1055:13296` | `app/views/components/_O_Timeline.html.erb` |
| `S_Timeline` | `737:2924` | `app/views/components/_S_Timeline.html.erb` |

## Компоненты внутри partials

Мелкие элементы остаются обычными HTML-тегами с именами из Figma: `A_Button`, `A_Logo`, `A_BurgerMenu`, `A_MenuSection`, `A_Section`, `A_Tag`, `A_Header`, `A_StrokeTag`, `A_Period`, `A_Style`, `A_Link`, `Q_Search`. Шаблон `A_Year` клонируется контроллером карты; название и разметка находятся в Rails.

`M_Card` поддерживает существующие карточки главной и карточки мест. `O_Search` используется на главной и карте. `O_Footer` сохраняет различающиеся действия ссылок этих страниц.

## Остальные исходные компоненты

Ниже — каталог из файла Figma. Наличие в каталоге не означает, что соответствующий экран уже свёрстан. Пустые partials для будущих экранов не создаются.

| Название в Figma | Исходный ID |
| --- | --- |
| `A_MoreLess` | `737:2589` |
| `A_StrokeTag` | `737:2904` |
| `A_Period` | `757:7539` |
| `A_Style` | `756:7532` |
| `O_ArticlePeriod` | `792:10328` |
| `городские пространства` | `873:15622` |
| `жилые дома` | `873:15677` |
| `общественные здания` | `873:15684` |
| `церкви` | `873:15697` |
| `усадьбы` | `873:15705` |
| `промышленные объекты` | `873:15717` |
| `A_MarkTitle` | `880:16045` |
| `O_ArticleCard` | `924:4556` |
| `A_BurgerMenu` | `1038:9120` |
| `Q_Check` | `1215:11278` |
| `A_MenuButtons` | `1529:10932` |
| `A_MenuSection` | `1529:10937` |
| `O_ArticleHeader` | `1557:11823` |
| `A_Section` | `1559:12954` |
| `A_Mark` | `1585:11806` |
| `A_Header` | `1590:12765` |
| `M_MarkDescription` | `2207:38224` |
| `Q_Arrow` | `1684:15213` |
| `Q_Search` | `1673:12465` |
| `A_Tag` | `1684:13105` |
| `A_Logo` | `1684:13792` |
| `A_Button` | `1694:16103` |
| `A_Link` | `1737:29064` |
| `O_SectionPreview` | `1787:32951` |
| `M_Points` | `1811:33474` |
| `O_PointsChange` | `1811:33576` |
| `A_VarSort` | `1841:35937` |
| `M_CardsRow` | `1852:38573` |
| `M_MenuProfile` | `1873:40333` |
| `M_Photo` | `1956:21224` |
| `A_LineCompare` | `1882:42372` |
| `M_Route` | `1917:45928` |
| `M_WalkArticle` | `1975:27738` |
| `O_Comparison` | `1956:21242` |
| `A_Source` | `1956:21308` |
| `A_Save` | `1956:21396` |
| `M_MediaUpload` | `1956:21466` |
| `A_Rate` | `1963:21589` |
| `M_Comment` | `1963:21755` |
| `A_Input` | `2172:27481` |
| `A_Checkbox` | `1994:32072` |
| `M_FileUpload` | `2018:34971` |
| `left` | `2055:43787` |
| `hover main` | `2155:114733` |
| `hover secondary` | `2155:114818` |

| `O_ArticleCard` | `23:48497` |

## Дополнения экранов

`O_ArticleHeader` — заголовок статьи (`app/views/components/_O_ArticleHeader.html.erb`).

`M_MenuProfile` — меню заполненных вкладок профиля (`app/views/components/_M_MenuProfile.html.erb`).

`M_Card` теперь также поддерживает обычную ссылку с названием, фотографией и описанием — используется в каталоге, профиле и связанных материалах. Мелкие элементы сохраняют имена `M_Photo`, `M_MediaUpload`, `M_Route`, `M_WalkArticle`, `Q_Check` в классах соответствующих блоков.

Адреса готовых экранов перечислены в `docs/design-screens.md`.
