-- c03_utf8.csv を population_raw に読み込む
-- 事前の準備（README 参照）：
--   ・サーバー側で SET GLOBAL local_infile = 1; を実行しておく
--   ・mysql --local-infile=1 -u root -p estat で接続する
-- 改行コード：Windows で clone した場合は '\r\n'、Mac/Linux の場合は '\n' にする
-- ※ raw.sql のあとに1回だけ実行する（2回実行すると同じデータが2重に入る）

LOAD DATA LOCAL INFILE 'C:/data/c03_utf8.csv'
INTO TABLE population_raw
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;

-- 確認：16727件になっていればOK
SELECT COUNT(*) FROM population_raw;