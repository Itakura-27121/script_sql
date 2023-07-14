IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[fn_Get月度開始日]') AND OBJECTPROPERTY(id, N'IsScalarFunction') = 1)
    DROP FUNCTION [dbo].[fn_Get月度開始日]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE FUNCTION [dbo].[fn_Get月度開始日](
     @varGetsudo    AS VARCHAR(7)
    ,@intKessanbi   AS INT
    ,@intGetsudoFlg AS INT
)
RETURNS VARCHAR(10)
AS
/************************************************************************
 *  オブジェクト: [fn_Get月度開始日]
 *  機能概要    : 対象月度の月度開始日取得処理
 *  引数        : @varGetsudo    : 月度
 *              : @intKessanbi   : 決算日
 *              : @intGetsudoFlg : 月度ﾌﾗｸﾞ
 *  戻り値      : 月度開始日
 *  備考        : fn_GetGetsudoHanni2と同じロジックをCASE WHENのみに書き換えたもの
 *              : 月度開始日のみを取得
 *  更新履歴    : Rev 23.6.26  V2A9-72 FC請求の適格請求書対応（s-1017） by 吉村
 ************************************************************************/
BEGIN
    RETURN  CASE WHEN @intKessanbi = 99
            THEN FORMAT(CONVERT(DATE, @varGetsudo + '/01'), 'yyyy/MM/dd')
            ELSE CASE WHEN @intGetsudoFlg = 0
                 THEN FORMAT(DATEADD(DAY, 1, @varGetsudo + '/' + CONVERT(varchar, @intKessanbi)), 'yyyy/MM/dd')
                 ELSE FORMAT(DATEADD(MONTH, -1, DATEADD(DAY, 1, @varGetsudo + '/' + CONVERT(varchar, @intKessanbi))), 'yyyy/MM/dd')
                 END
            END
END

GO
