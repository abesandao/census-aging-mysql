DROP TABLE IF EXISTS population;
DROP TABLE IF EXISTS age_groups;
DROP TABLE IF EXISTS prefectures;

CREATE TABLE prefectures (
  pref_code  CHAR(2)      PRIMARY KEY,   -- 都道府県コード（'01'〜'47'）
  pref_name  VARCHAR(10)  NOT NULL       -- 「北海道」などの名前
);

CREATE TABLE age_groups (
  age_group_id  INT           AUTO_INCREMENT PRIMARY KEY,
  label         VARCHAR(100)  NOT NULL UNIQUE,  -- 「0〜4歳」などの表示名
  age_lower     INT           NOT NULL,         -- 下限の年齢
  age_upper     INT                             -- 上限の年齢（「85歳以上」などは上限がないので NULL）
);

CREATE TABLE population (
  pref_code     CHAR(2),
  year          INT,
  age_group_id  INT,
  pop_male      INT  NOT NULL,   -- 男性の人数
  pop_female    INT  NOT NULL,   -- 女性の人数
  PRIMARY KEY (pref_code, year, age_group_id),
  FOREIGN KEY (pref_code)    REFERENCES prefectures(pref_code),
  FOREIGN KEY (age_group_id) REFERENCES age_groups(age_group_id)
);
