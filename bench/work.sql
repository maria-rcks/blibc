CREATE TABLE item(id INTEGER PRIMARY KEY, name TEXT, price REAL, amount INTEGER);
WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n WHERE i < 60000)
INSERT INTO item SELECT i, 'item number ' || (i * 7919 % 60000), (i * 31 % 10007) / 7.0, i % 97 FROM n;
CREATE INDEX by_name ON item(name);
SELECT count(*), sum(price * amount) FROM item WHERE name LIKE '%99%';
SELECT amount, count(*), printf('%.3f', avg(price)) FROM item GROUP BY amount ORDER BY 3 DESC LIMIT 10;
SELECT a.id, b.name FROM item a JOIN item b ON b.name = 'item number ' || a.id WHERE a.id < 20000 ORDER BY b.price LIMIT 20;
UPDATE item SET name = upper(name) WHERE amount < 20;
DELETE FROM item WHERE amount > 80;
SELECT group_concat(name, ',') FROM (SELECT name FROM item ORDER BY price DESC LIMIT 1000);
