IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[TR_勤怠再計算処理終了]') AND OBJECTPROPERTY(id, N'IsTrigger') = 1)
    DROP TRIGGER [dbo].[TR_勤怠再計算処理終了]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE TRIGGER [dbo].[TR_勤怠再計算処理終了] 
   ON [dbo].[B_勤怠実績計算処理管理]
   FOR UPDATE
AS
/************************************************************************
 *  オブジェクト: [TR_勤怠再計算処理終了]
 *  機能概要    : TBP330での勤怠共通処理呼出前（StartTime）と勤怠共通処理終了後（EndTime）を記録する
 *  備考        : ・[B_勤怠実績計算処理管理].[処理開始日時]は、①勤怠共通処理呼出前にシステム日時に更新され、②勤怠共通処理終了後に''に更新される動きである
 *              : ・当トリガーは上記の②に連動して動く想定
 *              : ・現状、[B_勤怠実績計算処理管理]の登録・更新はTBP330からのみされるので、実質TBP330用。
 *              : ・TBP330が同一企業に対し二重起動された場合は先勝ちになる（後から起動された方のStartTimeとEndTimeは記録されない）可能性がある
 *  更新履歴    : Rev 25.10.10 V2A9-1271 打刻消失検知対応（help-14636） by 松本
 ************************************************************************/
DECLARE @StartTime nvarchar(19) /* [B_勤怠実績計算処理管理].[処理開始日時]（yyyy/MM/dd HH:mm:ss） */
SET @StartTime = ''
SELECT @StartTime = [処理開始日時] FROM DELETED

IF @StartTime <> ''
BEGIN
    INSERT INTO [L_再計算実行履歴] (
        [操作日時]
       ,[企業CD]
       ,[StartTime]
       ,[EndTime]
    )
    SELECT
        FORMAT(SYSDATETIME(), 'yyyy/MM/dd HH:mm:ss.ffffff') AS 操作日時
       ,[企業CD]
       ,[処理開始日時] AS StartTime
       ,FORMAT(GETDATE(), 'yyyy/MM/dd HH:mm:ss') AS EndTime
    FROM DELETED
END

GO
