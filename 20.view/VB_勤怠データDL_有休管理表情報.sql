IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[VB_勤怠データDL_有休管理表情報]') AND OBJECTPROPERTY(id, N'IsView') = 1)
    DROP VIEW [dbo].[VB_勤怠データDL_有休管理表情報]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [VB_勤怠データDL_有休管理表情報]
AS
/************************************************************************
 *  オブジェクト: [VB_勤怠データDL_有休管理表情報]
 *  備考        : なし
 *  更新履歴    : Rev 24.4.18   V2A9-1023 有休管理新機能の追加（2次）（s-1106） 新規作成 by 松本
 ************************************************************************/
    
    SELECT
          [WB_有休管理表].[作成日時]
        , [WB_有休管理表].[AspitID]
        , JSON_VALUE([W_抽出条件].[オプション条件],'$.nendo') AS 年度
        , [WB_有休管理表].[企業CD]
        , [WB_有休管理表].[企業略称] AS 企業名称
        , [WB_有休管理表].[表示用社員CD] AS 従業員CD
        , [WB_有休管理表].[氏名]
        , [WB_有休管理表].[社員区分]
        , CASE [WB_有休管理表].[社員区分]
          WHEN 0 THEN '社員' 
          WHEN 1 THEN 'パート' 
          WHEN 2 THEN 'アルバイト' 
          ELSE '' 
          END AS 社員区分名
        , [WB_有休管理表].[入社年月日]
        , [WB_有休管理表].[前期有休付与日]
        , [WB_有休管理表].[今期有休付与日]
        , [WB_有休管理表].[前期繰越日数]
        , CASE WHEN [WB_有休管理表].[今期有休付与日] > '' THEN [WB_有休管理表].[今期付与日数] ELSE NULL END AS 今期付与日数
        , [WB_有休管理表].[今期有休取得日数]
        , [WB_有休管理表].[有休残日数]
        , CASE WHEN [WB_有休管理表].[集計期間_開始] > '' THEN [WB_有休管理表].[集計労働日数] ELSE NULL END AS 集計労働日数
        , CASE WHEN [WB_有休管理表].[集計期間_開始] > '' THEN [WB_有休管理表].[集計労働時間] ELSE NULL END AS 集計労働時間
        , [WB_有休管理表].[集計期間_開始]
        , [WB_有休管理表].[集計期間_終了]
        , [WB_有休管理表].[行番号]
     FROM [WB_有休管理表] WITH(NOLOCK)
     LEFT JOIN [W_抽出条件] WITH(NOLOCK)
       ON [W_抽出条件].[作成日時] = [WB_有休管理表].[作成日時]
      AND [W_抽出条件].[AspitID] = [WB_有休管理表].[AspitID]
    
GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

