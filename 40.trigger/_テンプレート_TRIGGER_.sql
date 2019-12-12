IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[Trigger_Name]') AND OBJECTPROPERTY(id, N'IsTrigger') = 1)
    DROP TRIGGER [dbo].[Trigger_Name]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE TRIGGER [dbo].[Trigger_Name]
    ON [dbo].[Z_プロトタイプ設定]
    FOR UPDATE,DELETE
AS
/************************************************************************
 *  オブジェクト: [Trigger_Name]
 *  機能概要    : （機能の概要を一行で）
 *  備考        : （何かあれば）
 *  更新履歴    : Rev YY.M.D   No.nnn ＸＸＸＸＸＸＸＸＸＸ （修正内容） by （修正者名）
 *              : Rev YY.M.D   No.nnn ＸＸＸＸＸＸＸＸＸＸ （修正内容） by （修正者名）
 ************************************************************************/
BEGIN
    /* DELETEDテーブルからデータ取得して登録 */
    INSERT INTO [Z_履歴_プロトタイプ設定]
    (
         [ID]
        ,[名称検索可否]
        ,[数量最小値]
        ,[数量最大値]
        ,[ﾕｰｻﾞID]
        ,[更新日付]
    )
    SELECT
         [ID]
        ,[名称検索可否]
        ,[数量最小値]
        ,[数量最大値]
        ,[ﾕｰｻﾞID]
        ,[更新日付]
    FROM DELETED
END

GO
