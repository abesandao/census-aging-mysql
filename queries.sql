-- 年ごとの全国の総人口（20行）
SELECT
  year,
  SUM(pop_male + pop_female) AS total_pop
FROM population
GROUP BY year
ORDER BY year;

-- 全国の高齢化率（年ごと）
-- ※1945年は年齢階級が「66〜70歳」からなので、66歳以上の割合になる
SELECT
  p.year,
  SUM(p.pop_male + p.pop_female) AS total_pop,
  SUM(CASE WHEN a.age_lower >= 65 THEN p.pop_male + p.pop_female ELSE 0 END) AS elderly_pop,
  ROUND(
    SUM(CASE WHEN a.age_lower >= 65 THEN p.pop_male + p.pop_female ELSE 0 END)
    / SUM(p.pop_male + p.pop_female) * 100
  , 1) AS aging_rate
FROM population AS p
JOIN age_groups AS a
  ON p.age_group_id = a.age_group_id
GROUP BY p.year
ORDER BY p.year;

-- 都道府県別の高齢化率ランキング（2015年）
WITH pref_rate AS (
  SELECT
    pr.pref_name,
    SUM(CASE WHEN a.age_lower >= 65 THEN p.pop_male + p.pop_female ELSE 0 END)
      / SUM(p.pop_male + p.pop_female) * 100 AS aging_rate
  FROM population AS p
  JOIN age_groups AS a
    ON p.age_group_id = a.age_group_id
  JOIN prefectures AS pr
    ON p.pref_code = pr.pref_code
  WHERE p.year = 2015
  GROUP BY pr.pref_code, pr.pref_name
)
SELECT
  RANK() OVER (ORDER BY aging_rate DESC) AS rnk,
  pref_name,
  ROUND(aging_rate, 1) AS aging_rate
FROM pref_rate
ORDER BY rnk;

-- 秋田県の高齢化率：5年前の調査からの変化（LAG）
WITH akita_rate AS (
  SELECT
    p.year,
    SUM(CASE WHEN a.age_lower >= 65 THEN p.pop_male + p.pop_female ELSE 0 END)
      / SUM(p.pop_male + p.pop_female) * 100 AS aging_rate
  FROM population AS p
  JOIN age_groups AS a
    ON p.age_group_id = a.age_group_id
  WHERE p.pref_code = '05'
  GROUP BY p.year
),
with_prev AS (
  SELECT
    year,
    aging_rate,
    LAG(aging_rate) OVER (ORDER BY year) AS prev_rate
  FROM akita_rate
)
SELECT
  year,
  ROUND(aging_rate, 1)             AS aging_rate,
  ROUND(prev_rate, 1)              AS prev_rate,
  ROUND(aging_rate - prev_rate, 1) AS diff
FROM with_prev
ORDER BY year;

-- 1990年→2015年で高齢化率が上がった幅のランキング（都道府県別）
WITH pref_year_rate AS (
  -- ① 都道府県ごと・年ごとの高齢化率（47都道府県 × 2年 = 94行）
  SELECT
    p.pref_code,
    pr.pref_name,
    p.year,
    SUM(CASE WHEN a.age_lower >= 65 THEN p.pop_male + p.pop_female ELSE 0 END)
      / SUM(p.pop_male + p.pop_female) * 100 AS aging_rate
  FROM population AS p
  JOIN age_groups AS a
    ON p.age_group_id = a.age_group_id
  JOIN prefectures AS pr
    ON p.pref_code = pr.pref_code
  WHERE p.year IN (1990, 2015)
  GROUP BY p.pref_code, pr.pref_name, p.year
),
with_1990 AS (
  -- ② 都道府県ごとに区切って、1つ前の行（＝1990年）の値を横に並べる
  SELECT
    pref_code,
    pref_name,
    year,
    aging_rate,
    LAG(aging_rate) OVER (PARTITION BY pref_code ORDER BY year) AS rate_1990
  FROM pref_year_rate
),
increase AS (
  -- ③ 2015年の行だけ残して、上がった幅を出す
  SELECT
    pref_name,
    rate_1990,
    aging_rate AS rate_2015,
    aging_rate - rate_1990 AS increase
  FROM with_1990
  WHERE year = 2015
)
SELECT
  RANK() OVER (ORDER BY increase DESC) AS rnk,
  pref_name,
  ROUND(rate_1990, 1) AS rate_1990,
  ROUND(rate_2015, 1) AS rate_2015,
  ROUND(increase, 1)  AS increase
FROM increase
ORDER BY rnk;

-- ===== README の「データの注意点」を確かめるクエリ =====

-- 沖縄県の1945年の人口（326,625人になる）
SELECT SUM(pop_male + pop_female) AS okinawa_1945
FROM population
WHERE pref_code = '47' AND year = 1945;

-- 総数と男女の合計が合わない行（広島県・1925年・80〜84歳の1行が出る）
SELECT pref_code, pref_name, year, age_group, pop_total, pop_male + pop_female AS male_plus_female
FROM population_raw
WHERE pop_total <> pop_male + pop_female;
