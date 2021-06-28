if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VS_会計連携売上データ]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VS_会計連携売上データ]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

--**************************************************************
--****** オブジェクト   : ビュー [VS_会計連携売上データ]
--****** 更新履歴       : Rev 15.6.26 新規作成 by sato
--**************************************************************


CREATE    VIEW [dbo].[VS_会計連携売上データ]

AS

SELECT A_日別売上F.企業CD
     , M_企業.企業名称
     , A_日別売上F.店舗CD
     , M_店舗.店舗名称
     , A_日別売上F.売上日
     , A_日別売上F.総売上
     , A_日別売上F.割引金額
     , A_日別売上F.値引金額
     , A_日別売上F.販促券金額
     , A_日別売上F.ｻｰﾋﾞｽ料
     , A_日別売上F.純売上
     , A_日別売上F.外税対象売上
     , A_日別売上F.内税対象売上
     , A_日別売上F.非課税対象売上
     , A_日別売上F.消費税
     , A_日別売上F.内税消費税
     , A_日別売上F.現金売上金額
     , A_日別売上F.ｸﾚｼﾞｯﾄ売上金額
     , A_日別売上F.金券売上金額
     , A_日別売上F.ｸｰﾎﾟﾝ売上釣銭あり金額
     , A_日別売上F.ｸｰﾎﾟﾝ売上釣銭なし金額
     , A_日別売上F.掛売売上金額
     , A_日別売上F.端数値引金額
     , A_日別売上F.入金金額
     , A_日別売上F.出金金額
     , A_日別売上F.過不足
     , A_日別売上F.入金後過不足
     , A_日別売上F.値割引税
     , ISNULL(MNT_消費税率.消費税率 ,0) AS 消費税率
	 , Convert(Numeric(10,0),FLOOR(ISNULL(MNT_消費税率.消費税率 ,0))) AS 消費税率整数部
     , CASE WHEN 計0金額  IS NULL THEN 0 ELSE 計0金額  END AS 計0金額
     , CASE WHEN 計1金額  IS NULL THEN 0 ELSE 計1金額  END AS 計1金額
     , CASE WHEN 計2金額  IS NULL THEN 0 ELSE 計2金額  END AS 計2金額
     , CASE WHEN 計3金額  IS NULL THEN 0 ELSE 計3金額  END AS 計3金額
     , CASE WHEN 計4金額  IS NULL THEN 0 ELSE 計4金額  END AS 計4金額
     , CASE WHEN 計5金額  IS NULL THEN 0 ELSE 計5金額  END AS 計5金額
     , CASE WHEN 計6金額  IS NULL THEN 0 ELSE 計6金額  END AS 計6金額
     , CASE WHEN 計7金額  IS NULL THEN 0 ELSE 計7金額  END AS 計7金額
     , CASE WHEN 計8金額  IS NULL THEN 0 ELSE 計8金額  END AS 計8金額
     , CASE WHEN 計9金額  IS NULL THEN 0 ELSE 計9金額  END AS 計9金額
     , CASE WHEN 計10金額 IS NULL THEN 0 ELSE 計10金額 END AS 計10金額
     , CASE WHEN 計11金額 IS NULL THEN 0 ELSE 計11金額 END AS 計11金額
     , CASE WHEN 計12金額 IS NULL THEN 0 ELSE 計12金額 END AS 計12金額
     , CASE WHEN 計13金額 IS NULL THEN 0 ELSE 計13金額 END AS 計13金額
     , CASE WHEN 計14金額 IS NULL THEN 0 ELSE 計14金額 END AS 計14金額
     , CASE WHEN 計15金額 IS NULL THEN 0 ELSE 計15金額 END AS 計15金額
     , CASE WHEN 計16金額 IS NULL THEN 0 ELSE 計16金額 END AS 計16金額
     , CASE WHEN 計17金額 IS NULL THEN 0 ELSE 計17金額 END AS 計17金額
     , CASE WHEN 計18金額 IS NULL THEN 0 ELSE 計18金額 END AS 計18金額
     , CASE WHEN 計19金額 IS NULL THEN 0 ELSE 計19金額 END AS 計19金額
     , CASE WHEN 計20金額 IS NULL THEN 0 ELSE 計20金額 END AS 計20金額
     , CASE WHEN 計21金額 IS NULL THEN 0 ELSE 計21金額 END AS 計21金額
     , CASE WHEN 計22金額 IS NULL THEN 0 ELSE 計22金額 END AS 計22金額
     , CASE WHEN 計23金額 IS NULL THEN 0 ELSE 計23金額 END AS 計23金額
     , CASE WHEN 計24金額 IS NULL THEN 0 ELSE 計24金額 END AS 計24金額
     , CASE WHEN 計25金額 IS NULL THEN 0 ELSE 計25金額 END AS 計25金額
     , CASE WHEN 計26金額 IS NULL THEN 0 ELSE 計26金額 END AS 計26金額
     , CASE WHEN 計27金額 IS NULL THEN 0 ELSE 計27金額 END AS 計27金額
     , CASE WHEN 計28金額 IS NULL THEN 0 ELSE 計28金額 END AS 計28金額
     , CASE WHEN 計29金額 IS NULL THEN 0 ELSE 計29金額 END AS 計29金額
     , CASE WHEN 計30金額 IS NULL THEN 0 ELSE 計30金額 END AS 計30金額
     , CASE WHEN 計31金額 IS NULL THEN 0 ELSE 計31金額 END AS 計31金額
     , CASE WHEN 計32金額 IS NULL THEN 0 ELSE 計32金額 END AS 計32金額
     , CASE WHEN 計33金額 IS NULL THEN 0 ELSE 計33金額 END AS 計33金額
     , CASE WHEN 計34金額 IS NULL THEN 0 ELSE 計34金額 END AS 計34金額
     , CASE WHEN 計35金額 IS NULL THEN 0 ELSE 計35金額 END AS 計35金額
     , CASE WHEN 計36金額 IS NULL THEN 0 ELSE 計36金額 END AS 計36金額
     , CASE WHEN 計37金額 IS NULL THEN 0 ELSE 計37金額 END AS 計37金額
     , CASE WHEN 計38金額 IS NULL THEN 0 ELSE 計38金額 END AS 計38金額
     , CASE WHEN 計39金額 IS NULL THEN 0 ELSE 計39金額 END AS 計39金額
     , CASE WHEN 計40金額 IS NULL THEN 0 ELSE 計40金額 END AS 計40金額
     , CASE WHEN 計41金額 IS NULL THEN 0 ELSE 計41金額 END AS 計41金額
     , CASE WHEN 計42金額 IS NULL THEN 0 ELSE 計42金額 END AS 計42金額
     --****** 43～99金額追加 倉元
  FROM A_日別売上F
 INNER JOIN
       M_企業
    ON A_日別売上F.企業CD = M_企業.企業CD
 INNER JOIN
       M_店舗
    ON A_日別売上F.企業CD = M_店舗.企業CD
   AND A_日別売上F.店舗CD = M_店舗.店舗CD
  LEFT JOIN
       A_日別売上支払明細F
    ON A_日別売上F.企業CD = A_日別売上支払明細F.企業CD
   AND A_日別売上F.店舗CD = A_日別売上支払明細F.店舗CD
   AND A_日別売上F.売上日 = A_日別売上支払明細F.売上日
  LEFT JOIN
       A_日別売上支払明細F2
    ON A_日別売上F.企業CD = A_日別売上支払明細F2.企業CD
   AND A_日別売上F.店舗CD = A_日別売上支払明細F2.店舗CD
   AND A_日別売上F.売上日 = A_日別売上支払明細F2.売上日
  LEFT JOIN
       MNT_消費税率
    ON A_日別売上F.売上日 >= MNT_消費税率.開始年月日
   AND A_日別売上F.売上日 <= MNT_消費税率.終了年月日


GO

SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

