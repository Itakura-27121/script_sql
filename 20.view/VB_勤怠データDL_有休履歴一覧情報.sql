IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[VB_勤怠データDL_有休履歴一覧情報]') AND OBJECTPROPERTY(id, N'IsView') = 1)
    DROP VIEW [dbo].[VB_勤怠データDL_有休履歴一覧情報]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [VB_勤怠データDL_有休履歴一覧情報]
AS
/************************************************************************
 *  オブジェクト: [VB_勤怠データDL_有休履歴一覧情報]
 *  備考        : なし
 *  更新履歴    : Rev 24.4.18   V2A9-1023 有休管理新機能の追加（2次）（s-1106） 新規作成 by 松本
 ************************************************************************/
    
    SELECT
         [WB_有休履歴一覧情報].[作成日時]
        ,[WB_有休履歴一覧情報].[AspitID]
        ,[WB_有休履歴一覧情報].[行番号]
        ,[WB_有休履歴一覧情報].[企業CD]
        ,[WB_有休履歴一覧情報].[企業名称]
        ,[WB_有休履歴一覧情報].[表示用社員CD] AS 従業員CD
        ,[WB_有休履歴一覧情報].[氏名]
        ,[WB_有休履歴一覧情報].[社員区分]
        ,[WB_有休履歴一覧情報].[ステータス名称]
        ,[WB_有休履歴一覧情報].[年月日]
        ,[WB_有休履歴一覧情報].[付与日数]
        ,[WB_有休履歴一覧情報].[失効日数]
        ,[WB_有休履歴一覧情報].[消化日数]
        ,[WB_有休履歴一覧情報].[今期残日数]
        ,[WB_有休履歴一覧情報].[前期残日数]
        ,[WB_有休履歴一覧情報].[処理日時]
     FROM [WB_有休履歴一覧情報] WITH(NOLOCK)
    
GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

