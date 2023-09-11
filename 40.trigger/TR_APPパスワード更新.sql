SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP TRIGGER TR_APPパスワード更新
GO

CREATE TRIGGER TR_APPパスワード更新
ON M_APPパスワード
FOR INSERT,UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_APPパスワード更新
■	機能概要	:	アプリパスワード変更時、履歴テーブルにデータを登録する
■	備考		:
■	更新履歴	: 	Rev 23.9.10  【保守対応】V2A9-888 勤怠シフトアプリのパスワード初期化・変更時の処理追加対応（help-9243、help-9739） by 松尾
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

/* システム日付 */
DECLARE @varSystemDateTime	varchar(26)
SET @varSystemDateTime = FORMAT(SYSDATETIME(), 'yyyy/MM/dd HH:mm:ss.ffffff')

/* 削除された情報 */
DECLARE @numDeleteKigyoCode numeric(8, 0)
DECLARE @numDeleteShainCode numeric(8, 0)
DECLARE @varDeletePasswordHash varchar(255)
DECLARE @varDeleteUserId nvarchar(9)
DECLARE @varDeleteUpdateDateTime nvarchar(19)

SET @numDeleteKigyoCode = Null
SELECT @numDeleteKigyoCode = [企業CD]
      ,@numDeleteShainCode = [社員CD]
      ,@varDeletePasswordHash = [パスワードハッシュ]
      ,@varDeleteUserId = [ユーザID]
      ,@varDeleteUpdateDateTime = [更新日付]
  FROM DELETED

/* 登録された情報 */
DECLARE @numInsertKigyoCode numeric(8, 0)
DECLARE @numInsertShainCode numeric(8, 0)
DECLARE @varInsertPasswordHash varchar(255)
DECLARE @varInsertUserId nvarchar(9)
DECLARE @varInsertUpdateDateTime nvarchar(19)

SET @numInsertKigyoCode = Null
SELECT @numInsertKigyoCode = [企業CD]
      ,@numInsertShainCode = [社員CD]
      ,@varInsertPasswordHash = [パスワードハッシュ]
      ,@varInsertUserId = [ユーザID]
      ,@varInsertUpdateDateTime = [更新日付]
  FROM INSERTED

IF @numDeleteKigyoCode Is Not Null
BEGIN
	/* 削除履歴の登録（UPDATEの場合、更新前のデータ） */
	INSERT INTO [M_APPパスワード変更履歴]
	VALUES ( @varSystemDateTime
	        ,1 --削除フラグ
	        ,@numDeleteKigyoCode
	        ,@numDeleteShainCode
	        ,@varDeletePasswordHash
	        ,@varDeleteUserId
	        ,@varDeleteUpdateDateTime
	       )
END

IF @numInsertKigyoCode Is Not Null
BEGIN
	/* 登録履歴の登録（UPDATEの場合、更新後のデータ） */
	INSERT INTO [M_APPパスワード変更履歴]
	VALUES ( @varSystemDateTime
	        ,0 --削除フラグ
	        ,@numInsertKigyoCode
	        ,@numInsertShainCode
	        ,@varInsertPasswordHash
	        ,@varInsertUserId
	        ,@varInsertUpdateDateTime
	       )
END

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
