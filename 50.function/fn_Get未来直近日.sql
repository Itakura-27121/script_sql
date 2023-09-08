IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[fn_Get未来直近日]') AND OBJECTPROPERTY(id, N'IsScalarFunction') = 1)
    DROP FUNCTION [dbo].[fn_Get未来直近日]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE FUNCTION [dbo].[fn_Get未来直近日](
     @varMonthDay AS VARCHAR(5)
)
RETURNS varchar(10)
AS
/************************************************************************
 *  オブジェクト: [fn_Get未来直近日]
 *  機能概要    : 指定月日の未来直近の年月日を返却する
 *  引数        : @varMonthDay : 指定月日・"MM/dd"形式
 *  戻り値      : 未来直近の年月日
 *  備考        : 
 *  更新履歴    : Rev 23.8.18  V2A9-276 有休管理新機能の追加（s-1106） 新規作成 by 吉村
 ************************************************************************/
BEGIN
    RETURN FORMAT(DATEADD(YEAR, (CASE WHEN FORMAT(GETDATE(),'MM/dd') <= @varMonthDay THEN 0 ELSE 1 END), FORMAT(GETDATE(),'yyyy/') + @varMonthDay),'yyyy/MM/dd')
END

GO
