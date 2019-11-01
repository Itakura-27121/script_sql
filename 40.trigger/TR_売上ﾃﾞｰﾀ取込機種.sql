USE [aspit]
GO

/****** Object:  Trigger [dbo].[TR_売上ﾃﾞｰﾀ取込機種]    Script Date: 2016/07/14 21:54:53 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE  TRIGGER [dbo].[TR_売上ﾃﾞｰﾀ取込機種]
ON 	[dbo].[M_売上ﾃﾞｰﾀ取込機種]
FOR UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_売上ﾃﾞｰﾀ取込機種
■	版数		:	001
■	機能概要	:	M_売上ﾃﾞｰﾀ取込機種 変更時の履歴保持対応
■	備考		:
■	更新履歴	: 	2015/12/24 	新規作成 by 八太
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
DECLARE @Maker int

	SET @Maker = Null
	
  SELECT @Maker  = DELETED.ﾒｰｶｰCD
  FROM  DELETED LEFT JOIN INSERTED
    ON  DELETED.ﾒｰｶｰCD    = INSERTED.ﾒｰｶｰCD
    AND DELETED.POS機種名 = INSERTED.POS機種名
  WHERE
       DELETED.[ﾒｰｶｰCD]    <> INSERTED.[ﾒｰｶｰCD]
    OR DELETED.[POS機種名] <> INSERTED.[POS機種名]
    OR DELETED.[表示順]    <> INSERTED.[表示順]
    OR DELETED.[ﾕｰｻﾞID]    <> INSERTED.[ﾕｰｻﾞID]
    OR DELETED.[更新日付]  <> INSERTED.[更新日付]
  	OR INSERTED.[ﾒｰｶｰCD] IS NULL

  IF @Maker IS NOT Null
  BEGIN
    INSERT INTO M_履歴_売上ﾃﾞｰﾀ取込機種
    (  
       [ﾒｰｶｰCD]
      ,[POS機種名]
      ,[表示順]
      ,[ﾕｰｻﾞID]
      ,[更新日付]
    )
    SELECT
       [ﾒｰｶｰCD]
      ,[POS機種名]
      ,[表示順]
      ,[ﾕｰｻﾞID]
      ,[更新日付]
    FROM DELETED
  END

GO


