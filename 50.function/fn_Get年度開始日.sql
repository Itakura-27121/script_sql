IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[fn_Get年度開始日]') AND OBJECTPROPERTY(id, N'IsScalarFunction') = 1)
    DROP FUNCTION [dbo].[fn_Get年度開始日]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE FUNCTION [dbo].[fn_Get年度開始日](
     @varNendo       AS VARCHAR(4)
    ,@intKessanTsuki AS INT
    ,@intKessanbi    AS INT
    ,@intNendoFlg    AS INT
    ,@intGetsudoFlg  AS INT
)
RETURNS VARCHAR(10)
AS
/************************************************************************
 *  オブジェクト: [fn_Get年度開始日]
 *  機能概要    : 対象年度の年度開始日取得処理
 *  引数        : @varNendo       : 年度
 *              : @intKessanTsuki : 決算月
 *              : @intKessanbi    : 決算日
 *              : @intNendoFlg    : 年度フラグ
 *              : @intGetsudoFlg  : 月度フラグ
 *  戻り値      : 年度開始日
 *  備考        : fn_GetNendoHanni2と同じロジックをCASE WHENのみに書き換えたもの
 *              : 年度開始日のみを取得
 *  更新履歴    : Rev 23.8.18  V2A9-276 有休管理新機能の追加（s-1106） 新規作成 by 吉村
 ************************************************************************/
BEGIN
    RETURN  CASE
            WHEN @intKessanTsuki = 12 AND @intKessanbi = 99
            THEN FORMAT(CONVERT(DATE, @varNendo + '/01/01'), 'yyyy/MM/dd')
            WHEN @intKessanTsuki = 12 AND @intKessanbi < 99
            THEN FORMAT(DATEADD(DAY, 1, DATEADD(YEAR, -1, DATEADD(MONTH, 1 - @intGetsudoFlg, CONVERT(DATE, @varNendo + '/' + CONVERT(varchar, @intKessanTsuki) + '/' + CONVERT(varchar, @intKessanbi))))), 'yyyy/MM/dd')
            WHEN @intKessanTsuki < 12 AND @intKessanbi = 99
            THEN FORMAT(DATEADD(YEAR, -1 * @intNendoFlg, DATEADD(MONTH, 1, CONVERT(DATE, @varNendo + '/' + CONVERT(varchar, @intKessanTsuki) + '/01'))), 'yyyy/MM/dd')
            ELSE FORMAT(DATEADD(DAY, 1, DATEADD(YEAR, -1 * @intNendoFlg, DATEADD(MONTH, 1 - @intGetsudoFlg, CONVERT(DATE, @varNendo + '/' + CONVERT(varchar, @intKessanTsuki) + '/' + CONVERT(varchar, @intKessanbi))))), 'yyyy/MM/dd')
            END
END

GO
