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
--******                : Rev 21.6.28 No.208 NEC集信売上区分取込処理拡張の件（s-1087） by 倉元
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
     , CASE WHEN 計43金額 IS NULL THEN 0 ELSE 計43金額 END AS 計43金額
     , CASE WHEN 計44金額 IS NULL THEN 0 ELSE 計44金額 END AS 計44金額
     , CASE WHEN 計45金額 IS NULL THEN 0 ELSE 計45金額 END AS 計45金額
     , CASE WHEN 計46金額 IS NULL THEN 0 ELSE 計46金額 END AS 計46金額
     , CASE WHEN 計47金額 IS NULL THEN 0 ELSE 計47金額 END AS 計47金額
     , CASE WHEN 計48金額 IS NULL THEN 0 ELSE 計48金額 END AS 計48金額
     , CASE WHEN 計49金額 IS NULL THEN 0 ELSE 計49金額 END AS 計49金額
     , CASE WHEN 計50金額 IS NULL THEN 0 ELSE 計50金額 END AS 計50金額
     , CASE WHEN 計51金額 IS NULL THEN 0 ELSE 計51金額 END AS 計51金額
     , CASE WHEN 計52金額 IS NULL THEN 0 ELSE 計52金額 END AS 計52金額
     , CASE WHEN 計53金額 IS NULL THEN 0 ELSE 計53金額 END AS 計53金額
     , CASE WHEN 計54金額 IS NULL THEN 0 ELSE 計54金額 END AS 計54金額
     , CASE WHEN 計55金額 IS NULL THEN 0 ELSE 計55金額 END AS 計55金額
     , CASE WHEN 計56金額 IS NULL THEN 0 ELSE 計56金額 END AS 計56金額
     , CASE WHEN 計57金額 IS NULL THEN 0 ELSE 計57金額 END AS 計57金額
     , CASE WHEN 計58金額 IS NULL THEN 0 ELSE 計58金額 END AS 計58金額
     , CASE WHEN 計59金額 IS NULL THEN 0 ELSE 計59金額 END AS 計59金額
     , CASE WHEN 計60金額 IS NULL THEN 0 ELSE 計60金額 END AS 計60金額
     , CASE WHEN 計61金額 IS NULL THEN 0 ELSE 計61金額 END AS 計61金額
     , CASE WHEN 計62金額 IS NULL THEN 0 ELSE 計62金額 END AS 計62金額
     , CASE WHEN 計63金額 IS NULL THEN 0 ELSE 計63金額 END AS 計63金額
     , CASE WHEN 計64金額 IS NULL THEN 0 ELSE 計64金額 END AS 計64金額
     , CASE WHEN 計65金額 IS NULL THEN 0 ELSE 計65金額 END AS 計65金額
     , CASE WHEN 計66金額 IS NULL THEN 0 ELSE 計66金額 END AS 計66金額
     , CASE WHEN 計67金額 IS NULL THEN 0 ELSE 計67金額 END AS 計67金額
     , CASE WHEN 計68金額 IS NULL THEN 0 ELSE 計68金額 END AS 計68金額
     , CASE WHEN 計69金額 IS NULL THEN 0 ELSE 計69金額 END AS 計69金額
     , CASE WHEN 計70金額 IS NULL THEN 0 ELSE 計70金額 END AS 計70金額
     , CASE WHEN 計71金額 IS NULL THEN 0 ELSE 計71金額 END AS 計71金額
     , CASE WHEN 計72金額 IS NULL THEN 0 ELSE 計72金額 END AS 計72金額
     , CASE WHEN 計73金額 IS NULL THEN 0 ELSE 計73金額 END AS 計73金額
     , CASE WHEN 計74金額 IS NULL THEN 0 ELSE 計74金額 END AS 計74金額
     , CASE WHEN 計75金額 IS NULL THEN 0 ELSE 計75金額 END AS 計75金額
     , CASE WHEN 計76金額 IS NULL THEN 0 ELSE 計76金額 END AS 計76金額
     , CASE WHEN 計77金額 IS NULL THEN 0 ELSE 計77金額 END AS 計77金額
     , CASE WHEN 計78金額 IS NULL THEN 0 ELSE 計78金額 END AS 計78金額
     , CASE WHEN 計79金額 IS NULL THEN 0 ELSE 計79金額 END AS 計79金額
     , CASE WHEN 計80金額 IS NULL THEN 0 ELSE 計80金額 END AS 計80金額
     , CASE WHEN 計81金額 IS NULL THEN 0 ELSE 計81金額 END AS 計81金額
     , CASE WHEN 計82金額 IS NULL THEN 0 ELSE 計82金額 END AS 計82金額
     , CASE WHEN 計83金額 IS NULL THEN 0 ELSE 計83金額 END AS 計83金額
     , CASE WHEN 計84金額 IS NULL THEN 0 ELSE 計84金額 END AS 計84金額
     , CASE WHEN 計85金額 IS NULL THEN 0 ELSE 計85金額 END AS 計85金額
     , CASE WHEN 計86金額 IS NULL THEN 0 ELSE 計86金額 END AS 計86金額
     , CASE WHEN 計87金額 IS NULL THEN 0 ELSE 計87金額 END AS 計87金額
     , CASE WHEN 計88金額 IS NULL THEN 0 ELSE 計88金額 END AS 計88金額
     , CASE WHEN 計89金額 IS NULL THEN 0 ELSE 計89金額 END AS 計89金額
     , CASE WHEN 計90金額 IS NULL THEN 0 ELSE 計90金額 END AS 計90金額
     , CASE WHEN 計91金額 IS NULL THEN 0 ELSE 計91金額 END AS 計91金額
     , CASE WHEN 計92金額 IS NULL THEN 0 ELSE 計92金額 END AS 計92金額
     , CASE WHEN 計93金額 IS NULL THEN 0 ELSE 計93金額 END AS 計93金額
     , CASE WHEN 計94金額 IS NULL THEN 0 ELSE 計94金額 END AS 計94金額
     , CASE WHEN 計95金額 IS NULL THEN 0 ELSE 計95金額 END AS 計95金額
     , CASE WHEN 計96金額 IS NULL THEN 0 ELSE 計96金額 END AS 計96金額
     , CASE WHEN 計97金額 IS NULL THEN 0 ELSE 計97金額 END AS 計97金額
     , CASE WHEN 計98金額 IS NULL THEN 0 ELSE 計98金額 END AS 計98金額
     , CASE WHEN 計99金額 IS NULL THEN 0 ELSE 計99金額 END AS 計99金額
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

