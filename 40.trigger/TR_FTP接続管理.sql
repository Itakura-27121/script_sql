USE [aspit]
GO

/****** Object:  Trigger [dbo].[TR_FTP接続管理]    Script Date: 2016/07/14 21:48:51 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TRIGGER [dbo].[TR_FTP接続管理]
ON 	[dbo].[MNT_FTP接続管理]
FOR UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_FTP接続管理
■	版数		:	001
■	機能概要	:	MNT_FTP接続管理更新時の履歴保持対応
■	備考		:
■	更新履歴	: 	2015/12/24 	新規作成 by 八太
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
DECLARE @Kigyo int

	SET @Kigyo = Null
	
  SELECT @Kigyo  = DELETED.企業CD 
  FROM  DELETED LEFT JOIN INSERTED
    ON  DELETED.起動区分 = INSERTED.起動区分
    AND DELETED.方向     = INSERTED.方向
    AND DELETED.企業CD   = INSERTED.企業CD
    AND DELETED.店舗CD   = INSERTED.店舗CD
    AND DELETED.通番     = INSERTED.通番
  WHERE
       DELETED.[起動区分]             <> INSERTED.[起動区分]
    OR DELETED.[方向]                 <> INSERTED.[方向]
    OR DELETED.[企業CD]               <> INSERTED.[企業CD]
    OR DELETED.[店舗CD]               <> INSERTED.[店舗CD]
    OR DELETED.[通番]                 <> INSERTED.[通番]
    OR DELETED.[FTP_IPｱﾄﾞﾚｽ]          <> INSERTED.[FTP_IPｱﾄﾞﾚｽ]
    OR DELETED.[FTP_ﾕｰｻﾞID]           <> INSERTED.[FTP_ﾕｰｻﾞID]
    OR DELETED.[FTP_ﾊﾟｽﾜｰﾄﾞ]          <> INSERTED.[FTP_ﾊﾟｽﾜｰﾄﾞ]
    OR DELETED.[FTP_ﾌｫﾙﾀﾞﾊﾟｽ]         <> INSERTED.[FTP_ﾌｫﾙﾀﾞﾊﾟｽ]
    OR DELETED.[ﾛｰｶﾙﾌｫﾙﾀﾞﾊﾟｽ]         <> INSERTED.[ﾛｰｶﾙﾌｫﾙﾀﾞﾊﾟｽ]
    OR DELETED.[対象ﾌｧｲﾙ名]           <> INSERTED.[対象ﾌｧｲﾙ名]
    OR DELETED.[保存ﾌｧｲﾙ名]           <> INSERTED.[保存ﾌｧｲﾙ名]
    OR DELETED.[ﾊﾞｯｸｱｯﾌﾟ処理区分]     <> INSERTED.[ﾊﾞｯｸｱｯﾌﾟ処理区分]
    OR DELETED.[ﾁｪｯｸﾌｧｲﾙ拡張子]       <> INSERTED.[ﾁｪｯｸﾌｧｲﾙ拡張子]
    OR DELETED.[取得ﾌｧｲﾙ拡張子]       <> INSERTED.[取得ﾌｧｲﾙ拡張子]
    OR DELETED.[処理可能時間開始時刻] <> INSERTED.[処理可能時間開始時刻]
    OR DELETED.[転送モード]           <> INSERTED.[転送モード]
    OR DELETED.[経路CD]               <> INSERTED.[経路CD]
    OR DELETED.[ﾕｰｻﾞID]               <> INSERTED.[ﾕｰｻﾞID]
    OR DELETED.[更新日付]             <> INSERTED.[更新日付]
  
  IF @Kigyo IS NOT Null
  BEGIN
    INSERT INTO MNT_履歴_FTP接続管理
    (  
       [起動区分]
      ,[方向]
      ,[企業CD]
      ,[店舗CD]
      ,[通番]
      ,[FTP_IPｱﾄﾞﾚｽ]
      ,[FTP_ﾕｰｻﾞID]
      ,[FTP_ﾊﾟｽﾜｰﾄﾞ]
      ,[FTP_ﾌｫﾙﾀﾞﾊﾟｽ]
      ,[ﾛｰｶﾙﾌｫﾙﾀﾞﾊﾟｽ]
      ,[対象ﾌｧｲﾙ名]
      ,[保存ﾌｧｲﾙ名]
      ,[ﾊﾞｯｸｱｯﾌﾟ処理区分]
      ,[ﾁｪｯｸﾌｧｲﾙ拡張子]
      ,[取得ﾌｧｲﾙ拡張子]
      ,[処理可能時間開始時刻]
      ,[転送モード]
      ,[経路CD]
      ,[ﾕｰｻﾞID]
      ,[更新日付]
    )
    SELECT
       [起動区分]
      ,[方向]
      ,[企業CD]
      ,[店舗CD]
      ,[通番]
      ,[FTP_IPｱﾄﾞﾚｽ]
      ,[FTP_ﾕｰｻﾞID]
      ,[FTP_ﾊﾟｽﾜｰﾄﾞ]
      ,[FTP_ﾌｫﾙﾀﾞﾊﾟｽ]
      ,[ﾛｰｶﾙﾌｫﾙﾀﾞﾊﾟｽ]
      ,[対象ﾌｧｲﾙ名]
      ,[保存ﾌｧｲﾙ名]
      ,[ﾊﾞｯｸｱｯﾌﾟ処理区分]
      ,[ﾁｪｯｸﾌｧｲﾙ拡張子]
      ,[取得ﾌｧｲﾙ拡張子]
      ,[処理可能時間開始時刻]
      ,[転送モード]
      ,[経路CD]
      ,[ﾕｰｻﾞID]
      ,[更新日付]
    FROM DELETED
  END

GO


