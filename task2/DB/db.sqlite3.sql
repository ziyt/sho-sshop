PRAGMA foreign_keys=OFF;
BEGIN TRANSACTION;
CREATE TABLE "Categories" (
	"category_id"	INTEGER NOT NULL,
	"category_name"	TEXT,
	PRIMARY KEY("category_id")
);
INSERT INTO "Categories" VALUES(1,'Рюкзаки');
INSERT INTO "Categories" VALUES(2,'Укрытия');
INSERT INTO "Categories" VALUES(3,'Спальное снаряжение');
CREATE TABLE "Manufacturers" (
	"manufacturer_id"	INTEGER NOT NULL,
	"manufacturer_name"	TEXT,
	PRIMARY KEY("manufacturer_id")
);
INSERT INTO "Manufacturers" VALUES(1,'Лесная артель');
INSERT INTO "Manufacturers" VALUES(2,'Речной берег');
INSERT INTO "Manufacturers" VALUES(3,'Земляника');
INSERT INTO "Manufacturers" VALUES(4,'Скальный двор');
INSERT INTO "Manufacturers" VALUES(5,'Белый склон');
INSERT INTO "Manufacturers" VALUES(6,'Вольный ветер');
INSERT INTO "Manufacturers" VALUES(7,'Северная нить');
INSERT INTO "Manufacturers" VALUES(8,'Тихий лагерь');
CREATE TABLE "OrderItems" (
	"order_item_id"	INTEGER NOT NULL,
	"order_id"	INTEGER,
	"stock_item_id"	INTEGER,
	"quantity"	INTEGER,
	"unit_price"	INTEGER,
	PRIMARY KEY("order_item_id"),
	FOREIGN KEY("order_id") REFERENCES "Orders"("order_id"),
	FOREIGN KEY("stock_item_id") REFERENCES "StockItems"("stock_item_id")
);
INSERT INTO "OrderItems" VALUES(1,7001,1,1,3490);
INSERT INTO "OrderItems" VALUES(2,7001,32,2,11200);
INSERT INTO "OrderItems" VALUES(3,7001,81,1,1890);
INSERT INTO "OrderItems" VALUES(4,7002,8,2,3860);
INSERT INTO "OrderItems" VALUES(5,7002,54,1,5680);
INSERT INTO "OrderItems" VALUES(6,7002,70,1,5930);
INSERT INTO "OrderItems" VALUES(7,7003,6,1,4280);
INSERT INTO "OrderItems" VALUES(8,7003,16,1,8880);
INSERT INTO "OrderItems" VALUES(9,7003,38,2,22490);
INSERT INTO "OrderItems" VALUES(10,7004,10,1,5120);
INSERT INTO "OrderItems" VALUES(11,7004,29,2,14850);
INSERT INTO "OrderItems" VALUES(12,7004,69,1,8950);
INSERT INTO "OrderItems" VALUES(13,7005,32,2,11200);
INSERT INTO "OrderItems" VALUES(14,7005,42,1,13560);
INSERT INTO "OrderItems" VALUES(15,7005,49,1,4200);
INSERT INTO "OrderItems" VALUES(16,7006,21,1,12490);
INSERT INTO "OrderItems" VALUES(17,7006,43,1,26900);
INSERT INTO "OrderItems" VALUES(18,7006,65,2,7680);
INSERT INTO "OrderItems" VALUES(19,7007,25,1,13760);
INSERT INTO "OrderItems" VALUES(20,7007,56,2,6480);
INSERT INTO "OrderItems" VALUES(21,7007,84,1,4970);
INSERT INTO "OrderItems" VALUES(22,7008,17,2,8880);
INSERT INTO "OrderItems" VALUES(23,7008,63,1,9820);
INSERT INTO "OrderItems" VALUES(24,7008,73,1,9280);
INSERT INTO "OrderItems" VALUES(25,7009,15,1,3562.5);
INSERT INTO "OrderItems" VALUES(26,7009,34,1,11880);
INSERT INTO "OrderItems" VALUES(27,7009,89,2,990);
INSERT INTO "OrderItems" VALUES(28,7010,22,1,8235);
INSERT INTO "OrderItems" VALUES(29,7010,59,2,3877.5);
INSERT INTO "OrderItems" VALUES(30,7010,78,1,4680);
CREATE TABLE "Orders" (
    "order_id" INTEGER NOT NULL,
    "order_date" TEXT,
    "user_id" INTEGER,
    PRIMARY KEY ("order_id"),
    FOREIGN KEY ("user_id") REFERENCES "Users" ("user_id")
);
INSERT INTO "Orders" VALUES(7001,'2027-04-12',12);
INSERT INTO "Orders" VALUES(7002,'2027-04-30',13);
INSERT INTO "Orders" VALUES(7003,'2027-05-01',14);
INSERT INTO "Orders" VALUES(7004,'2027-05-04',15);
INSERT INTO "Orders" VALUES(7005,'2027-05-10',16);
INSERT INTO "Orders" VALUES(7006,'2027-05-16',17);
INSERT INTO "Orders" VALUES(7007,'2027-05-24',18);
INSERT INTO "Orders" VALUES(7008,'2027-05-31',19);
INSERT INTO "Orders" VALUES(7009,'2027-06-01',20);
INSERT INTO "Orders" VALUES(7010,'2027-06-01',12);
CREATE TABLE "Products" (
	"product_id"	INTEGER NOT NULL,
	"sku"	TEXT,
	"product_name"	TEXT,
	"subcategory_id"	INTEGER,
	"manufacturer_id"	INTEGER,
	"image_path"	TEXT,
	"description"	TEXT,
	"material"	TEXT,
	"base_price"	INTEGER,
	PRIMARY KEY("product_id"),
	FOREIGN KEY("subcategory_id") REFERENCES "Subcategories"("subcategory_id")
,
 FOREIGN KEY("manufacturer_id") REFERENCES "Manufacturers"("manufacturer_id")
);
INSERT INTO "Products" VALUES(1,'TR-001','Рюкзак «Мох»',1,1,'Images/TR-001.png','Компактный рюкзак с округлой молнией и мягкими лямками для коротких выходов.','Полиэстер 420D, сетчатая подкладка',3490);
INSERT INTO "Products" VALUES(2,'TR-002','Рюкзак «Быстрина»',1,2,'Images/TR-002.png','Передняя эластичная шнуровка удерживает ветровку на переходе.','Нейлон 210D рипстоп, эластичный шнур',4280);
INSERT INTO "Products" VALUES(3,'TR-003','Рюкзак «Листопад»',1,3,'Images/TR-003.png','Боковые карманы для фляг и передний карман с изогнутой молнией.','Полиэстер 450D, сетка',3860);
INSERT INTO "Products" VALUES(4,'TR-004','Рюкзак «Черника»',1,1,'Images/TR-004.png','Вход в основное отделение сворачивается и фиксируется ремнём.','Полиэстер с полиуретановой пропиткой',5120);
INSERT INTO "Products" VALUES(5,'TR-005','Рюкзак «Зарница»',1,2,'Images/TR-005.png','Основное отделение открывается по периметру для удобной укладки вещей.','Нейлон 330D, полиэстер',4750);
INSERT INTO "Products" VALUES(6,'TR-006','Рюкзак «Перевал»',2,4,'Images/TR-006.png','Верхний клапан и фронтальный сетчатый карман для вещей в дороге.','Нейлон 420D, сетка',8880);
INSERT INTO "Products" VALUES(7,'TR-007','Рюкзак «Горизонт»',2,5,'Images/TR-007.png','Два объёмных боковых кармана и регулируемая спинка.','Полиэстер 600D, алюминиевые латы',12490);
INSERT INTO "Products" VALUES(8,'TR-008','Рюкзак «Лесник»',2,1,'Images/TR-008.png','Сворачиваемая горловина защищает содержимое от брызг.','Нейлон рипстоп 420D',10980);
INSERT INTO "Products" VALUES(9,'TR-009','Рюкзак «Рассвет»',2,3,'Images/TR-009.png','Клапан регулируется по высоте, на поясном ремне предусмотрены карманы.','Нейлон 500D, вспененный полиэтилен',13760);
INSERT INTO "Products" VALUES(10,'TR-010','Рюкзак «Камень»',2,4,'Images/TR-010.png','Боковые стяжки фиксируют груз, широкий пояс распределяет нагрузку.','Полиэстер 600D, алюминиевые латы',14850);
INSERT INTO "Products" VALUES(11,'TR-011','Палатка «Роща»',3,5,'Images/TR-011.png','Самонесущая полусфера с перекрёстными дугами и тамбуром.','Полиэстер 68D, дуги из алюминия',11200);
INSERT INTO "Products" VALUES(12,'TR-012','Палатка «Песчаник»',3,6,'Images/TR-012.png','Туннельная конструкция на трёх дугах с торцевым входом.','Полиэстер 75D, дуги из дюралюминия',15840);
INSERT INTO "Products" VALUES(13,'TR-013','Палатка «Седловина»',3,4,'Images/TR-013.png','Низкий купол с перекрёстными дугами и тамбуром для снаряжения.','Силиконизированный нейлон, алюминий',22490);
INSERT INTO "Products" VALUES(14,'TR-014','Палатка «Уголёк»',3,7,'Images/TR-014.png','Двухслойная полусфера с боковым тамбуром.','Полиэстер 75D, алюминий',13560);
INSERT INTO "Products" VALUES(15,'TR-015','Палатка «Слобода»',3,8,'Images/TR-015.png','Высокая кемпинговая палатка с почти вертикальными стенками.','Полиэстер 190T, стальной каркас',26900);
INSERT INTO "Products" VALUES(16,'TR-016','Палатка «Ельник»',3,5,'Images/TR-016.png','Туннельная палатка с удлинённым передним тамбуром для рюкзаков.','Нейлон 70D с пропиткой, алюминий',18700);
INSERT INTO "Products" VALUES(17,'TR-017','Тент «Жнивьё»',4,6,'Images/TR-017.png','Прямоугольное полотнище для двускатной установки между опорами.','Полиэстер рипстоп, полиуретановое покрытие',4200);
INSERT INTO "Products" VALUES(18,'TR-018','Тент «Поляна»',4,8,'Images/TR-018.png','Шестиугольный тент с усиленными точками крепления растяжек.','Нейлон 70D, стропа',5680);
INSERT INTO "Products" VALUES(19,'TR-019','Тент «Терракота»',4,3,'Images/TR-019.png','Квадратный тент с центральной петлёй можно установить домиком.','Полиэстер 210T с пропиткой',6480);
INSERT INTO "Products" VALUES(20,'TR-020','Тент «Стриж»',4,2,'Images/TR-020.png','Ромбовидное укрытие с двумя основными точками подвеса.','Силиконизированный нейлон 40D',5170);
INSERT INTO "Products" VALUES(21,'TR-021','Тент «Дюна»',4,8,'Images/TR-021.png','Широкий групповой навес на четырёх опорах.','Полиэстер 300D, стальные стойки',9820);
INSERT INTO "Products" VALUES(22,'TR-022','Спальник «Озеро»',5,7,'Images/TR-022.png','Кокон с капюшоном и поперечными секциями утеплителя.','Нейлон 40D, полиэфирное волокно',7680);
INSERT INTO "Products" VALUES(23,'TR-023','Спальник «Костёр»',5,5,'Images/TR-023.png','Тёплый кокон с диагональной стёжкой и планкой вдоль молнии.','Полиэстер рипстоп, синтетический пух',8950);
INSERT INTO "Products" VALUES(24,'TR-024','Спальник «Опушка»',5,1,'Images/TR-024.png','Прямоугольный мешок расстёгивается в одеяло.','Полиэстер 190T, полая синтетическая нить',5930);
INSERT INTO "Products" VALUES(25,'TR-025','Спальник «Сумерки»',5,7,'Images/TR-025.png','Зауженный кокон с регулируемым капюшоном и мягкой подкладкой.','Нейлон 30D, микроволокно',9280);
INSERT INTO "Products" VALUES(26,'TR-026','Спальник «Морошка»',5,3,'Images/TR-026.png','Мешок-одеяло с боковой молнией и карманом для мелочей.','Полиэстер 210T, холлофайбер',6240);
INSERT INTO "Products" VALUES(27,'TR-027','Коврик «Лишайник»',6,1,'Images/TR-027.png','Ячеистый складной коврик собирается гармошкой.','Вспененный полиэтилен',1890);
INSERT INTO "Products" VALUES(28,'TR-028','Коврик «Волна»',6,2,'Images/TR-028.png','Надувной прямоугольный коврик с поперечными камерами и клапаном.','Нейлон 40D, термополиуретан',4970);
INSERT INTO "Products" VALUES(29,'TR-029','Коврик «Глина»',6,8,'Images/TR-029.png','Самонадувающийся коврик с округлыми углами и поворотным клапаном.','Полиэстер 75D, открытоячеистая пена',5460);
INSERT INTO "Products" VALUES(30,'TR-030','Коврик «Олива»',6,6,'Images/TR-030.png','Гладкий пенополиэтиленовый коврик сворачивается в рулон.','Двухслойный вспененный полиэтилен',1320);
INSERT INTO "Products" VALUES(31,'TR-031','Коврик «Слива»',6,7,'picture.png','Зауженный надувной коврик с продольными камерами.','Нейлон 30D, термополиуретан',6480);
CREATE TABLE "Roles" (
	"role_id"	INTEGER NOT NULL,
	"role_name"	TEXT,
	PRIMARY KEY("role_id")
);
INSERT INTO "Roles" VALUES(1,'Администратор');
INSERT INTO "Roles" VALUES(2,'Менеджер');
INSERT INTO "Roles" VALUES(3,'Авторизованный пользователь');
CREATE TABLE "StockItems" (
	"stock_item_id"	INTEGER NOT NULL,
	"product_id"	INTEGER,
	"variant_id"	INTEGER,
	"available_quantity"	INTEGER,
	PRIMARY KEY("stock_item_id"),
	FOREIGN KEY("product_id") REFERENCES "Products"("product_id"),
	FOREIGN KEY("variant_id") REFERENCES "Variants"("variant_id")
);
INSERT INTO "StockItems" VALUES(1,1,1,0);
INSERT INTO "StockItems" VALUES(2,1,2,0);
INSERT INTO "StockItems" VALUES(3,1,3,0);
INSERT INTO "StockItems" VALUES(4,2,2,0);
INSERT INTO "StockItems" VALUES(5,2,3,1);
INSERT INTO "StockItems" VALUES(6,2,4,2);
INSERT INTO "StockItems" VALUES(7,3,5,0);
INSERT INTO "StockItems" VALUES(8,3,6,2);
INSERT INTO "StockItems" VALUES(9,3,7,1);
INSERT INTO "StockItems" VALUES(10,4,3,1);
INSERT INTO "StockItems" VALUES(11,4,4,1);
INSERT INTO "StockItems" VALUES(12,4,8,2);
INSERT INTO "StockItems" VALUES(13,5,6,1);
INSERT INTO "StockItems" VALUES(14,5,7,2);
INSERT INTO "StockItems" VALUES(15,5,8,2);
INSERT INTO "StockItems" VALUES(16,6,9,1);
INSERT INTO "StockItems" VALUES(17,6,10,2);
INSERT INTO "StockItems" VALUES(18,6,11,3);
INSERT INTO "StockItems" VALUES(19,7,12,5);
INSERT INTO "StockItems" VALUES(20,7,13,4);
INSERT INTO "StockItems" VALUES(21,7,14,2);
INSERT INTO "StockItems" VALUES(22,8,10,2);
INSERT INTO "StockItems" VALUES(23,8,12,1);
INSERT INTO "StockItems" VALUES(24,8,13,8);
INSERT INTO "StockItems" VALUES(25,9,13,3);
INSERT INTO "StockItems" VALUES(26,9,14,9);
INSERT INTO "StockItems" VALUES(27,9,15,5);
INSERT INTO "StockItems" VALUES(28,10,14,4);
INSERT INTO "StockItems" VALUES(29,10,15,7);
INSERT INTO "StockItems" VALUES(30,10,16,8);
INSERT INTO "StockItems" VALUES(31,11,17,2);
INSERT INTO "StockItems" VALUES(32,11,18,4);
INSERT INTO "StockItems" VALUES(33,11,19,6);
INSERT INTO "StockItems" VALUES(34,12,18,0);
INSERT INTO "StockItems" VALUES(35,12,19,1);
INSERT INTO "StockItems" VALUES(36,12,20,0);
INSERT INTO "StockItems" VALUES(37,13,17,8);
INSERT INTO "StockItems" VALUES(38,13,18,6);
INSERT INTO "StockItems" VALUES(39,13,19,5);
INSERT INTO "StockItems" VALUES(40,14,18,3);
INSERT INTO "StockItems" VALUES(41,14,19,1);
INSERT INTO "StockItems" VALUES(42,14,20,2);
INSERT INTO "StockItems" VALUES(43,15,20,1);
INSERT INTO "StockItems" VALUES(44,15,21,3);
INSERT INTO "StockItems" VALUES(45,15,22,2);
INSERT INTO "StockItems" VALUES(46,16,18,12);
INSERT INTO "StockItems" VALUES(47,16,19,2);
INSERT INTO "StockItems" VALUES(48,16,20,1);
INSERT INTO "StockItems" VALUES(49,17,18,4);
INSERT INTO "StockItems" VALUES(50,17,20,2);
INSERT INTO "StockItems" VALUES(51,17,22,7);
INSERT INTO "StockItems" VALUES(52,18,20,0);
INSERT INTO "StockItems" VALUES(53,18,22,2);
INSERT INTO "StockItems" VALUES(54,18,23,0);
INSERT INTO "StockItems" VALUES(55,19,20,4);
INSERT INTO "StockItems" VALUES(56,19,22,1);
INSERT INTO "StockItems" VALUES(57,19,23,7);
INSERT INTO "StockItems" VALUES(58,20,17,2);
INSERT INTO "StockItems" VALUES(59,20,18,0);
INSERT INTO "StockItems" VALUES(60,20,19,4);
INSERT INTO "StockItems" VALUES(61,21,22,1);
INSERT INTO "StockItems" VALUES(62,21,23,4);
INSERT INTO "StockItems" VALUES(63,21,24,3);
INSERT INTO "StockItems" VALUES(64,22,25,4);
INSERT INTO "StockItems" VALUES(65,22,26,5);
INSERT INTO "StockItems" VALUES(66,22,27,3);
INSERT INTO "StockItems" VALUES(67,23,28,0);
INSERT INTO "StockItems" VALUES(68,23,29,1);
INSERT INTO "StockItems" VALUES(69,23,30,3);
INSERT INTO "StockItems" VALUES(70,24,31,10);
INSERT INTO "StockItems" VALUES(71,24,32,6);
INSERT INTO "StockItems" VALUES(72,24,33,2);
INSERT INTO "StockItems" VALUES(73,25,26,1);
INSERT INTO "StockItems" VALUES(74,25,34,7);
INSERT INTO "StockItems" VALUES(75,25,35,5);
INSERT INTO "StockItems" VALUES(76,26,33,2);
INSERT INTO "StockItems" VALUES(77,26,30,1);
INSERT INTO "StockItems" VALUES(78,26,35,0);
INSERT INTO "StockItems" VALUES(79,27,25,4);
INSERT INTO "StockItems" VALUES(80,27,33,6);
INSERT INTO "StockItems" VALUES(81,27,30,2);
INSERT INTO "StockItems" VALUES(82,28,32,3);
INSERT INTO "StockItems" VALUES(83,28,29,6);
INSERT INTO "StockItems" VALUES(84,28,30,2);
INSERT INTO "StockItems" VALUES(85,29,28,2);
INSERT INTO "StockItems" VALUES(86,29,27,8);
INSERT INTO "StockItems" VALUES(87,29,35,7);
INSERT INTO "StockItems" VALUES(88,30,31,2);
INSERT INTO "StockItems" VALUES(89,30,26,9);
INSERT INTO "StockItems" VALUES(90,30,34,5);
INSERT INTO "StockItems" VALUES(91,31,33,3);
INSERT INTO "StockItems" VALUES(92,31,30,7);
CREATE TABLE "Subcategories" (
	"subcategory_id"	INTEGER NOT NULL,
	"category_id"	INTEGER,
	"subcategory_name"	TEXT,
	PRIMARY KEY("subcategory_id")
,
 FOREIGN KEY("category_id") REFERENCES "Categories"("category_id")
);
INSERT INTO "Subcategories" VALUES(1,1,'Однодневные рюкзаки');
INSERT INTO "Subcategories" VALUES(2,1,'Треккинговые рюкзаки');
INSERT INTO "Subcategories" VALUES(3,2,'Палатки');
INSERT INTO "Subcategories" VALUES(4,2,'Тенты');
INSERT INTO "Subcategories" VALUES(5,3,'Спальные мешки');
INSERT INTO "Subcategories" VALUES(6,3,'Коврики');
CREATE TABLE "Users" (
	"user_id"	INTEGER NOT NULL,
	"last_name"	TEXT,
	"first_name"	TEXT,
	"patronymic"	TEXT,
	"login"	TEXT,
	"role_id"	INTEGER,
	PRIMARY KEY("user_id"),
	FOREIGN KEY("role_id") REFERENCES "Roles"("role_id")
);
INSERT INTO "Users" VALUES(1,'Белов','Максим','Андреевич','m.belov',1);
INSERT INTO "Users" VALUES(2,'Смирнова','Алёна','Игоревна','a.smirnova',1);
INSERT INTO "Users" VALUES(3,'Ушаков','Роман','Олегович','r.ushakov',1);
INSERT INTO "Users" VALUES(4,'Громова','Тамара','Ильинична','t.gromova',1);
INSERT INTO "Users" VALUES(5,'Носова','Ольга','Павловна','o.nosova',2);
INSERT INTO "Users" VALUES(6,'Ефимов','Глеб','Петрович','g.efimov',2);
INSERT INTO "Users" VALUES(7,'Кирсанов','Вадим','Ильич','v.kirsanov',2);
INSERT INTO "Users" VALUES(8,'Миронова','Вера','Юрьевна','v.mironova',2);
INSERT INTO "Users" VALUES(9,'Мазур','Лев','Антонович','l.mazur',2);
INSERT INTO "Users" VALUES(10,'Синицына','Марина','Даниловна','m.sinitsyna',2);
INSERT INTO "Users" VALUES(11,'Чернов','Андрей','Борисович','a.chernov',2);
INSERT INTO "Users" VALUES(12,'Дроздова','Лидия','Викторовна','l.drozdova',3);
INSERT INTO "Users" VALUES(13,'Сафонов','Павел','Григорьевич','p.safonov',3);
INSERT INTO "Users" VALUES(14,'Тихонова','Анна','Дмитриевна','a.tikhonova',3);
INSERT INTO "Users" VALUES(15,'Зимин','Олег','Романович','o.zimin',3);
INSERT INTO "Users" VALUES(16,'Корнева','Инга','Олеговна','i.korneva',3);
INSERT INTO "Users" VALUES(17,'Власов','Иван','Денисович','i.vlasov',3);
INSERT INTO "Users" VALUES(18,'Горина','Ирина','Владимировна','i.gorina',3);
INSERT INTO "Users" VALUES(19,'Давыдов','Артур','Витальевич','a.davydov',3);
INSERT INTO "Users" VALUES(20,'Борисова','Нина','Сергеевна','n.borisova',3);
CREATE TABLE "Variants" (
	"variant_id"	INTEGER NOT NULL,
	"variant_name"	TEXT,
	PRIMARY KEY("variant_id")
);
INSERT INTO "Variants" VALUES(1,'12 л');
INSERT INTO "Variants" VALUES(2,'15 л');
INSERT INTO "Variants" VALUES(3,'20 л');
INSERT INTO "Variants" VALUES(4,'25 л');
INSERT INTO "Variants" VALUES(5,'18 л');
INSERT INTO "Variants" VALUES(6,'22 л');
INSERT INTO "Variants" VALUES(7,'28 л');
INSERT INTO "Variants" VALUES(8,'30 л');
INSERT INTO "Variants" VALUES(9,'35 л');
INSERT INTO "Variants" VALUES(10,'40 л');
INSERT INTO "Variants" VALUES(11,'45 л');
INSERT INTO "Variants" VALUES(12,'50 л');
INSERT INTO "Variants" VALUES(13,'60 л');
INSERT INTO "Variants" VALUES(14,'70 л');
INSERT INTO "Variants" VALUES(15,'80 л');
INSERT INTO "Variants" VALUES(16,'95 л');
INSERT INTO "Variants" VALUES(17,'1 место');
INSERT INTO "Variants" VALUES(18,'2 места');
INSERT INTO "Variants" VALUES(19,'3 места');
INSERT INTO "Variants" VALUES(20,'4 места');
INSERT INTO "Variants" VALUES(21,'5 мест');
INSERT INTO "Variants" VALUES(22,'6 мест');
INSERT INTO "Variants" VALUES(23,'8 мест');
INSERT INTO "Variants" VALUES(24,'10 мест');
INSERT INTO "Variants" VALUES(25,'160 см');
INSERT INTO "Variants" VALUES(26,'175 см');
INSERT INTO "Variants" VALUES(27,'190 см');
INSERT INTO "Variants" VALUES(28,'170 см');
INSERT INTO "Variants" VALUES(29,'185 см');
INSERT INTO "Variants" VALUES(30,'200 см');
INSERT INTO "Variants" VALUES(31,'150 см');
INSERT INTO "Variants" VALUES(32,'165 см');
INSERT INTO "Variants" VALUES(33,'180 см');
INSERT INTO "Variants" VALUES(34,'195 см');
INSERT INTO "Variants" VALUES(35,'210 см');
COMMIT;
PRAGMA foreign_keys=ON;
