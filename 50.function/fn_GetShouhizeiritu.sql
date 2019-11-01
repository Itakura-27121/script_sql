if exists (select * from dbo.sysobjects where id = object_id(N'[fn_GetShouhizeiritu]') and OBJECTPROPERTY(id, N'IsScalarFunction') = 1)
DROP FUNCTION fn_GetShouhizeiritu
GO

SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS OFF
GO

CREATE FUNCTION fn_GetShouhizeiritu(
     @vcrDate varchar(10)
)
RETURNS INT
AS
/************************************************************************
 *  オブジェクト    : スカラー値関数
 *  関数名          : dbo.fn_GetShouhizeiritu
 *  機能概要        : 消費税率を取得する
 *  引数            : vcrDate    : 日付
 *  戻値            : 消費税率
 *  備考            : 
 *  更新履歴        : Rev 12.6.19 新規作成 by 田坂
 ************************************************************************/
BEGIN
DECLARE @Shouhizeiritu INT

    SELECT
        @Shouhizeiritu = CASE 
                             WHEN M_ｺﾝﾄﾛｰﾙ.新消費税開始日 <= @vcrDate
                             THEN M_ｺﾝﾄﾛｰﾙ.新消費税率 
                             ELSE M_ｺﾝﾄﾛｰﾙ.旧消費税率 
                             END
                         FROM
                             M_ｺﾝﾄﾛｰﾙ
        
    RETURN @Shouhizeiritu
END
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

