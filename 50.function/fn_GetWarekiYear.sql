if exists (select * from dbo.sysobjects where id = object_id(N'[fn_GetWarekiYear]') and OBJECTPROPERTY(id, N'IsScalarFunction') = 1)
DROP FUNCTION fn_GetWarekiYear
GO

SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS OFF
GO

CREATE FUNCTION [dbo].[fn_GetWarekiYear](
    @varNengetubi varchar(10)
)
RETURNS varchar(4)

AS
--------------------------------------------------------------------
--  関数名		: fn_GetWarekiYear
--  機能概要	: 和暦年の取得
--  引数		: @varNengetubi:yyyy/mm/dd（0埋めスラッシュあり10桁）
--  戻り値		: 取得年(文字列4桁)
--  備考		: 
--  更新履歴	: Rev 15.07.10 by 八太
--          	: Rev 19.5.20 【保守対応】元号変更(平成→令和)により戻り値 0埋め2桁に変更(help-4048) by tamura
--------------------------------------------------------------------
BEGIN
    declare @varReturnYear varchar(4)
    
	SET @varReturnYear = ''
    
    SELECT 
	    @varReturnYear = 
        right('0' + CONVERT(varchar, CONVERT(int, LEFT(@varNengetubi, 4)) - CONVERT(int, LEFT(開始年月日, 4)) + 1), 2)
    FROM
        M_元号
    WHERE
        開始年月日 <= @varNengetubi 
        AND 終了年月日 >= @varNengetubi

    RETURN @varReturnYear 
END

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
