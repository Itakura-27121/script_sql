USE [aspit]
GO

/****** Object:  Trigger [dbo].[TR_売上ﾃﾞｰﾀ取込_税種類設定]    Script Date: 2016/07/14 21:54:16 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

DROP  TRIGGER [dbo].[TR_売上ﾃﾞｰﾀ取込_税種類設定]
GO

CREATE TRIGGER [dbo].[TR_売上ﾃﾞｰﾀ取込_税種類設定]
ON   [dbo].[M_売上ﾃﾞｰﾀ取込_税種類設定]
FOR UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■  関数名    :  TR_売上ﾃﾞｰﾀ取込_税種類設定
■  機能概要  :  M_売上ﾃﾞｰﾀ取込_税種類設定の履歴保持対応
■  備考      :
■  更新履歴  :  Rev 19.8.22  No.18_015 軽減税率対応(s-57) - ⑥売上管理 新規作成 by 吉村み
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
DECLARE @Kigyo int

  SET @Kigyo = Null
  
  SELECT @Kigyo  = DELETED.企業CD 
  FROM  DELETED LEFT JOIN INSERTED
    ON  DELETED.企業CD   = INSERTED.企業CD
    AND DELETED.店舗CD   = INSERTED.店舗CD
    AND DELETED.POS種別  = INSERTED.POS種別
	AND DELETED.税種類CD = INSERTED.税種類CD
  WHERE
       DELETED.[企業CD]         <> INSERTED.[企業CD]
    OR DELETED.[店舗CD]         <> INSERTED.[店舗CD]
    OR DELETED.[POS種別]        <> INSERTED.[POS種別]
    OR DELETED.[税種類CD]       <> INSERTED.[税種類CD]
	OR DELETED.[税種類名称]     <> INSERTED.[税種類名称]
	OR DELETED.[消費税区分]     <> INSERTED.[消費税区分]
	OR DELETED.[消費税率区分]   <> INSERTED.[消費税率区分]
	OR DELETED.[新消費税区分]   <> INSERTED.[新消費税区分]
	OR DELETED.[新消費税率区分] <> INSERTED.[新消費税率区分]
    OR DELETED.[ﾕｰｻﾞID]         <> INSERTED.[ﾕｰｻﾞID]
    OR DELETED.[更新日付]       <> INSERTED.[更新日付] 
   	OR INSERTED.[企業CD] IS NULL 
  IF @Kigyo IS NOT Null
  BEGIN
    INSERT INTO M_履歴_売上ﾃﾞｰﾀ取込_税種類設定
    (  [企業CD]
      ,[店舗CD]
      ,[POS種別]
	  ,[税種類CD]
	  ,[税種類名称]
	  ,[消費税区分]
	  ,[消費税率区分]
	  ,[新消費税区分]
	  ,[新消費税率区分]
      ,[ﾕｰｻﾞID]
      ,[更新日付]
    )
    SELECT
       [企業CD]
      ,[店舗CD]
      ,[POS種別]
	  ,[税種類CD]
	  ,[税種類名称]
	  ,[消費税区分]
	  ,[消費税率区分]
	  ,[新消費税区分]
	  ,[新消費税率区分]
      ,[ﾕｰｻﾞID]
      ,[更新日付]
    FROM DELETED
  END
GO