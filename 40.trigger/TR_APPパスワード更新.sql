IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[TR_APPパスワード更新]') AND OBJECTPROPERTY(id, N'IsTrigger') = 1)
    DROP TRIGGER [dbo].[TR_APPパスワード更新]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE TRIGGER [dbo].[TR_APPパスワード更新]
    ON [dbo].[M_APPパスワード]
    FOR UPDATE,DELETE
AS
/************************************************************************
 *  オブジェクト: [TR_APPパスワード更新]
 *  機能概要    : アプリパスワード変更時、履歴テーブルにデータを登録する
 *  備考        : 
 *  更新履歴    : Rev 23.9.10  【保守対応】V2A9-888 勤怠シフトアプリのパスワード初期化・変更時の処理追加対応（help-9243、help-9739） by 松尾
 ************************************************************************/
BEGIN
    /* DELETEDテーブルからデータ取得して登録 */
    INSERT INTO [M_APPパスワード変更履歴]
    (
         [変更日時]
        ,[企業CD]
        ,[社員CD]
        ,[ユーザID]
        ,[更新日付]
    )
    SELECT
         FORMAT(SYSDATETIME(), 'yyyy/MM/dd HH:mm:ss.ffffff') AS 変更日時
        ,[企業CD]
        ,[社員CD]
        ,[ユーザID]
        ,[更新日付]
    FROM DELETED
END

GO
