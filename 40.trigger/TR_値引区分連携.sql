USE [aspit]
GO

/****** Object:  Trigger [dbo].[TR_値引区分連携]    Script Date: 2016/07/14 21:53:02 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TRIGGER [dbo].[TR_値引区分連携]
ON 	[dbo].[M_値引区分連携]
FOR UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_値引区分連携
■	版数		:	001
■	機能概要	:	M_値引区分連携変更時の履歴保持対応
■	備考		:
■	更新履歴	: 	2015/12/24 	新規作成 by 八太
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
DECLARE @Kigyo int

	SET @Kigyo = Null
	
  SELECT @Kigyo  = DELETED.企業CD 
  FROM  DELETED LEFT JOIN INSERTED
    ON  DELETED.企業CD     = INSERTED.企業CD
    AND DELETED.店舗CD     = INSERTED.店舗CD
    AND DELETED.値引区分CD = INSERTED.値引区分CD
  WHERE
       DELETED.[企業CD]                 <> INSERTED.[企業CD]
    OR DELETED.[店舗CD]                 <> INSERTED.[店舗CD]
    OR DELETED.[値引区分CD]             <> INSERTED.[値引区分CD]
    OR DELETED.[外部システム値引コード] <> INSERTED.[外部システム値引コード]
    OR DELETED.[ﾕｰｻﾞID]                 <> INSERTED.[ﾕｰｻﾞID]
    OR DELETED.[更新日付]               <> INSERTED.[更新日付]
    OR INSERTED.[企業CD] IS NULL 
		 
  IF @Kigyo IS NOT Null
  BEGIN
    INSERT INTO M_履歴_値引区分連携
    (  
       [企業CD]
      ,[店舗CD]
      ,[値引区分CD]
      ,[外部システム値引コード]
      ,[ﾕｰｻﾞID]
      ,[更新日付]
    )
    SELECT
       [企業CD]
      ,[店舗CD]
      ,[値引区分CD]
      ,[外部システム値引コード]
      ,[ﾕｰｻﾞID]
      ,[更新日付]
    FROM DELETED
  END

GO


