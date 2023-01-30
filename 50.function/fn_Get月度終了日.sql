IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[fn_Get月度終了日]') AND OBJECTPROPERTY(id, N'IsScalarFunction') = 1)
    DROP FUNCTION [dbo].[fn_Get月度終了日]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE FUNCTION [dbo].[fn_Get月度終了日](
     @varGetsudo    AS VARCHAR(7)
    ,@intKessanbi   AS INT
    ,@intGetsudoFlg AS INT
)
RETURNS VARCHAR(10)
AS
/************************************************************************
 *  オブジェクト: [fn_Get月度終了日]
 *  機能概要    : 対象月度の月度終了日取得処理
 *  引数        : @varGetsudo    : 月度
 *              : @intKessanbi   : 決算日
 *              : @intGetsudoFlg : 月度ﾌﾗｸﾞ
 *  戻り値      : 月度終了日
 *  備考        : fn_GetGetsudoHanni2と同じロジックをCASE WHENのみに書き換えたもの
 *              : 月度終了日のみを取得
 *  更新履歴    : Rev 23.1.13   V2A9-398 棚卸関連機能の改修（s-1172）※先行着手分 吉村
 ************************************************************************/
BEGIN
    RETURN  CASE WHEN @intKessanbi = 99
            THEN FORMAT(DATEADD(DAY, -1, DATEADD(MONTH, 1, @varGetsudo + '/01')), 'yyyy/MM/dd')
            ELSE CASE WHEN @intGetsudoFlg = 0
                 THEN FORMAT(DATEADD(MONTH, 1, @varGetsudo + '/' + CONVERT(varchar, @intKessanbi)), 'yyyy/MM/dd')
                 ELSE FORMAT(CONVERT(DATE, @varGetsudo + '/' + CONVERT(varchar, @intKessanbi)), 'yyyy/MM/dd')
                 END
            END
END

GO
