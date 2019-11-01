
--*************************************************************
--****** オブジェクト : ビュー [toho].[VJ_売上伝票]
--****** 更新履歴 　　: 2001/02/16 新規作成 Otani.
--****** 更新履歴 　　: 2001/03/26 ワークテーブル名変更（WS→WJ)・ｾｯｼｮﾝ変数対応 Otani.
--****** 更新履歴 　　: 2001/04/27 伝票明細を9行→6行に変更 			 Otani.
--*************************************************************
if exists (select * from sysobjects where id = object_id('VJ_売上伝票') and sysstat & 0xf = 2)
	drop view VJ_売上伝票
GO

CREATE VIEW VJ_売上伝票 

AS

SELECT
	Gyo1.企業CD,Gyo1.SESSIONID,Gyo1.作成日時,Gyo1.企業名,Gyo1.店舗CD,Gyo1.店舗名,Gyo1.分類CD,Gyo1.伝票番号,Gyo1.仕入先CD,Gyo1.仕入先名,
	Gyo1.発注日,Gyo1.納品日,Gyo1.売上日,Gyo1.伝票区分,
	Gyo1.行番号 as 行番号1,Gyo1.企業食材CD as 企業食材CD1,Gyo1.企業食材名 as 企業食材名1,
	Gyo1.業者食材CD as 業者食材CD1,Gyo1.規格 as 規格1,Gyo1.入数 as 入数1,Gyo1.発注数量 as 発注数量1,
	Gyo1.発注単位 as 発注単位1,Gyo1.出荷数 as 出荷数1,Gyo1.店舗単価 as 店舗単価1,Gyo1.店舗金額 as 店舗金額1,
	Gyo2.行番号 as 行番号2,Gyo2.企業食材CD as 企業食材CD2,Gyo2.企業食材名 as 企業食材名2,
	Gyo2.業者食材CD as 業者食材CD2,Gyo2.規格 as 規格2,Gyo2.入数 as 入数2,Gyo2.発注数量 as 発注数量2,
	Gyo2.発注単位 as 発注単位2,Gyo2.出荷数 as 出荷数2,Gyo2.店舗単価 as 店舗単価2,Gyo2.店舗金額 as 店舗金額2,
	Gyo3.行番号 as 行番号3,Gyo3.企業食材CD as 企業食材CD3,Gyo3.企業食材名 as 企業食材名3,
	Gyo3.業者食材CD as 業者食材CD3,Gyo3.規格 as 規格3,Gyo3.入数 as 入数3,Gyo3.発注数量 as 発注数量3,
	Gyo3.発注単位 as 発注単位3,Gyo3.出荷数 as 出荷数3,Gyo3.店舗単価 as 店舗単価3,Gyo3.店舗金額 as 店舗金額3,
	Gyo4.行番号 as 行番号4,Gyo4.企業食材CD as 企業食材CD4,Gyo4.企業食材名 as 企業食材名4,
	Gyo4.業者食材CD as 業者食材CD4,Gyo4.規格 as 規格4,Gyo4.入数 as 入数4,Gyo4.発注数量 as 発注数量4,
	Gyo4.発注単位 as 発注単位4,Gyo4.出荷数 as 出荷数4,Gyo4.店舗単価 as 店舗単価4,Gyo4.店舗金額 as 店舗金額4,
	Gyo5.行番号 as 行番号5,Gyo5.企業食材CD as 企業食材CD5,Gyo5.企業食材名 as 企業食材名5,
	Gyo5.業者食材CD as 業者食材CD5,Gyo5.規格 as 規格5,Gyo5.入数 as 入数5,Gyo5.発注数量 as 発注数量5,
	Gyo5.発注単位 as 発注単位5,Gyo5.出荷数 as 出荷数5,Gyo5.店舗単価 as 店舗単価5,Gyo5.店舗金額 as 店舗金額5,
	Gyo6.行番号 as 行番号6,Gyo6.企業食材CD as 企業食材CD6,Gyo6.企業食材名 as 企業食材名6,
	Gyo6.業者食材CD as 業者食材CD6,Gyo6.規格 as 規格6,Gyo6.入数 as 入数6,Gyo6.発注数量 as 発注数量6,
	Gyo6.発注単位 as 発注単位6,Gyo6.出荷数 as 出荷数6,Gyo6.店舗単価 as 店舗単価6,Gyo6.店舗金額 as 店舗金額6
FROM
	(SELECT * FROM WJ_売上伝票 WHERE 行番号 = 1) AS Gyo1
LEFT JOIN 
	(SELECT * FROM WJ_売上伝票 WHERE 行番号 = 2) AS Gyo2
ON 
	Gyo1.企業CD =  Gyo2.企業CD
AND	Gyo1.SESSIONID =  Gyo2.SESSIONID
AND	Gyo1.作成日時 =  Gyo2.作成日時
AND	Gyo1.伝票番号 =  Gyo2.伝票番号
LEFT JOIN
	(SELECT * FROM WJ_売上伝票 WHERE 行番号 = 3) AS Gyo3
ON 
	Gyo1.企業CD =  Gyo3.企業CD
AND	Gyo1.SESSIONID =  Gyo3.SESSIONID
AND	Gyo1.作成日時 =  Gyo3.作成日時
AND	Gyo1.伝票番号 =  Gyo3.伝票番号
LEFT JOIN 
	(SELECT * FROM WJ_売上伝票 WHERE 行番号 = 4) AS Gyo4
ON 
	Gyo1.企業CD =  Gyo4.企業CD
AND	Gyo1.SESSIONID =  Gyo4.SESSIONID
AND	Gyo1.作成日時 =  Gyo4.作成日時
AND	Gyo1.伝票番号 =  Gyo4.伝票番号
LEFT JOIN 
	(SELECT * FROM WJ_売上伝票 WHERE 行番号 = 5) AS Gyo5
ON 
	Gyo1.企業CD =  Gyo5.企業CD
AND	Gyo1.SESSIONID =  Gyo5.SESSIONID
AND	Gyo1.作成日時 =  Gyo5.作成日時
AND	Gyo1.伝票番号 =  Gyo5.伝票番号
LEFT JOIN 
	(SELECT * FROM WJ_売上伝票 WHERE 行番号 = 6) AS Gyo6
ON 
	Gyo1.企業CD =  Gyo6.企業CD
AND	Gyo1.SESSIONID =  Gyo6.SESSIONID
AND	Gyo1.作成日時 =  Gyo6.作成日時
AND	Gyo1.伝票番号 =  Gyo6.伝票番号

