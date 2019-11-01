USE [aspit]
GO

/****** Object:  Trigger [dbo].[TR_売上区分2]    Script Date: 2016/07/14 21:55:36 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TRIGGER [dbo].[TR_売上区分2]
ON 	[dbo].[M_売上区分2]
FOR UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_売上区分2更新
■	版数		:	001
■	機能概要	:	M_売上区分2　変更時の履歴保持対応
■	備考		:
■	更新履歴	: 	2015/12/24 	新規作成 by 八太
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
DECLARE @Kigyo int

	SET @Kigyo = Null
	
  SELECT @Kigyo  = DELETED.企業CD 
  FROM  DELETED LEFT JOIN INSERTED
    ON  DELETED.企業CD     = INSERTED.企業CD
   AND DELETED.店舗CD      = INSERTED.店舗CD
    AND DELETED.売上区分CD = INSERTED.売上区分CD
  WHERE
       DELETED.[企業CD]     <> INSERTED.[企業CD]
    OR DELETED.[店舗CD]     <> INSERTED.[店舗CD]
    OR DELETED.[売上区分CD] <> INSERTED.[売上区分CD]
    OR DELETED.[売上区分]   <> INSERTED.[売上区分]
    OR DELETED.[支払項目名] <> INSERTED.[支払項目名]
    OR DELETED.[POS区分]    <> INSERTED.[POS区分]
    OR DELETED.[ﾁｹｯﾄCD]     <> INSERTED.[ﾁｹｯﾄCD]
    OR DELETED.[優先順位]   <> INSERTED.[優先順位]
    OR DELETED.[ﾕｰｻﾞID]     <> INSERTED.[ﾕｰｻﾞID]
    OR DELETED.[更新日付]   <> INSERTED.[更新日付]
    OR INSERTED.[企業CD] IS NULL 

  IF @Kigyo IS NOT Null
  BEGIN
    INSERT INTO M_履歴_売上区分2
    (  
       [企業CD]
      ,[店舗CD]
      ,[売上区分CD]
      ,[売上区分]
      ,[支払項目名]
      ,[POS区分]
      ,[ﾁｹｯﾄCD]
      ,[優先順位]
      ,[ﾕｰｻﾞID]
      ,[更新日付]
    )
    SELECT
       [企業CD]
      ,[店舗CD]
      ,[売上区分CD]
      ,[売上区分]
      ,[支払項目名]
      ,[POS区分]
      ,[ﾁｹｯﾄCD]
      ,[優先順位]
      ,[ﾕｰｻﾞID]
      ,[更新日付]
    FROM DELETED
  END

GO


