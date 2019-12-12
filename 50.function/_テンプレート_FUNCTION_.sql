IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[Function_Name]') AND OBJECTPROPERTY(id, N'IsScalarFunction') = 1)
    DROP FUNCTION [dbo].[Function_Name]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE FUNCTION [dbo].[Function_Name](
     @intType AS int
    ,@varDate AS varchar(10)
)
RETURNS varchar(10)
AS
/************************************************************************
 *  オブジェクト: [Function_Name]
 *  機能概要    : （機能の概要を一行で）
 *  引数        : （引数名） : （引数の説明）
 *              : （引数名） : （引数の説明）
 *  戻り値      : （戻り値の説明）
 *  備考        : （何かあれば）
 *  更新履歴    : Rev YY.M.D   No.nnn ＸＸＸＸＸＸＸＸＸＸ （修正内容） by （修正者名）
 *              : Rev YY.M.D   No.nnn ＸＸＸＸＸＸＸＸＸＸ （修正内容） by （修正者名）
 ************************************************************************/
BEGIN
    DECLARE @varResult AS varchar(10)
    
    IF @intType = 0
    BEGIN
        SET @varResult = LEFT(@varDate, 7) + '/01'
    END
    ELSE IF @intType = 1
    BEGIN
        SET @varResult = CONVERT(varchar, DATEADD(DAY, -1, DATEADD(MONTH, 1, LEFT(@varDate, 7) + '/01')), 111)
    END
    ELSE
    BEGIN
        SET @varResult = @varDate
    END
    
    RETURN @varResult
END

GO
