--*************************************************************
--****** オブジェクト : ビュー [VA_月別売上]
--****** 更新履歴 　　: 2003/01/20 新規作成 yamamura.
--******              : Rev 19.9.9   No.18_015 軽減税率対応(s-57) - ⑥売上管理 by 吉村み
--*************************************************************
if exists (select * from sysobjects where id = object_id('VA_月別売上') and sysstat & 0xf = 2)
	drop view VA_月別売上
GO

CREATE VIEW VA_月別売上

AS

SELECT 
	A_月別売上F.企業CD,
	A_月別売上F.店舗CD,
	A_月別売上F.売上年月,
	A_月別売上F.売上年度,
	A_月別売上F.総売上,
	A_月別売上F.割引件数,
	A_月別売上F.割引金額,
	A_月別売上F.値引件数,
	A_月別売上F.値引金額,
	A_月別売上F.販促券件数,
	A_月別売上F.販促券金額,
	A_月別売上F.ｻｰﾋﾞｽ料,
	A_月別売上F.純売上,
	A_月別売上F.外税対象売上,
	A_月別売上F.内税対象売上,
	A_月別売上F.非課税対象売上,
	A_月別売上F.消費税,
	A_月別売上F.内税消費税,
	A_月別売上F.組数,
	A_月別売上F.客数,
	A_月別売上F.現金売上件数,
	A_月別売上F.現金売上金額,
	A_月別売上F.ｸﾚｼﾞｯﾄ売上件数,
	A_月別売上F.ｸﾚｼﾞｯﾄ売上金額,
	A_月別売上F.金券売上件数,
	A_月別売上F.金券売上金額,
	A_月別売上F.ｸｰﾎﾟﾝ売上釣銭あり件数,
	A_月別売上F.ｸｰﾎﾟﾝ売上釣銭あり金額,
	A_月別売上F.ｸｰﾎﾟﾝ売上釣銭なし件数,
	A_月別売上F.ｸｰﾎﾟﾝ売上釣銭なし金額,
	A_月別売上F.掛売売上件数,
	A_月別売上F.掛売売上金額,
	A_月別売上F.端数値引件数,
	A_月別売上F.端数値引金額,
	A_月別売上F.戻し件数,
	A_月別売上F.戻し金額,
	A_月別売上F.訂正件数,
	A_月別売上F.訂正金額,
	A_月別売上F.準備金,
	A_月別売上F.入金件数,
	A_月別売上F.入金金額,
	A_月別売上F.出金件数,
	A_月別売上F.出金金額,
	A_月別売上F.返金件数,
	A_月別売上F.返金金額,
	A_月別売上F.ﾚｼﾞ残高,
	A_月別売上F.銀行入金額,
	A_月別売上F.釣銭回収額,
	A_月別売上F.過不足,
	A_月別売上F.売上件数,
	A_月別売上F.値割引税,
	CASE WHEN 計0回数 IS NULL THEN 0 ELSE 計0回数 END AS 計0回数,
	CASE WHEN 計0金額 IS NULL THEN 0 ELSE 計0金額 END AS 計0金額,
	CASE WHEN 計1回数 IS NULL THEN 0 ELSE 計1回数 END AS 計1回数,
	CASE WHEN 計1金額 IS NULL THEN 0 ELSE 計1金額 END AS 計1金額,
	CASE WHEN 計2回数 IS NULL THEN 0 ELSE 計2回数 END AS 計2回数,
	CASE WHEN 計2金額 IS NULL THEN 0 ELSE 計2金額 END AS 計2金額,
	CASE WHEN 計3回数 IS NULL THEN 0 ELSE 計3回数 END AS 計3回数,
	CASE WHEN 計3金額 IS NULL THEN 0 ELSE 計3金額 END AS 計3金額,
	CASE WHEN 計4回数 IS NULL THEN 0 ELSE 計4回数 END AS 計4回数,
	CASE WHEN 計4金額 IS NULL THEN 0 ELSE 計4金額 END AS 計4金額,
	CASE WHEN 計5回数 IS NULL THEN 0 ELSE 計5回数 END AS 計5回数,
	CASE WHEN 計5金額 IS NULL THEN 0 ELSE 計5金額 END AS 計5金額,
	CASE WHEN 計6回数 IS NULL THEN 0 ELSE 計6回数 END AS 計6回数,
	CASE WHEN 計6金額 IS NULL THEN 0 ELSE 計6金額 END AS 計6金額,
	CASE WHEN 計7回数 IS NULL THEN 0 ELSE 計7回数 END AS 計7回数,
	CASE WHEN 計7金額 IS NULL THEN 0 ELSE 計7金額 END AS 計7金額,
	CASE WHEN 計8回数 IS NULL THEN 0 ELSE 計8回数 END AS 計8回数,
	CASE WHEN 計8金額 IS NULL THEN 0 ELSE 計8金額 END AS 計8金額,
	CASE WHEN 計9回数 IS NULL THEN 0 ELSE 計9回数 END AS 計9回数,
	CASE WHEN 計9金額 IS NULL THEN 0 ELSE 計9金額 END AS 計9金額,
	CASE WHEN 計10回数 IS NULL THEN 0 ELSE 計10回数 END AS 計10回数,
	CASE WHEN 計10金額 IS NULL THEN 0 ELSE 計10金額 END AS 計10金額,
	CASE WHEN 計11回数 IS NULL THEN 0 ELSE 計11回数 END AS 計11回数,
	CASE WHEN 計11金額 IS NULL THEN 0 ELSE 計11金額 END AS 計11金額,
	CASE WHEN 計12回数 IS NULL THEN 0 ELSE 計12回数 END AS 計12回数,
	CASE WHEN 計12金額 IS NULL THEN 0 ELSE 計12金額 END AS 計12金額,
	CASE WHEN 計13回数 IS NULL THEN 0 ELSE 計13回数 END AS 計13回数,
	CASE WHEN 計13金額 IS NULL THEN 0 ELSE 計13金額 END AS 計13金額,
	CASE WHEN 計14回数 IS NULL THEN 0 ELSE 計14回数 END AS 計14回数,
	CASE WHEN 計14金額 IS NULL THEN 0 ELSE 計14金額 END AS 計14金額,
	CASE WHEN 計15回数 IS NULL THEN 0 ELSE 計15回数 END AS 計15回数,
	CASE WHEN 計15金額 IS NULL THEN 0 ELSE 計15金額 END AS 計15金額,
	CASE WHEN 計16回数 IS NULL THEN 0 ELSE 計16回数 END AS 計16回数,
	CASE WHEN 計16金額 IS NULL THEN 0 ELSE 計16金額 END AS 計16金額,
	CASE WHEN 計17回数 IS NULL THEN 0 ELSE 計17回数 END AS 計17回数,
	CASE WHEN 計17金額 IS NULL THEN 0 ELSE 計17金額 END AS 計17金額,
	CASE WHEN 計18回数 IS NULL THEN 0 ELSE 計18回数 END AS 計18回数,
	CASE WHEN 計18金額 IS NULL THEN 0 ELSE 計18金額 END AS 計18金額,
	CASE WHEN 計19回数 IS NULL THEN 0 ELSE 計19回数 END AS 計19回数,
	CASE WHEN 計19金額 IS NULL THEN 0 ELSE 計19金額 END AS 計19金額,
	CASE WHEN 計20回数 IS NULL THEN 0 ELSE 計20回数 END AS 計20回数,
	CASE WHEN 計20金額 IS NULL THEN 0 ELSE 計20金額 END AS 計20金額,
	A_月別売上F.更新日付

FROM A_月別売上F
LEFT JOIN A_月別売上支払明細F
  ON A_月別売上F.企業CD = A_月別売上支払明細F.企業CD
 AND A_月別売上F.店舗CD = A_月別売上支払明細F.店舗CD
 AND A_月別売上F.売上年月 = A_月別売上支払明細F.売上年月

GO



