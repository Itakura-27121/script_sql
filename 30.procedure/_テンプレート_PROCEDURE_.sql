IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[Procedure_Name]') AND OBJECTPROPERTY(id, N'IsProcedure') = 1)
    DROP PROCEDURE [dbo].[Procedure_Name]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[Procedure_Name]
     @intType AS int
AS
/************************************************************************
 *  オブジェクト: [Procedure_Name]
 *  機能概要    : （機能の概要を一行で）
 *  引数        : （引数名） : （引数の説明）
 *              : （引数名） : （引数の説明）
 *  戻り値      : （戻り値の説明）
 *  備考        : （何かあれば）
 *  更新履歴    : Rev YY.M.D   No.nnn ＸＸＸＸＸＸＸＸＸＸ （修正内容） by （修正者名）
 *              : Rev YY.M.D   No.nnn ＸＸＸＸＸＸＸＸＸＸ （修正内容） by （修正者名）
 ************************************************************************/
BEGIN
    DECLARE @sqlQuery   AS NVARCHAR(MAX)  -- SQL文
    DECLARE @sqlParmDef AS NVARCHAR(MAX)  -- SQLパラメータ定義
    
    IF @intType = 0 Or @intType = 1
    BEGIN
        SET @sqlQuery = ''
        SET @sqlQuery = @sqlQuery + 'SELECT'
        SET @sqlQuery = @sqlQuery + ' [Z_年月日].[年月日]'
        SET @sqlQuery = @sqlQuery + ',[Z_年月日].[曜日区分]'
        SET @sqlQuery = @sqlQuery + ',[Z_年月日].[休日区分]'
        SET @sqlQuery = @sqlQuery + ' FROM [Z_年月日] WITH(NOLOCK)'
        SET @sqlQuery = @sqlQuery + ' WHERE [Z_年月日].[年月日] BETWEEN @varTargetDateFrom AND CONVERT(varchar, GETDATE(), 111)'
        
        SET @sqlParmDef = N'@varTargetDateFrom varchar(10)'
        
        --SELECT @sqlQuery AS [SQL文],@sqlParmDef AS [SQLパラメータ定義]
        EXEC sp_executesql @sqlQuery, @sqlParmDef, '2019/12/01'
    END
    
    RETURN 0
END

GO
