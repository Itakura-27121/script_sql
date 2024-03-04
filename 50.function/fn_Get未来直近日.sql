IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[fn_Get未来直近日]') AND OBJECTPROPERTY(id, N'IsScalarFunction') = 1)
    DROP FUNCTION [dbo].[fn_Get未来直近日]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE FUNCTION [dbo].[fn_Get未来直近日](
     @targetDate  AS DATE
    ,@varMonthDay AS VARCHAR(5)
    ,@bitInclude  AS BIT = 0
)
RETURNS varchar(10)
AS
/************************************************************************
 *  オブジェクト: [fn_Get未来直近日]
 *  機能概要    : 指定日付からの未来直近年月日を返却する
 *  引数        : @targetDate  : 指定日付・システム日付ならばGETDATE()
 *              : @varMonthDay : 指定月日・"MM/dd"形式
 *              : @bitInclude  : 指定日付自体を含む場合1、指定日付を含まない場合0
 *  戻り値      : 未来直近の年月日
 *  備考        : 
 *  更新履歴    : Rev 23.8.18  V2A9-276 有休管理新機能の追加（s-1106） 新規作成 by 吉村
 ************************************************************************/
BEGIN
    RETURN CASE WHEN @bitInclude = 1
    THEN FORMAT(DATEADD(YEAR, (CASE WHEN FORMAT(@targetDate,'MM/dd') <= @varMonthDay THEN 0 ELSE 1 END), FORMAT(@targetDate,'yyyy/') + @varMonthDay),'yyyy/MM/dd')
    ELSE FORMAT(DATEADD(YEAR, (CASE WHEN FORMAT(@targetDate,'MM/dd') < @varMonthDay THEN 0 ELSE 1 END), FORMAT(@targetDate,'yyyy/') + @varMonthDay),'yyyy/MM/dd')
    END
END

GO
