if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得]') and OBJECTPROPERTY(id, N'IsView') = 1)
    drop view [dbo].[VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

--*************************************************************
--****** オブジェクト : ビュー [VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得]
--******  備考        : [PZ_ﾒﾆｭｰ名称付替処理_合算]でのA_日別ﾒﾆｭｰﾌﾘｰ集計Fの作成に利用
--******              : 合算の際には旧売上日が最大のデータの[ﾌﾘｰ集計○名称]を用いてデータ作成する。
--******  更新履歴    : Rev 18.7.18 No.18_034 売上データダウンロード項目追加の件②(s-853) 新規作成 by 八太
--*************************************************************

CREATE VIEW VAK_日別ﾒﾆｭｰﾌﾘｰ集計F_集計名称取得

AS 

SELECT
    WAK_履歴F.SESSIONID
  , WAK_履歴F.作成日時
  , WAK_履歴F.企業CD
  , WAK_履歴F.店舗CD
  , WAK_履歴F.新売上日 AS 売上日
  , AK_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 AS 旧売上日
  , AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD
  , AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD
  , AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD
  , MAX(AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計名称) AS ﾌﾘｰ1集計名称
  , MAX(AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計名称) AS ﾌﾘｰ2集計名称
  , MAX(AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計名称) AS ﾌﾘｰ3集計名称
FROM AK_日別ﾒﾆｭｰﾌﾘｰ集計F 
  INNER JOIN WAK_履歴F 
     ON WAK_履歴F.企業CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.企業CD 
    AND WAK_履歴F.店舗CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.店舗CD 
    AND WAK_履歴F.旧売上日 = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日 
WHERE
  NOT EXISTS ( 
    SELECT
        * 
    FROM AK_日別ﾒﾆｭｰﾌﾘｰ集計F AS AK_日別ﾒﾆｭｰﾌﾘｰ集計F_EXISTS 
      INNER JOIN WAK_履歴F AS WAK_履歴F_EXISTS 
         ON WAK_履歴F_EXISTS.企業CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F_EXISTS.企業CD 
        AND WAK_履歴F_EXISTS.店舗CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F_EXISTS.店舗CD 
        AND WAK_履歴F_EXISTS.旧売上日 = AK_日別ﾒﾆｭｰﾌﾘｰ集計F_EXISTS.売上日 
    WHERE
          WAK_履歴F_EXISTS.SESSIONID = WAK_履歴F.SESSIONID 
      AND WAK_履歴F_EXISTS.作成日時 = WAK_履歴F.作成日時 
      AND WAK_履歴F_EXISTS.企業CD = WAK_履歴F.企業CD 
      AND WAK_履歴F_EXISTS.店舗CD = WAK_履歴F.店舗CD 
      AND WAK_履歴F_EXISTS.新売上日 = WAK_履歴F.新売上日 
      AND WAK_履歴F_EXISTS.旧売上日 > WAK_履歴F.旧売上日
      AND AK_日別ﾒﾆｭｰﾌﾘｰ集計F_EXISTS.ﾌﾘｰ1集計CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD
      AND AK_日別ﾒﾆｭｰﾌﾘｰ集計F_EXISTS.ﾌﾘｰ2集計CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD
      AND AK_日別ﾒﾆｭｰﾌﾘｰ集計F_EXISTS.ﾌﾘｰ3集計CD = AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD
  ) 
  AND WAK_履歴F.処理ﾌﾗｸﾞ = 1
GROUP BY
    WAK_履歴F.SESSIONID
  , WAK_履歴F.作成日時
  , WAK_履歴F.企業CD
  , WAK_履歴F.店舗CD
  , WAK_履歴F.新売上日
  , AK_日別ﾒﾆｭｰﾌﾘｰ集計F.売上日
  , AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ1集計CD
  , AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ2集計CD
  , AK_日別ﾒﾆｭｰﾌﾘｰ集計F.ﾌﾘｰ3集計CD
;

GO

SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
