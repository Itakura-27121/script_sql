--*************************************************************
--****** オブジェクト : ビュー [dbo].[VD_企業別売上明細]
--****** 更新履歴 　　: 2006/06/20 新規作成 yamamura.
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VD_企業別売上明細') and sysstat & 0xf = 2)
	drop view VD_企業別売上明細
GO

CREATE VIEW VD_企業別売上明細

AS

--企業売上
	SELECT 
		 WK_企業請求.企業CD 企業CD
		,WK_企業請求.得意先CD 
		,M_企業.企業名称
		,NULL 仕入先CD
		,'' 仕入先名称
		,NULL 営業所CD
		,'' 営業所名称
		,NULL 仕入得意先CD
		,LEFT(WK_請求額.利用期間自,7) 請求月度
		,WK_請求額.請求金額 売上額
		,WK_請求額.課金額 課金額
		,WK_請求額.請求金額-WK_請求額.課金額 調整金額
		,WK_取引先件数.取引先件数
		,WK_請求額.請求書番号
	FROM
		(SELECT * FROM D_請求 WHERE 企業区分=3 AND 契約開始日<>'' AND 契約終了日='9999/99/99' AND 停止区分=0) WK_企業請求
	--Join
	LEFT JOIN M_企業
		   ON WK_企業請求.企業CD = M_企業.企業CD
	--Join
	LEFT JOIN (SELECT 企業CD,利用期間自,MIN(請求書番号) 請求書番号,SUM(当月請求金額+前月課金差額) 請求金額,SUM(課金額) 課金額, COUNT(請求書番号) 請求先件数  FROM D_請求書履歴 WHERE 企業区分=3 GROUP BY 企業CD,利用期間自) WK_請求額
		   ON WK_企業請求.企業CD = WK_請求額.企業CD
	--Join
	LEFT JOIN M_企業選択
		   ON WK_企業請求.企業CD = M_企業選択.企業CD
	--Join
	LEFT JOIN (SELECT 企業CD,COUNT(仕入先CD) 取引先件数 FROM M_企業選択 
			   WHERE 仕入先CD IN (SELECT 企業CD FROM D_請求 WHERE 企業区分=2 AND 契約開始日<>'' AND 契約終了日='9999/99/99' AND 停止区分=0) 
			   GROUP BY 企業CD) WK_取引先件数
		   ON WK_企業請求.企業CD = WK_取引先件数.企業CD


UNION
--仕入先売上
	SELECT 
		 CASE WHEN WK_企業請求.上位企業CD =0 THEN M_企業選択.企業CD ELSE WK_企業請求.上位企業CD END 企業CD
		,WK_企業請求.得意先CD
		,M_企業.企業名称
		,WK_仕入先請求.企業CD 仕入先CD
		,M_仕入先.仕入先名称
		,WK_請求額.店舗CD 営業所CD
		,M_仕入先営業所.営業所名称
		,IsNull(WK_仕入先請求個別.得意先CD,WK_仕入先請求.得意先CD) 仕入得意先CD
		,LEFT(WK_請求額.利用期間自,7) 請求月度
		,IsNull(WK_企業別明細計.請求金額,0) + CASE WHEN WK_取引先件数.取引先件数=0 THEN WK_請求額.当月請求金額+WK_請求額.前月課金差額-IsNull(WK_請求明細計.明細計,0) ELSE (WK_請求額.当月請求金額+WK_請求額.前月課金差額-IsNull(WK_請求明細計.明細計,0))/IsNull(WK_取引先件数.取引先件数,1) END 売上額
		,IsNull(WK_企業別明細計.請求金額,0) 課金額
		,CASE WHEN WK_取引先件数.取引先件数=0 THEN WK_請求額.当月請求金額+WK_請求額.前月課金差額-IsNull(WK_請求明細計.明細計,0) ELSE (WK_請求額.当月請求金額+WK_請求額.前月課金差額-IsNull(WK_請求明細計.明細計,0))/IsNull(WK_取引先件数.取引先件数,1) END 調整金額
		,WK_取引先件数.取引先件数
		,WK_請求額.請求書番号
	--From
	FROM
		(SELECT * FROM D_請求 WHERE 企業区分=2 AND 契約開始日<>'' AND 契約終了日='9999/99/99' AND 停止区分=0) WK_仕入先請求
	--Join
	INNER JOIN M_仕入先
		   ON WK_仕入先請求.企業CD = M_仕入先.仕入先CD
	--Join
	LEFT JOIN M_企業選択
		   ON WK_仕入先請求.企業CD = M_企業選択.仕入先CD
	--Join
	LEFT JOIN (SELECT 仕入先CD,COUNT(企業CD) 取引先件数 FROM M_企業選択 
			   WHERE 企業CD IN (SELECT 企業CD FROM D_請求 WHERE 企業区分=3 AND 契約開始日<>'' AND 契約終了日='9999/99/99') 
			   GROUP BY 仕入先CD) WK_取引先件数
		   ON WK_仕入先請求.企業CD = WK_取引先件数.仕入先CD
	--Join
	LEFT JOIN M_企業
		   ON M_企業選択.企業CD = M_企業.企業CD
	--Join
	LEFT JOIN (SELECT * FROM D_請求書履歴 WHERE 企業区分=2) WK_請求額
		   ON WK_仕入先請求.企業CD = WK_請求額.企業CD
	--Join
	LEFT JOIN (SELECT 請求書番号,企業CD,自企業CD,SUM(IsNull(請求金額,0)) 請求金額 FROM D_請求書履歴明細 WHERE 企業CD<>0 AND 前月ﾌﾗｸﾞ=0 GROUP BY 請求書番号,企業CD,自企業CD) WK_企業別明細計
		   ON M_企業選択.仕入先CD = WK_企業別明細計.自企業CD
		  AND M_企業選択.企業CD = WK_企業別明細計.企業CD
		  AND WK_請求額.請求書番号 = WK_企業別明細計.請求書番号
	--Join
	LEFT JOIN (SELECT 請求書番号,SUM(IsNull(請求金額,0)) 明細計 FROM D_請求書履歴明細 WHERE 企業CD<>0 AND 前月ﾌﾗｸﾞ=0 GROUP BY 請求書番号) WK_請求明細計
		   ON WK_請求額.請求書番号 = WK_請求明細計.請求書番号
	--Join
	INNER JOIN (SELECT * FROM D_請求 WHERE 企業区分=3 AND 契約開始日<>'' AND 契約終了日='9999/99/99' AND 停止区分=0) WK_企業請求
		   ON M_企業選択.企業CD = WK_企業請求.企業CD
	--Join
	LEFT JOIN M_仕入先営業所
		   ON WK_請求額.企業CD = M_仕入先営業所.仕入先CD
		  AND WK_請求額.店舗CD = M_仕入先営業所.営業所CD
	--Join
	LEFT JOIN
		(SELECT * FROM D_請求個別 WHERE 企業区分=2 AND 企業CD IN (SELECT 企業CD FROM D_請求 WHERE 企業区分=2 AND 契約開始日<>'' AND 契約終了日='9999/99/99' AND 停止区分=0)) WK_仕入先請求個別
		   ON WK_請求額.企業CD = WK_仕入先請求個別.企業CD
		  AND WK_請求額.店舗CD = WK_仕入先請求個別.店舗CD



GO