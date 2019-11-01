USE [aspit]
GO

/****** Object:  Trigger [dbo].[TR_AirTriq管理対象]    Script Date: 2016/07/14 21:51:54 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TRIGGER [dbo].[TR_AirTriq管理対象]
ON 	[dbo].[Z_AirTriq管理対象]
FOR UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_AirTriq管理対象
■	版数		:	001
■	機能概要	:	Z_AirTriq管理対象更新時の履歴保持対応
■	備考		:
■	更新履歴	: 	2015/12/24 	新規作成 by 八太
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
DECLARE @Kigyo int

	SET @Kigyo = Null
	
  SELECT @Kigyo  = DELETED.企業CD 
  FROM  DELETED LEFT JOIN INSERTED
    ON  DELETED.処理ｸﾞﾙｰﾌﾟ        = INSERTED.処理ｸﾞﾙｰﾌﾟ
    AND DELETED.企業CD            = INSERTED.企業CD
    AND DELETED.AirTriqﾃﾞｨﾚｸﾄﾘﾊﾟｽ = INSERTED.AirTriqﾃﾞｨﾚｸﾄﾘﾊﾟｽ
  WHERE
       DELETED.[処理ｸﾞﾙｰﾌﾟ]        <> INSERTED.[処理ｸﾞﾙｰﾌﾟ]
    OR DELETED.[企業CD]            <> INSERTED.[企業CD]
    OR DELETED.[店舗CD]            <> INSERTED.[店舗CD]
    OR DELETED.[AirTriqﾃﾞｨﾚｸﾄﾘﾊﾟｽ] <> INSERTED.[AirTriqﾃﾞｨﾚｸﾄﾘﾊﾟｽ]
    OR DELETED.[Aspitﾃﾞｨﾚｸﾄﾘﾊﾟｽ]   <> INSERTED.[Aspitﾃﾞｨﾚｸﾄﾘﾊﾟｽ]
    OR DELETED.[ﾕｰｻﾞID]            <> INSERTED.[ﾕｰｻﾞID]
    OR DELETED.[ﾊﾟｽﾜｰﾄﾞ]           <> INSERTED.[ﾊﾟｽﾜｰﾄﾞ]
   	OR INSERTED.[企業CD] IS NULL 
	  
  IF @Kigyo IS NOT Null
  BEGIN
    INSERT INTO Z_履歴_AirTriq管理対象
    (  
       [処理ｸﾞﾙｰﾌﾟ]
      ,[企業CD]
      ,[店舗CD]
      ,[AirTriqﾃﾞｨﾚｸﾄﾘﾊﾟｽ]
      ,[Aspitﾃﾞｨﾚｸﾄﾘﾊﾟｽ]
      ,[ﾕｰｻﾞID]
      ,[ﾊﾟｽﾜｰﾄﾞ]
    )
    SELECT
       [処理ｸﾞﾙｰﾌﾟ]
      ,[企業CD]
      ,[店舗CD]
      ,[AirTriqﾃﾞｨﾚｸﾄﾘﾊﾟｽ]
      ,[Aspitﾃﾞｨﾚｸﾄﾘﾊﾟｽ]
      ,[ﾕｰｻﾞID]
      ,[ﾊﾟｽﾜｰﾄﾞ]
    FROM DELETED
  END

GO


