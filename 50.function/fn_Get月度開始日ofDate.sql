IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[fn_Get月度開始日ofDate]') AND OBJECTPROPERTY(id, N'IsScalarFunction') = 1)
    DROP FUNCTION [dbo].[fn_Get月度開始日ofDate]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE FUNCTION [dbo].[fn_Get月度開始日ofDate](
     @varDate       AS varchar(10)
    ,@intShimeDay   AS INT
)
RETURNS VARCHAR(10)
AS
/************************************************************************
 *  オブジェクト: [fn_Get月度開始日ofDate]
 *  機能概要    : 対象年月日の月度開始日取得処理
 *  引数        : @varDate       : 年月日
 *              : @intShimeDay   : 締日（決算日）
 *  戻り値      : 月度開始日
 *  備考        : PHPのGetsudoTrait::getGetsudoDateByDate()を参考
 *  更新履歴    : Rev 23.8.18  V2A9-276 有休管理新機能の追加（s-1106） 新規作成 by 吉村
 ************************************************************************/
BEGIN
    RETURN CASE WHEN @intShimeDay = 99
           THEN LEFT(@varDate, 8) + '01'
           ELSE CASE WHEN DATEPART(DAY, @varDate) <= @intShimeDay
                THEN FORMAT(DATEADD(DAY, 1, DATEADD(MONTH, -1, LEFT(@varDate, 8) + CONVERT(varchar, @intShimeDay))), 'yyyy/MM/dd')
                ELSE FORMAT(DATEADD(DAY, 1, LEFT(@varDate, 8) + CONVERT(varchar, @intShimeDay)), 'yyyy/MM/dd')
                END
           END
END

GO
