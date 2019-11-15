--*************************************************************
--****** オブジェクト : ビュー [VS_会計連携仕入データ_税率別レコード_勘定奉行]
--****** 更新履歴     : Rev 19.9.3   No.18_015 軽減税率対応(s-57) 新規作成 by 岩武
--******              : Rev 19.11.14 【保守対応】非課税に伝票区分制御追加(help-4810) by tamura
--*************************************************************
if exists (select * from sysobjects where id = object_id('VS_会計連携仕入データ_税率別レコード_勘定奉行') and sysstat & 0xf = 2)
	drop view VS_会計連携仕入データ_税率別レコード_勘定奉行
GO

CREATE VIEW VS_会計連携仕入データ_税率別レコード_勘定奉行

AS

SELECT 実績データ.企業CD
     , 実績データ.企業伝票番号
     , M_店舗.FCｵｰﾅｰ企業CD AS FC企業CD
     , M_企業.企業略称
     , 実績データ.店舗CD
     , 実績データ.部門CD
     , 実績データ.仕入先CD
     , M_企業仕入先.仕入先略称
	 , ISNULL(NULLIF(M_企業仕入先.自社仕入先CD, ''), 実績データ.仕入先CD) AS 自社仕入先CD
     , 実績データ.科目CD
     , M_科目.科目名称
     , 実績データ.精算仕入日
     , 実績データ.伝票区分
     , 実績データ.支払区分
     , CASE WHEN 実績データ.税区分     = 2 THEN NULL
            WHEN 実績データ.旧税率ﾌﾗｸﾞ = 1 THEN '0'
            WHEN 実績データ.税率区分   = 1 THEN '0'
            WHEN 実績データ.税率区分   = 0 THEN  '1'
        END AS 税率種別
     , CASE WHEN 実績データ.税区分     = 2 THEN '0'
            WHEN 実績データ.旧税率ﾌﾗｸﾞ = 1 THEN '8'
            WHEN 実績データ.税率区分   = 1 THEN '10'
            WHEN 実績データ.税率区分   = 0 THEN  '8'
        END AS 税率
     , 実績データ.伝票税抜金額
     , 実績データ.伝票消費税金額
     , 実績データ.伝票税込金額

FROM (

--▼▼▼▼　サブクエリ「実績データ」　※各会計ソフトで共通　▼▼▼▼

-- 旧税率
SELECT S_仕入伝票HF.企業CD
     , S_仕入伝票HF.企業伝票番号
     , S_仕入伝票HF.店舗CD
     , S_仕入伝票HF.部門CD
     , S_仕入伝票HF.仕入先CD
     , S_仕入伝票HF.科目CD
     , S_仕入伝票HF.精算仕入日
     , S_仕入伝票HF.伝票区分
     , S_仕入伝票HF.支払区分
	 , S_仕入伝票HF.旧税率ﾌﾗｸﾞ
	 , NULL AS 税率区分
	 , NULL AS 税区分
	 , CASE WHEN S_仕入伝票HF.伝票区分 = 1 THEN -1 ELSE 1 END * (S_仕入伝票HF.伝票合計金額 - S_仕入伝票ｻﾌﾞHF.伝票非課税対象金額 - S_仕入伝票ｻﾌﾞHF.伝票内税消費税金額) AS 伝票税抜金額   
	 , CASE WHEN S_仕入伝票HF.伝票区分 = 1 THEN -1 ELSE 1 END * (S_仕入伝票HF.伝票外税消費税金額 + S_仕入伝票ｻﾌﾞHF.伝票内税消費税金額                               ) AS 伝票消費税金額
	 , CASE WHEN S_仕入伝票HF.伝票区分 = 1 THEN -1 ELSE 1 END * (S_仕入伝票HF.伝票合計金額 - S_仕入伝票ｻﾌﾞHF.伝票非課税対象金額 + S_仕入伝票HF.伝票外税消費税金額   ) AS 伝票税込金額
  FROM S_仕入伝票HF WITH(NOLOCK)
  LEFT JOIN
       S_仕入伝票ｻﾌﾞHF WITH(NOLOCK)
    ON S_仕入伝票ｻﾌﾞHF.企業CD = S_仕入伝票HF.企業CD
   AND S_仕入伝票ｻﾌﾞHF.企業伝票番号 = S_仕入伝票HF.企業伝票番号
 WHERE S_仕入伝票HF.旧税率ﾌﾗｸﾞ = 1
   AND (   (S_仕入伝票HF.伝票合計金額 - S_仕入伝票ｻﾌﾞHF.伝票非課税対象金額 - S_仕入伝票ｻﾌﾞHF.伝票内税消費税金額) <> 0
        OR (S_仕入伝票HF.伝票外税消費税金額 + S_仕入伝票ｻﾌﾞHF.伝票内税消費税金額                               ) <> 0
        OR (S_仕入伝票HF.伝票合計金額 - S_仕入伝票ｻﾌﾞHF.伝票非課税対象金額 + S_仕入伝票HF.伝票外税消費税金額   ) <> 0
	   )

-- 標準税率
UNION
SELECT S_仕入伝票HF.企業CD
     , S_仕入伝票HF.企業伝票番号
     , S_仕入伝票HF.店舗CD
     , S_仕入伝票HF.部門CD
     , S_仕入伝票HF.仕入先CD
     , S_仕入伝票HF.科目CD
     , S_仕入伝票HF.精算仕入日
     , S_仕入伝票HF.伝票区分
     , S_仕入伝票HF.支払区分
	 , S_仕入伝票HF.旧税率ﾌﾗｸﾞ
	 , 1 AS 税率区分
	 , NULL AS 税区分
	 , CASE WHEN S_仕入伝票HF.伝票区分 = 1 THEN -1 ELSE 1 END * (S_仕入伝票HF.伝票外税対象金額_標準税率対象 + S_仕入伝票ｻﾌﾞHF.伝票内税対象金額_標準税率対象 - S_仕入伝票ｻﾌﾞHF.伝票内税消費税金額_標準税率対象) AS 伝票税抜金額
	 , CASE WHEN S_仕入伝票HF.伝票区分 = 1 THEN -1 ELSE 1 END * (S_仕入伝票HF.伝票外税消費税金額_標準税率対象 + S_仕入伝票ｻﾌﾞHF.伝票内税消費税金額_標準税率対象                                              ) AS 伝票消費税金額
	 , CASE WHEN S_仕入伝票HF.伝票区分 = 1 THEN -1 ELSE 1 END * (S_仕入伝票HF.伝票外税対象金額_標準税率対象 + S_仕入伝票ｻﾌﾞHF.伝票内税対象金額_標準税率対象 + S_仕入伝票HF.伝票外税消費税金額_標準税率対象   ) AS 伝票税込金額
  FROM S_仕入伝票HF WITH(NOLOCK)
  LEFT JOIN
       S_仕入伝票ｻﾌﾞHF WITH(NOLOCK)
    ON S_仕入伝票ｻﾌﾞHF.企業CD = S_仕入伝票HF.企業CD
   AND S_仕入伝票ｻﾌﾞHF.企業伝票番号 = S_仕入伝票HF.企業伝票番号
 WHERE S_仕入伝票HF.旧税率ﾌﾗｸﾞ = 0
   AND (   (S_仕入伝票HF.伝票外税対象金額_標準税率対象 + S_仕入伝票ｻﾌﾞHF.伝票内税対象金額_標準税率対象 - S_仕入伝票ｻﾌﾞHF.伝票内税消費税金額_標準税率対象) <> 0
		OR (S_仕入伝票HF.伝票外税消費税金額_標準税率対象 + S_仕入伝票ｻﾌﾞHF.伝票内税消費税金額_標準税率対象                                              ) <> 0
		OR (S_仕入伝票HF.伝票外税対象金額_標準税率対象 + S_仕入伝票ｻﾌﾞHF.伝票内税対象金額_標準税率対象 + S_仕入伝票HF.伝票外税消費税金額_標準税率対象   ) <> 0
	   )

-- 軽減税率
UNION
SELECT S_仕入伝票HF.企業CD
     , S_仕入伝票HF.企業伝票番号
     , S_仕入伝票HF.店舗CD
     , S_仕入伝票HF.部門CD
     , S_仕入伝票HF.仕入先CD
     , S_仕入伝票HF.科目CD
     , S_仕入伝票HF.精算仕入日
     , S_仕入伝票HF.伝票区分
     , S_仕入伝票HF.支払区分
	 , S_仕入伝票HF.旧税率ﾌﾗｸﾞ
	 , 0 AS 税率区分
	 , NULL AS 税区分
	 , CASE WHEN S_仕入伝票HF.伝票区分 = 1 THEN -1 ELSE 1 END * (S_仕入伝票HF.伝票外税対象金額_軽減税率対象 + S_仕入伝票ｻﾌﾞHF.伝票内税対象金額_軽減税率対象 - S_仕入伝票ｻﾌﾞHF.伝票内税消費税金額_軽減税率対象) AS 伝票税抜金額
	 , CASE WHEN S_仕入伝票HF.伝票区分 = 1 THEN -1 ELSE 1 END * (S_仕入伝票HF.伝票外税消費税金額_軽減税率対象 + S_仕入伝票ｻﾌﾞHF.伝票内税消費税金額_軽減税率対象                                              ) AS 伝票消費税金額
	 , CASE WHEN S_仕入伝票HF.伝票区分 = 1 THEN -1 ELSE 1 END * (S_仕入伝票HF.伝票外税対象金額_軽減税率対象 + S_仕入伝票ｻﾌﾞHF.伝票内税対象金額_軽減税率対象 + S_仕入伝票HF.伝票外税消費税金額_軽減税率対象   ) AS 伝票税込金額
  FROM S_仕入伝票HF WITH(NOLOCK)
  LEFT JOIN
       S_仕入伝票ｻﾌﾞHF WITH(NOLOCK)
    ON S_仕入伝票ｻﾌﾞHF.企業CD = S_仕入伝票HF.企業CD
   AND S_仕入伝票ｻﾌﾞHF.企業伝票番号 = S_仕入伝票HF.企業伝票番号
 WHERE S_仕入伝票HF.旧税率ﾌﾗｸﾞ = 0
   AND (   (S_仕入伝票HF.伝票外税対象金額_軽減税率対象 + S_仕入伝票ｻﾌﾞHF.伝票内税対象金額_軽減税率対象 - S_仕入伝票ｻﾌﾞHF.伝票内税消費税金額_軽減税率対象) <> 0
		OR (S_仕入伝票HF.伝票外税消費税金額_軽減税率対象 + S_仕入伝票ｻﾌﾞHF.伝票内税消費税金額_軽減税率対象                                              ) <> 0
		OR (S_仕入伝票HF.伝票外税対象金額_軽減税率対象 + S_仕入伝票ｻﾌﾞHF.伝票内税対象金額_軽減税率対象 + S_仕入伝票HF.伝票外税消費税金額_軽減税率対象   ) <> 0
	   )

-- 非課税
UNION
SELECT S_仕入伝票HF.企業CD
     , S_仕入伝票HF.企業伝票番号
     , S_仕入伝票HF.店舗CD
     , S_仕入伝票HF.部門CD
     , S_仕入伝票HF.仕入先CD
     , S_仕入伝票HF.科目CD
     , S_仕入伝票HF.精算仕入日
     , S_仕入伝票HF.伝票区分
     , S_仕入伝票HF.支払区分
	 , S_仕入伝票HF.旧税率ﾌﾗｸﾞ
	 , NULL AS 税率区分
	 , 2 AS 税区分
     , CASE WHEN S_仕入伝票HF.伝票区分 = 1 THEN -1 ELSE 1 END * S_仕入伝票ｻﾌﾞHF.伝票非課税対象金額 AS 伝票税抜金額
     , 0 AS 伝票消費税金額
     , CASE WHEN S_仕入伝票HF.伝票区分 = 1 THEN -1 ELSE 1 END * S_仕入伝票ｻﾌﾞHF.伝票非課税対象金額 AS 伝票税込金額
  FROM S_仕入伝票HF WITH(NOLOCK)
  LEFT JOIN
       S_仕入伝票ｻﾌﾞHF WITH(NOLOCK)
    ON S_仕入伝票ｻﾌﾞHF.企業CD = S_仕入伝票HF.企業CD
   AND S_仕入伝票ｻﾌﾞHF.企業伝票番号 = S_仕入伝票HF.企業伝票番号
 WHERE S_仕入伝票ｻﾌﾞHF.伝票非課税対象金額 <> 0

--▲▲▲▲　サブクエリ「実績データ」　▲▲▲▲

) AS 実績データ

LEFT JOIN
     M_企業
  ON 実績データ.企業CD = M_企業.企業CD
LEFT JOIN
     M_店舗
  ON 実績データ.企業CD = M_店舗.企業CD
 AND 実績データ.店舗CD = M_店舗.店舗CD
LEFT JOIN
     M_科目
  ON 実績データ.企業CD = M_科目.企業CD
 AND 実績データ.科目CD = M_科目.科目CD
LEFT JOIN
     M_企業仕入先 WITH(NOLOCK)
  ON 実績データ.企業CD = M_企業仕入先.企業CD
 AND 実績データ.仕入先CD = M_企業仕入先.仕入先CD
LEFT JOIN M_ｺﾝﾄﾛｰﾙ WITH(NOLOCK)
  ON ID=1

WHERE 実績データ.精算仕入日 >= LEFT(DBO.FN_GETGETSUDOHANNI2(LEFT(M_ｺﾝﾄﾛｰﾙ.軽減税率開始日, 7), M_企業仕入先.締日, 1), 10)

GO

