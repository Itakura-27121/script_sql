if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VM_店舗使用ﾒﾆｭｰ]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VM_店舗使用ﾒﾆｭｰ]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO
--*************************************************************
--****** オブジェクト : ビュー [VM_店舗使用ﾒﾆｭｰ]
--****** 更新履歴 　　: 2006/08/02 Rev 6.8.2 新規作成 yamamura.
--****** 更新履歴 　　: 2011/04/22 Rev 11.4.22 M_店舗ﾒﾆｭｰ.新予約日の条件を変更 kanda.
--****** 更新履歴       Rev 21.3.31 【保守対応】No.237 食の安心メニュー別商品情報新メニュー部門対応(help-6571) 西野	
--*************************************************************

CREATE VIEW VM_店舗使用ﾒﾆｭｰ

AS

--SELECT句(業態ﾒﾆｭｰ)
SELECT 
	 WK_業態ﾒﾆｭｰ.企業CD
	,WK_業態ﾒﾆｭｰ.業態CD
	,M_業態.業態名称
	,WK_業態ﾒﾆｭｰ.地区CD
	,M_地区.地区名称
	,WK_業態ﾒﾆｭｰ.店舗CD
	,WK_業態ﾒﾆｭｰ.店舗名称
	,M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
	,M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称
	,WK_業態ﾒﾆｭｰ.ﾒﾆｭｰ部門CD
	,M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称
	,ﾒﾆｭｰCD
	,ﾒﾆｭｰ名称
	,売価
	,原価
	,ﾒﾆｭｰ開始日
	,ﾒﾆｭｰ終了日
	,新旧区分
	,0 業店区分
--FROM句
FROM (
--旧ﾒﾆｭｰ
	SELECT
		 M_ﾒﾆｭｰ.企業CD
		,M_ﾒﾆｭｰ.業態CD
		,TMP_業態ﾒﾆｭｰ使用店舗.地区CD
		,TMP_業態ﾒﾆｭｰ使用店舗.店舗CD
		,TMP_業態ﾒﾆｭｰ使用店舗.店舗名称
		,M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD
		,M_ﾒﾆｭｰ.ﾒﾆｭｰCD
		,M_ﾒﾆｭｰ.ﾒﾆｭｰ名称
		,M_ﾒﾆｭｰ.売価
		,M_ﾒﾆｭｰ.原価
		,M_ﾒﾆｭｰ.予約日 ﾒﾆｭｰ開始日
		,CASE WHEN M_ﾒﾆｭｰ.新予約日<>'9999/99/99' THEN CONVERT(VARCHAR,DATEADD(d,-1,M_ﾒﾆｭｰ.新予約日),111) ELSE M_ﾒﾆｭｰ.終了日 END ﾒﾆｭｰ終了日
		,1 新旧区分
	FROM M_ﾒﾆｭｰ
	INNER JOIN (SELECT * FROM M_店舗 WHERE 企業CD*10000+店舗CD not IN (SELECT 企業CD*10000+店舗CD FROM M_店舗ﾒﾆｭｰ) AND 店舗区分=0) TMP_業態ﾒﾆｭｰ使用店舗
	  ON M_ﾒﾆｭｰ.企業CD=TMP_業態ﾒﾆｭｰ使用店舗.企業CD
	 AND M_ﾒﾆｭｰ.業態CD=TMP_業態ﾒﾆｭｰ使用店舗.業態CD
	
	--新ﾒﾆｭｰ
	UNION
	SELECT
		 M_ﾒﾆｭｰ.企業CD
		,M_ﾒﾆｭｰ.業態CD
		,TMP_業態ﾒﾆｭｰ使用店舗.地区CD
		,TMP_業態ﾒﾆｭｰ使用店舗.店舗CD
		,TMP_業態ﾒﾆｭｰ使用店舗.店舗名称
		,M_ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD
		,M_ﾒﾆｭｰ.ﾒﾆｭｰCD
		,M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称
		,M_ﾒﾆｭｰ.新売価
		,M_ﾒﾆｭｰ.新原価
		,M_ﾒﾆｭｰ.新予約日
		,M_ﾒﾆｭｰ.終了日
/*		,M_ﾒﾆｭｰ.ﾒﾆｭｰ名称
		,M_ﾒﾆｭｰ.売価
		,M_ﾒﾆｭｰ.原価
		,M_ﾒﾆｭｰ.予約日 ﾒﾆｭｰ開始日
		,CASE WHEN M_ﾒﾆｭｰ.新予約日<>'9999/99/99' THEN CONVERT(VARCHAR,DATEADD(d,-1,M_ﾒﾆｭｰ.新予約日),111) ELSE M_ﾒﾆｭｰ.終了日 END ﾒﾆｭｰ終了日
*/		,2 新旧区分
	FROM M_ﾒﾆｭｰ
	INNER JOIN (SELECT * FROM M_店舗 WHERE 企業CD*10000+店舗CD not IN (SELECT 企業CD*10000+店舗CD FROM M_店舗ﾒﾆｭｰ) AND 店舗区分=0) TMP_業態ﾒﾆｭｰ使用店舗
	  ON M_ﾒﾆｭｰ.企業CD=TMP_業態ﾒﾆｭｰ使用店舗.企業CD
	 AND M_ﾒﾆｭｰ.業態CD=TMP_業態ﾒﾆｭｰ使用店舗.業態CD
	LEFT JOIN M_ﾒﾆｭｰ部門
	  ON M_ﾒﾆｭｰ.企業CD=M_ﾒﾆｭｰ部門.企業CD
	 AND M_ﾒﾆｭｰ.業態CD=M_ﾒﾆｭｰ部門.業態CD
	 AND M_ﾒﾆｭｰ.ﾒﾆｭｰ部門CD=M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD
	LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ
	  ON M_ﾒﾆｭｰ部門.企業CD=M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD
	 AND M_ﾒﾆｭｰ部門.業態CD=M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD
	 AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD=M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
	WHERE M_ﾒﾆｭｰ.新予約日<>'9999/99/99') WK_業態ﾒﾆｭｰ
--JOIN句
LEFT JOIN M_ﾒﾆｭｰ部門
  ON WK_業態ﾒﾆｭｰ.企業CD=M_ﾒﾆｭｰ部門.企業CD
 AND WK_業態ﾒﾆｭｰ.業態CD=M_ﾒﾆｭｰ部門.業態CD
 AND WK_業態ﾒﾆｭｰ.ﾒﾆｭｰ部門CD=M_ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD
LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ
  ON M_ﾒﾆｭｰ部門.企業CD=M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD
 AND M_ﾒﾆｭｰ部門.業態CD=M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD
 AND M_ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD=M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
LEFT JOIN M_業態
  ON WK_業態ﾒﾆｭｰ.企業CD=M_業態.企業CD
 AND WK_業態ﾒﾆｭｰ.業態CD=M_業態.業態CD
LEFT JOIN M_地区
  ON WK_業態ﾒﾆｭｰ.企業CD=M_地区.企業CD
 AND WK_業態ﾒﾆｭｰ.地区CD=M_地区.地区CD


UNION

--SELECT句(店舗ﾒﾆｭｰ)
SELECT 
	 WK_店舗ﾒﾆｭｰ.企業CD
	,WK_店舗ﾒﾆｭｰ.業態CD
	,M_業態.業態名称
	,WK_店舗ﾒﾆｭｰ.地区CD
	,M_地区.地区名称
	,WK_店舗ﾒﾆｭｰ.店舗CD
	,WK_店舗ﾒﾆｭｰ.店舗名称
	,M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
	,M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称
	,WK_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD
	,M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門名称
	,ﾒﾆｭｰCD
	,ﾒﾆｭｰ名称
	,売価
	,原価
	,ﾒﾆｭｰ開始日
	,ﾒﾆｭｰ終了日
	,新旧区分
	,1 業店区分
--FROM句
FROM (
--旧ﾒﾆｭｰ
	SELECT
		 M_店舗ﾒﾆｭｰ.企業CD
		,TMP_店舗ﾒﾆｭｰ使用店舗.業態CD
		,TMP_店舗ﾒﾆｭｰ使用店舗.地区CD
		,M_店舗ﾒﾆｭｰ.店舗CD
		,TMP_店舗ﾒﾆｭｰ使用店舗.店舗名称
		,M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD
		,M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD
		,M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称
		,M_店舗ﾒﾆｭｰ.売価
		,M_店舗ﾒﾆｭｰ.原価
		,M_店舗ﾒﾆｭｰ.予約日 ﾒﾆｭｰ開始日
		,CASE WHEN (M_店舗ﾒﾆｭｰ.新予約日<>'9999/99/99' AND M_店舗ﾒﾆｭｰ.新予約日<>'0000/00/00') THEN CONVERT(VARCHAR,DATEADD(d,-1,M_店舗ﾒﾆｭｰ.新予約日),111) ELSE M_店舗ﾒﾆｭｰ.終了日 END ﾒﾆｭｰ終了日
		,1 新旧区分
	FROM M_店舗ﾒﾆｭｰ
	LEFT JOIN (SELECT * FROM M_店舗 WHERE 店舗区分=0) TMP_店舗ﾒﾆｭｰ使用店舗
	  ON M_店舗ﾒﾆｭｰ.企業CD=TMP_店舗ﾒﾆｭｰ使用店舗.企業CD
	 AND M_店舗ﾒﾆｭｰ.店舗CD=TMP_店舗ﾒﾆｭｰ使用店舗.店舗CD

--新ﾒﾆｭｰ
	UNION
	SELECT
		 M_店舗ﾒﾆｭｰ.企業CD
		,TMP_店舗ﾒﾆｭｰ使用店舗.業態CD
		,TMP_店舗ﾒﾆｭｰ使用店舗.地区CD
		,M_店舗ﾒﾆｭｰ.店舗CD
		,TMP_店舗ﾒﾆｭｰ使用店舗.店舗名称
		,M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ部門CD
		,M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD
		,M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称
		,M_店舗ﾒﾆｭｰ.新売価
		,M_店舗ﾒﾆｭｰ.新原価
		,M_店舗ﾒﾆｭｰ.新予約日
		,M_店舗ﾒﾆｭｰ.終了日
		,2 新旧区分
	FROM M_店舗ﾒﾆｭｰ
	LEFT JOIN (SELECT * FROM M_店舗 WHERE 店舗区分=0) TMP_店舗ﾒﾆｭｰ使用店舗
	  ON M_店舗ﾒﾆｭｰ.企業CD=TMP_店舗ﾒﾆｭｰ使用店舗.企業CD
	 AND M_店舗ﾒﾆｭｰ.店舗CD=TMP_店舗ﾒﾆｭｰ使用店舗.店舗CD
	WHERE  新予約日<>'9999/99/99'
	 ) WK_店舗ﾒﾆｭｰ

--JOIN句
LEFT JOIN M_店舗ﾒﾆｭｰ部門
  ON WK_店舗ﾒﾆｭｰ.企業CD=M_店舗ﾒﾆｭｰ部門.企業CD
 AND WK_店舗ﾒﾆｭｰ.店舗CD=M_店舗ﾒﾆｭｰ部門.店舗CD
 AND WK_店舗ﾒﾆｭｰ.ﾒﾆｭｰ部門CD=M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰ部門CD
LEFT JOIN M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ
  ON M_店舗ﾒﾆｭｰ部門.企業CD=M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.企業CD
 AND WK_店舗ﾒﾆｭｰ.業態CD=M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.業態CD
 AND M_店舗ﾒﾆｭｰ部門.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD=M_ﾒﾆｭｰｸﾞﾙｰﾌﾟ.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
LEFT JOIN M_業態
  ON WK_店舗ﾒﾆｭｰ.企業CD=M_業態.企業CD
 AND WK_店舗ﾒﾆｭｰ.業態CD=M_業態.業態CD
LEFT JOIN M_地区
  ON WK_店舗ﾒﾆｭｰ.企業CD=M_地区.企業CD
 AND WK_店舗ﾒﾆｭｰ.地区CD=M_地区.地区CD

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

