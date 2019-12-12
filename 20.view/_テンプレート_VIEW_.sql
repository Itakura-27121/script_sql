IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[View_Name]') AND OBJECTPROPERTY(id, N'IsView') = 1)
    DROP VIEW [dbo].[View_Name]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [View_Name]
AS
/************************************************************************
 *  オブジェクト: [View_Name]
 *  備考        : （何かあれば）
 *  更新履歴    : Rev YY.M.D   No.nnn ＸＸＸＸＸＸＸＸＸＸ （修正内容） by （修正者名）
 *              : Rev YY.M.D   No.nnn ＸＸＸＸＸＸＸＸＸＸ （修正内容） by （修正者名）
 ************************************************************************/
    
    SELECT
         CONVERT(varchar(26), '') AS [作成日時]
        ,CONVERT(nvarchar(60), '') AS [AspitID]
        ,CONVERT(numeric(8,0), 0) AS [企業CD]
        ,CONVERT(varchar(50), '') AS [企業名称]
        ,[年月日]
     FROM [Z_年月日] WITH(NOLOCK)
    WHERE [年月日] BETWEEN '2019/01/01' AND '2019/12/31'
    
GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

