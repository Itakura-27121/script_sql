if exists (select * from dbo.sysobjects where id = object_id(N'[fn_GetWarekiGengo]') and OBJECTPROPERTY(id, N'IsScalarFunction') = 1)
DROP FUNCTION fn_GetWarekiGengo
GO

SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS OFF
GO

CREATE FUNCTION fn_GetWarekiGengo(
    @varNengetubi varchar(10)
    , @varPattern   int
)
RETURNS varchar(4)

AS
--------------------------------------------------------------------
--  関数名		: fn_GetWarekiGengo
--  機能概要	: 和暦元号文字の取得
--  引数		: @varNengetubi:yyyy/mm/dd（0埋め10桁）
--  			: @varPattern  :1→H,S・・・、2→平成、昭和・・・、3→平、昭、
--  戻り値		: 取得元号
--  備考		: 
--  更新履歴	: Rev 15.07.10 by 八太
--------------------------------------------------------------------
BEGIN
    declare @varReturn      varchar(4)
	declare @vcharGengo     varchar(4) --戻り値文字列
	declare @vcharGengoOne  varchar(4) --戻り値文字列（1文字）
	declare @vcharGengoChar varchar(4) --戻り値文字列（記号）
    
	SET @varReturn = ''
    SET @vcharGengo = ''
    SET @vcharGengoOne = ''
    SET @vcharGengoChar = ''
    
    SELECT 
        @vcharGengo =
        元号名称
      , @vcharGengoOne = 
        LEFT(元号名称, 1)
      , @vcharGengoChar =
        元号記号
    FROM
        M_元号
    WHERE
        開始年月日 <= @varNengetubi 
        AND 終了年月日 >= @varNengetubi

    IF @varPattern = 1 
    	SET @varReturn = @vcharGengoChar
    ELSE 
	    IF @varPattern = 3 
            SET @varReturn = @vcharGengoOne
        ELSE
            SET @varReturn = @vcharGengo
        
    RETURN @varReturn 
END


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
