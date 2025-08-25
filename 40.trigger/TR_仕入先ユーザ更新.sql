IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[TR_仕入先ユーザ更新]') AND OBJECTPROPERTY(id, N'IsTrigger') = 1)
    DROP TRIGGER [dbo].[TR_仕入先ユーザ更新]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE TRIGGER [dbo].[TR_仕入先ユーザ更新]
    ON [dbo].[M_ユーザ]
    FOR INSERT,UPDATE
AS
/************************************************************************
 *  オブジェクト: [TR_仕入先ユーザ更新]
 *  機能概要    : M_ユーザ登録/更新時、T_WF_得意先特別条件情報の仕入先担当者CDを更新する
 *  備考        : 
 *  更新履歴    : Rev 25.8.22  V2A9-415 V2A9-415 得意先特別条件設定を利用したリベート管理機能開発（s-1179） by 森口
 ************************************************************************/

DECLARE @varSysDateTime varchar(19) /* ｼｽﾃﾑ日付[yyyy/mm/dd hh:MM:ss] */
DECLARE @KigyoCode int

    SET @varSysDateTime = REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')	/* ｼｽﾃﾑ日付[yyyy/mm/dd]取得 */

    SET @KigyoCode = NULL

    SELECT @KigyoCode = 企業CD
      FROM INSERTED
     WHERE 利用者区分 = 2

    IF @KigyoCode IS NOT Null
    BEGIN
        /* INSERTEDテーブルからデータ取得して登録 */
        UPDATE [T_WF_得意先特別条件情報]
           SET 仕入先担当者CD = INSERTED.ﾕｰｻﾞID
             , ステータスCD = 2
             , ﾕｰｻﾞID = 'TRIGGER'
             , 更新日付 = @varSysDateTime
          FROM [T_WF_得意先特別条件情報]
         INNER JOIN INSERTED
                 ON [T_WF_得意先特別条件情報].[仕入先CD] = INSERTED.企業CD
                AND [T_WF_得意先特別条件情報].[仕入先通知メールアドレス] = INSERTED.ﾒｰﾙｱﾄﾞﾚｽ
                AND INSERTED.利用者区分 = 2
         WHERE ([T_WF_得意先特別条件情報].[仕入先担当者CD] IS NULL OR [T_WF_得意先特別条件情報].[仕入先担当者CD] = '')
           AND [T_WF_得意先特別条件情報].[ステータスCD] = 1
    END
GO
