-- ファイルの日本語を UTF-8 として読ませる（Windows の mysql クライアントは cp932 が初期設定のため）
SET NAMES utf8mb4;

-- ① prefectures：population_raw から都道府県コードと都道府県名を重複なしで入れる
INSERT INTO prefectures (pref_code, pref_name)
SELECT DISTINCT pref_code, pref_name
FROM population_raw
WHERE pref_code IS NOT NULL;

-- 確認：47件になっていればOK
SELECT COUNT(*) FROM prefectures;

INSERT INTO age_groups (label, age_lower, age_upper)
SELECT DISTINCT
  age_group,
  CAST(REGEXP_SUBSTR(age_group, '^[0-9]+') AS UNSIGNED),
  CASE
    WHEN age_group LIKE '%以上' THEN NULL
    ELSE CAST(REGEXP_SUBSTR(age_group, '^[0-9]+') AS UNSIGNED) + 4
  END
FROM population_raw;

-- ③ population：年齢階級の文字（age_group）を age_groups の番号（age_group_id）に置き換えて入れる
INSERT INTO population (pref_code, year, age_group_id, pop_male, pop_female)
SELECT
  r.pref_code,
  r.year,
  a.age_group_id,
  r.pop_male,
  r.pop_female
FROM population_raw AS r
JOIN age_groups AS a
  ON r.age_group = a.label
WHERE r.pref_code IS NOT NULL;

-- 確認：16727件になっていればOK
SELECT COUNT(*) FROM population;